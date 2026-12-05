#include <twist/mod/cross.hpp>

#if defined(__TWIST_SIM__)
#include <twist/mod/sim.hpp>

#include <fmt/format.h>

#include <cstdlib>
#include <string>

namespace twist::cross {

// Keep the fixture body and the upstream random scheduler's defaults.
void Run(TestRoutine main) {
  auto rounds = std::stoull(std::getenv("TWIST_COMPARISON_ROUNDS"));
  auto seed = std::stoull(std::getenv("TWIST_COMPARISON_SEED"));
  sim::sched::RandomScheduler scheduler({.seed = seed, .max_runs = rounds});

  for (size_t round = 0; round < rounds; ++round) {
    sim::Simulator simulator(&scheduler, {});
    auto result = simulator.Run(main);
    if (!result.Ok()) {
      fmt::println(stderr, "Twist status: {}\n{}", result.status, result.std_err);
      std::exit(1);
    }
    if (round + 1 < rounds) {
      scheduler.NextSchedule();
    }
  }
  fmt::println("Twist simulations: {}", rounds);
}

}  // namespace twist::cross
#else
#include <cstdio>

namespace twist::cross {

void Run(std::function<void()> main) {
  main();
  std::puts("Twist fixture passed");
}

}  // namespace twist::cross
#endif
