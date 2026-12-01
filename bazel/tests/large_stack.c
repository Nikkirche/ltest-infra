#include <assert.h>
#include <pthread.h>
#include <stddef.h>

// Exercise ordinary consumer frames in both the entry task and pthread workers.
// Volatile page accesses keep the frame present when optimization is enabled.
static void check_large_frame(unsigned char pattern) {
  volatile unsigned char pages[2 * 1024 * 1024];
  for (size_t offset = 0; offset < sizeof(pages); offset += 4096) {
    pages[offset] = pattern;
  }
  for (size_t offset = 0; offset < sizeof(pages); offset += 4096) {
    assert(pages[offset] == pattern);
  }
}

static void *worker(void *argument) {
  (void)argument;
  check_large_frame(0xa5);
  return NULL;
}

int main(void) {
  check_large_frame(0x5a);
  pthread_t thread;
  assert(pthread_create(&thread, NULL, worker, NULL) == 0);
  assert(pthread_join(thread, NULL) == 0);
  return 0;
}
