use std::cell::{Cell, RefCell};
use std::sync::atomic::{AtomicUsize, Ordering::SeqCst};
use std::sync::{mpsc, Arc, Barrier, Condvar, Mutex, RwLock};
use std::thread;

extern "C" {
    fn check_stack_attributes(unsupported: i32) -> i32;
}

fn spawn_join() {
    let main_id = thread::current().id();
    let child = thread::Builder::new()
        .name("rust-worker".into())
        .spawn(move || {
            assert_ne!(thread::current().id(), main_id);
            assert_eq!(thread::current().name(), Some("rust-worker"));
            thread::spawn(|| String::from("joined")).join().unwrap()
        })
        .unwrap();
    assert_eq!(child.join().unwrap(), "joined");
}

fn stack_attributes() {
    let unsupported = i32::from(std::env::args().nth(2).as_deref() == Some("unsupported"));
    assert_eq!(unsafe { check_stack_attributes(unsupported) }, 0);
    thread::spawn(move || assert_eq!(unsafe { check_stack_attributes(unsupported) }, 0))
        .join()
        .unwrap();
}

fn mutex() {
    let value = Arc::new(Mutex::new(0));
    let workers: Vec<_> = (0..2)
        .map(|_| {
            let value = value.clone();
            thread::spawn(move || {
                for _ in 0..2 {
                    let mut guard = value.lock().unwrap();
                    let old = *guard;
                    thread::yield_now();
                    assert_eq!(*guard, old);
                    *guard += 1;
                }
            })
        })
        .collect();
    for worker in workers {
        worker.join().unwrap();
    }
    assert_eq!(*value.lock().unwrap(), 4);
}

fn condvar() {
    let pair = Arc::new((Mutex::new(false), Condvar::new()));
    let (ready, waiting) = mpsc::channel();
    let other = pair.clone();
    let child = thread::spawn(move || {
        let (mutex, condvar) = &*other;
        let mut guard = mutex.lock().unwrap();
        ready.send(()).unwrap();
        while !*guard {
            guard = condvar.wait(guard).unwrap();
        }
    });
    waiting.recv().unwrap();
    *pair.0.lock().unwrap() = true;
    pair.1.notify_one();
    child.join().unwrap();
}

fn rwlock() {
    let value = Arc::new(RwLock::new(0));
    let read = value.read().unwrap();
    let other = value.clone();
    let writer = thread::spawn(move || *other.write().unwrap() += 1);
    thread::yield_now();
    assert_eq!(*read, 0);
    drop(read);
    writer.join().unwrap();
    assert_eq!(*value.read().unwrap(), 1);
}

fn park_unpark() {
    let (ready, waiting) = mpsc::channel();
    let child = thread::spawn(move || {
        ready.send(()).unwrap();
        thread::park();
        17
    });
    waiting.recv().unwrap();
    child.thread().unpark();
    assert_eq!(child.join().unwrap(), 17);
}

static DROPS: AtomicUsize = AtomicUsize::new(0);

struct OnExit {
    signal: RefCell<Option<mpsc::Sender<()>>>,
}
impl Drop for OnExit {
    fn drop(&mut self) {
        thread::yield_now();
        DROPS.fetch_add(1, SeqCst);
        if let Some(sender) = self.signal.get_mut().take() {
            sender.send(()).unwrap();
        }
    }
}

thread_local! {
    static LOCAL: Cell<usize> = const { Cell::new(0) };
    static CLEANUP: OnExit = const { OnExit { signal: RefCell::new(None) } };
}

fn tls() {
    LOCAL.with(|value| value.set(7));
    let workers: Vec<_> = (1..=2)
        .map(|id| {
            thread::spawn(move || {
                LOCAL.with(|value| {
                    assert_eq!(value.get(), 0);
                    value.set(id);
                    CLEANUP.with(|_| ());
                    thread::yield_now();
                    assert_eq!(value.get(), id);
                });
            })
        })
        .collect();
    for worker in workers {
        worker.join().unwrap();
    }
    LOCAL.with(|value| assert_eq!(value.get(), 7));
    assert_eq!(DROPS.load(SeqCst), 2);
}

fn panic_join() {
    assert!(thread::spawn(|| panic!("expected worker panic"))
        .join()
        .is_err());
}

fn detached() {
    let (sender, receiver) = mpsc::channel();
    let child = thread::spawn(move || {
        CLEANUP.with(|cleanup| *cleanup.signal.borrow_mut() = Some(sender));
    });
    drop(child);
    receiver.recv().unwrap();
    assert_eq!(DROPS.load(SeqCst), 1);
}

fn mutex_poison() {
    let value = Arc::new(Mutex::new(0));
    let other = value.clone();
    let child = thread::spawn(move || {
        let mut guard = other.lock().unwrap();
        *guard = 19;
        panic!("expected poison");
    });
    assert!(child.join().is_err());
    let error = value.lock().unwrap_err();
    assert_eq!(*error.into_inner(), 19);
}

fn channel() {
    let (sender, receiver) = mpsc::channel();
    let child = thread::spawn(move || sender.send(23).unwrap());
    assert_eq!(receiver.recv().unwrap(), 23);
    child.join().unwrap();
}

fn counter(fixed: bool) {
    let value = Arc::new(AtomicUsize::new(0));
    let start = Arc::new(Barrier::new(2));
    let workers: Vec<_> = (0..2)
        .map(|_| {
            let value = value.clone();
            let start = start.clone();
            thread::spawn(move || {
                start.wait();
                if fixed {
                    ltest_counter::atomic_increment(&value)
                } else {
                    ltest_counter::split_increment(&value)
                }
            })
        })
        .collect();
    let results: Vec<_> = workers.into_iter().map(|t| t.join().unwrap()).collect();
    assert_ne!(results[0], results[1], "lost update in dependency crate");
    assert_eq!(value.load(SeqCst), 2);
}

fn deadlock() {
    let a = Arc::new(Mutex::new(()));
    let b = Arc::new(Mutex::new(()));
    let barrier = Arc::new(Barrier::new(2));
    let a2 = a.clone();
    let b2 = b.clone();
    let barrier2 = barrier.clone();
    let first = thread::spawn(move || {
        let _a = a.lock().unwrap();
        barrier.wait();
        let _b = b.lock().unwrap();
    });
    let second = thread::spawn(move || {
        let _b = b2.lock().unwrap();
        barrier2.wait();
        let _a = a2.lock().unwrap();
    });
    first.join().unwrap();
    second.join().unwrap();
}

fn main() {
    let case = std::env::args()
        .nth(1)
        .unwrap_or_else(|| "spawn_join".into());
    match case.as_str() {
        "spawn_join" => spawn_join(),
        "stack_attributes" => stack_attributes(),
        "mutex" => mutex(),
        "condvar" => condvar(),
        "rwlock" => rwlock(),
        "park_unpark" => park_unpark(),
        "tls" => tls(),
        "panic_join" => panic_join(),
        "detached" => detached(),
        "mutex_poison" => mutex_poison(),
        "channel" => channel(),
        "counter_fixed" => counter(true),
        "counter_broken" => counter(false),
        "deadlock" => deadlock(),
        case => panic!("unknown Rust workload: {case}"),
    }
    println!("RUST-WORKLOAD-COMPLETE:{case}");
}
