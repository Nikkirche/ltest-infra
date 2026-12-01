// Run the upstream functional helpers unchanged; the separate stress drivers
// in test_atomic.c are outside this selection.
#include <atomic_ops.h>
#include <stdio.h>
#include <stdlib.h>

#include <test_atomic_include.h>

int main(void) {
  test_atomic();
  test_atomic_acquire();
  test_atomic_release();
  test_atomic_read();
  test_atomic_write();
  test_atomic_full();
  test_atomic_release_write();
  test_atomic_acquire_read();
  test_atomic_dd_acquire_read();
  puts("Completed nine original libatomic_ops API helpers");
  return 0;
}
