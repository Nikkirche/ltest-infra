#define _GNU_SOURCE
#include <errno.h>
#include <pthread.h>
#include <stdint.h>
#include <unistd.h>

int check_stack_attributes(int unsupported) {
  pthread_attr_t attr;
  const int error = pthread_getattr_np(pthread_self(), &attr);
  if (unsupported) return error == ENOTSUP ? 0 : 1;
  if (error != 0) return 1;
  void *address = 0;
  size_t size = 0;
  size_t guard = 0;
  int result = pthread_attr_getstack(&attr, &address, &size);
  result |= pthread_attr_getguardsize(&attr, &guard);
  result |= pthread_attr_destroy(&attr);
  const uintptr_t current = (uintptr_t)&attr;
  const uintptr_t bottom = (uintptr_t)address;
  if (result || current < bottom || current >= bottom + size) return 2;
  if (size < PTHREAD_STACK_MIN) return 3;
  return 0;
}
