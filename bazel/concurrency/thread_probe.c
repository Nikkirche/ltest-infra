#define _GNU_SOURCE
#include <dlfcn.h>
#include <fcntl.h>
#include <pthread.h>
#include <stdlib.h>
#include <unistd.h>

// Native controls only. Record successful creations even if the case times out.
static int event_fd = -1;
static int (*native_create)(pthread_t *, const pthread_attr_t *,
                            void *(*)(void *), void *);

__attribute__((constructor)) static void initialize_probe(void) {
  native_create = dlsym(RTLD_NEXT, "pthread_create");
  const char *path = getenv("LTEST_NATIVE_THREAD_EVENTS");
  if (path != NULL) {
    event_fd = open(path, O_WRONLY | O_CREAT | O_APPEND | O_CLOEXEC, 0600);
  }
}

int pthread_create(pthread_t *thread, const pthread_attr_t *attributes,
                   void *(*entry)(void *), void *argument) {
  if (native_create == NULL) {
    native_create = dlsym(RTLD_NEXT, "pthread_create");
  }
  int result = native_create(thread, attributes, entry, argument);
  if (result == 0 && event_fd >= 0) {
    const char event = 't';
    (void)write(event_fd, &event, sizeof(event));
  }
  return result;
}
