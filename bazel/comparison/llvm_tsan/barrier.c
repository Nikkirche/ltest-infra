#include <limits.h>
#include <stdlib.h>

void CoroYield(void);

// Match LLVM's packed participant and arrival counts. Compile this file
// without the pass. On LTest's single executor this rendezvous orders
// execution without adding a detector happens-before edge.
enum { Arrival = 1u << 10 };

void __tsan_testonly_barrier_init(unsigned *barrier, unsigned count) {
  if (count == 0 || count >= Arrival)
    abort();
  *barrier = count;
}

void __tsan_testonly_barrier_wait(unsigned *barrier) {
  unsigned count = *barrier % Arrival;
  if (count == 0 || *barrier > UINT_MAX - Arrival)
    abort();
  unsigned generation = (*barrier / Arrival) / count;
  *barrier += Arrival;
  while ((*barrier / Arrival) / count == generation)
    CoroYield();
}
