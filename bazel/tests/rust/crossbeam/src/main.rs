use crossbeam_queue::ArrayQueue;
use std::sync::{Arc, Barrier};

fn main() {
    let queue = Arc::new(ArrayQueue::new(2));
    let start = Arc::new(Barrier::new(3));
    let workers: Vec<_> = (1..=2)
        .map(|value| {
            let queue = queue.clone();
            let start = start.clone();
            std::thread::spawn(move || {
                start.wait();
                queue.push(value).unwrap();
            })
        })
        .collect();
    start.wait();
    for worker in workers {
        worker.join().unwrap();
    }
    let mut values = [queue.pop().unwrap(), queue.pop().unwrap()];
    values.sort();
    assert_eq!(values, [1, 2]);
    assert!(queue.pop().is_none());
    println!("crossbeam-ok");
}
