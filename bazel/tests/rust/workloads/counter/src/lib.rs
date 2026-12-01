use std::sync::atomic::{AtomicUsize, Ordering};

// Keep these operations in the dependency's rlib. Finding the lost update
// requires instrumentation inside this crate, not just at the call site.
#[inline(never)]
pub fn split_increment(counter: &AtomicUsize) -> usize {
    let value = counter.load(Ordering::SeqCst);
    counter.store(value + 1, Ordering::SeqCst);
    value + 1
}

#[inline(never)]
pub fn atomic_increment(counter: &AtomicUsize) -> usize {
    counter.fetch_add(1, Ordering::SeqCst) + 1
}
