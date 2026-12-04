# Round and thread costs

A matched microbenchmark measured LTest at revision
`5d34320174d553bd315f6c30b46f0d96bd5cc615` and GenMC 0.20.0. Both tools used
Clang 19 with `-O0` on a Ryzen 5 7535U, pinned to two physical cores. The
tools used randomized scheduling, with LTest WMM disabled and GenMC in SC mode.

| Workload cost | LTest | GenMC | Extra LTest time |
|---|---:|---:|---:|
| Empty `main` per round | 803 µs | 1.1 µs | 0.80 ms |
| Each additional no-op worker, including creation and join | 267–272 µs | 9–11 µs | 0.25–0.26 ms |

The empty LTest round includes fork and wait, round setup, and the TLS donor
for `main` (see `runtime/fork_round.cpp` in the LTest revision above).
An additional logical worker needs a fiber and a native pthread that supplies
its TLS (see `runtime/context/donor_tls.cpp`). The bare native fork-and-wait
control cost about 124 µs per round. GenMC resets its interpreter and models
the worker inside that process.
[GenMC execution loop](https://github.com/MPI-SWS/genmc/blob/v0.20.0/lli/main.cpp#L895)

The probe ran an empty program and variants creating and joining 1, 2, 4, or
8 workers with empty bodies. Seven paired trials used 40 and 440 rounds for
LTest and 120 and 4,120 executions for GenMC. The difference between the two
budgets estimates the per-round cost after removing one-time startup. The
worker row gives the range of median differences from the empty round divided
by the worker count. These figures describe lifecycle costs on the measured
machine.
