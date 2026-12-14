#include <limits.h>
#include <linux/futex.h>
#include <stdlib.h>
#include <sys/syscall.h>
#include <unistd.h>

// Match LLVM's packed participant and arrival counts. Compile without LTest's
// memory-access pass so this rendezvous does not add happens-before edges.
enum { Arrival = 1u << 10 };

void __tsan_testonly_barrier_init(unsigned *barrier, unsigned count) {
  if (count == 0 || count >= Arrival)
    abort();
  __atomic_store_n(barrier, count, __ATOMIC_RELAXED);
}

static unsigned generation(unsigned state, unsigned count) {
  return (state / Arrival) / count;
}

void __tsan_testonly_barrier_wait(unsigned *barrier) {
  unsigned previous = __atomic_fetch_add(barrier, Arrival, __ATOMIC_RELAXED);
  unsigned count = previous % Arrival;
  if (count == 0 || previous > UINT_MAX - Arrival)
    abort();
  unsigned phase = generation(previous, count);
  if (generation(previous + Arrival, count) != phase) {
    syscall(SYS_futex, barrier, FUTEX_WAKE_PRIVATE, INT_MAX, 0, 0, 0);
    return;
  }
  unsigned state;
  while (generation(state = __atomic_load_n(barrier, __ATOMIC_RELAXED), count) == phase)
    syscall(SYS_futex, barrier, FUTEX_WAIT_PRIVATE, state, 0, 0, 0);
}
