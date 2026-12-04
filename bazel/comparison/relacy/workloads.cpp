#ifdef RELACY_BASELINE
#include "relacy/relacy_std.hpp"
#include "relacy/dyn_thread.hpp"
#include "relacy/pthread.h"
#include "relacy/relacy_cli.hpp"
#endif

#include <cstdio>
#include <cstdlib>
#include <string_view>

#ifdef RELACY_BASELINE
#define RELACY_LOCATION ($)
#define RELACY_ONLY_LOCATION $
#define RELACY_LOCATION_ARGUMENT , $
#define LTEST_JOIN(thread) ((void)0)
#define RELACY_WAIT(cv, mutex) (cv).wait(mutex, $)
#define RELACY_RWLOCK_INIT(lock, attr) pthread_rwlock_init(lock, attr)
#define RELACY_OBSERVATIONS int res
#define RELACY_RESET_OBSERVATIONS (res = 0)
#define RELACY_OBSERVE(index, condition) (res += (condition))
#define RELACY_OBSERVATION_COUNT res
#define RELACY_TLS(type, name) rl::thread_local_var<type> name
#define RELACY_TLS_GET(name) (name).get($)
#define RELACY_TLS_SET(name, value) (name).set(value, $)
#define RELACY_ASSERT_EXPECTED(condition) RL_ASSERT(condition)
#else
#include <atomic>
#include <cassert>
#include <cerrno>
#include <condition_variable>
#include <mutex>
#include <thread>
#include <vector>

#include <linux/futex.h>
#include <pthread.h>
#include <semaphore.h>
#include <sys/syscall.h>
#include <unistd.h>

namespace rl {
enum { test_result_deadlock = 1 };

template <typename Test, unsigned Threads, int ExpectedResult = 0>
struct test_suite {
  static constexpr unsigned thread_count = Threads;
};

template <typename T>
using var = T;

using std::atomic;
using std::atomic_flag;
using std::memory_order;
using std::memory_order_acquire;
using std::memory_order_relaxed;
using std::memory_order_release;
using std::memory_order_seq_cst;
constexpr auto mo_acquire = std::memory_order_acquire;
constexpr auto mo_relaxed = std::memory_order_relaxed;
constexpr auto mo_release = std::memory_order_release;
constexpr auto mo_seq_cst = std::memory_order_seq_cst;
using std::mutex;

enum test_result_e { test_result_until_condition_hit = 2, test_result_user_assert_failed };

void yield(unsigned count) {
  for (unsigned i = 0; i < count; ++i) std::this_thread::yield();
}

struct dyn_thread {
  void start(void *(*entry)(void *), void *arg) { thread = std::thread(entry, arg); }
  void join() { thread.join(); }
  std::thread thread;
};
}  // namespace rl

void WaitOnMutex(std::condition_variable &cv, std::mutex &mutex) {
  std::unique_lock lock(mutex, std::adopt_lock);
  cv.wait(lock);
  (void)lock.release();
}

int futex(std::atomic<int> *address, int op, int value, const timespec *timeout,
          std::atomic<int> *other, int value3) {
  static_assert(std::atomic<int>::is_always_lock_free && sizeof(*address) == sizeof(int));
  const long result = syscall(SYS_futex, address, op, value, timeout, other, value3);
  return result < 0 ? errno : static_cast<int>(result);
}

#define RELACY_LOCATION
#define RELACY_ONLY_LOCATION
#define RELACY_LOCATION_ARGUMENT
#define LTEST_JOIN(thread) (thread).join()
#define RELACY_WAIT(cv, mutex) WaitOnMutex(cv, mutex)
#define RELACY_RWLOCK_INIT(lock, attr) pthread_rwlock_init(lock, nullptr)
#define RELACY_OBSERVATIONS int results[2]
#define RELACY_RESET_OBSERVATIONS (results[0] = results[1] = 0)
#define RELACY_OBSERVE(index, condition) (results[index] = (condition))
#define RELACY_OBSERVATION_COUNT (results[0] + results[1])
#define RELACY_TLS(type, name) static inline thread_local type name{}
#define RELACY_TLS_GET(name) (name)
#define RELACY_TLS_SET(name, value) ((name) = (value))
#define RELACY_ASSERT_EXPECTED(condition) assert((condition) && "Relacy workload assertion")
#define RL_ATOMIC_FLAG_INIT ATOMIC_FLAG_INIT
#define RL_ASSERT(condition) assert(condition)
#define RL_VERIFY(condition) assert(condition)
#define RL_UNTIL(condition) assert(!(condition) && "Relacy workload witness")
#define VAR(name) name
#define VAR_T(type) type
#define pthread_mutex_try_lock pthread_mutex_trylock
#define pthread_yield sched_yield
#endif

#include "comparison/relacy/workload_bodies.inc"

template <typename Test>
int Run(const char *rounds) {
#ifdef RELACY_BASELINE
  rl::test_params params;
  params.iteration_count = std::strtoul(rounds, nullptr, 10);
  const bool matched = rl::simulate<Test>(params);
  if (params.test_result == rl::test_result_deadlock) {
    std::puts("Relacy result: deadlock");
  } else if (params.test_result == rl::test_result_until_condition_hit) {
    std::puts("Relacy result: witness");
  } else if (params.test_result == rl::test_result_user_assert_failed) {
    std::puts("Relacy result: assertion");
  } else if (params.test_result == rl::test_result_success) {
    std::puts("Relacy result: complete");
  }
  return matched ? 0 : 1;
#else
  (void)rounds;
  Test test;
  if constexpr (requires { test.before(); }) test.before();
  std::vector<std::thread> threads;
  threads.reserve(Test::thread_count);
  for (unsigned index = 0; index < Test::thread_count; ++index) {
    threads.emplace_back([&test, index] { test.thread(index); });
  }
  for (auto &thread : threads) thread.join();
  if constexpr (requires { test.after(); }) test.after();
  return 0;
#endif
}

int main(int argc, char **argv) {
  if (argc == 2 && std::string_view(argv[1]) == "--list") {
#define RELACY_CASE(fixture, name, expected, ...) std::puts(#fixture " " #name " " #expected);
#include "comparison/relacy/workload_cases.inc"
#undef RELACY_CASE
    return 0;
  }
  if (argc != 3) return 2;
  const std::string_view requested = argv[1];
#define RELACY_CASE(fixture, name, expected, ...) \
  if (requested == #name) return Run<__VA_ARGS__>(argv[2]);
#include "comparison/relacy/workload_cases.inc"
#undef RELACY_CASE
  return 2;
}
