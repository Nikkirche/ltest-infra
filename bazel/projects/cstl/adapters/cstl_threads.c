// Select complete bounded upstream helpers; preserve their worker counts and
// assertions. Timing, priority, detach and stress helpers remain unselected.
#define main cstl_full_threads_main
#include <tests/threads.c>
#undef main

int main(void) {
  fio___test_thread_basic();
  fio___test_thread_identity();
  fio___test_mutex_basic();
  fio___test_mutex_static_init();
  puts("Completed four original cstl thread and mutex helpers");
  return 0;
}
