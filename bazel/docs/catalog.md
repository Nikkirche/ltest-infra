# External test catalog

Each archive is pinned by commit and SHA-256 in `MODULE.bazel`. BUILD
overlays expose upstream sources; test bodies are not patched. This is
assertion-based schedule exploration with the installed LTest SDK. It does
not add a separate linearizability specification for these libraries.

Repository eligibility requires concurrency implementation in the pinned product
sources or a dependency role for a retained target. See the
[complete concurrency audit](concurrency-policy.md) for evidence and the 69 removals.
The current source table has 200 project rows, with 473 default PCT profiles /
3,722 two-seed shard actions, including the pending failures in
[the FFmpeg coverage audit](ffmpeg-redis.md). There are 217 pinned
archives including framework engines/helpers, plus the installed LTest SDK.
The 25 manual profiles, stack regression and native shell checks are separate. Selected functional
profiles are retained only for repositories that qualify under this policy.
The [ongoing catalog-wide expansion](concurrency-coverage.md) adds 212 default
profiles with 4,177 original worker-creating cases/groups across 55 retained projects.
The table below describes retained selections; the
[review ledger](../concurrency/review.json) and [project-local profile metadata](../projects/README.md)
track additions and remaining source review. Failing/incomplete selections stay
enabled at the user's request and are not counted as verified passing coverage.
The [dated popularity audit](popularity.md) preserves the original star
observations and historical Boost exemptions; this batch has fresh observations.

## Source catalog and PCT coverage

The default farm uses PCT only. Rows marked build-only retain their original
sources and build configuration without registering test targets. Mixed rows
identify the profiles that remain outside the default PCT campaign. Earlier
validation sections record historical scheduler selections.

| Repository and commit | Target prefix | Selected upstream cases | Configuration |
| --- | --- | --- | --- |
| [Taskflow](https://github.com/taskflow/taskflow/tree/9d9cea031a7f4c8ec97179668c34ee47378e5a99) | `taskflow_workers` | Eight `WorkerInterface.Basics.*` doctest cases | PCT; rounds 20; shards 4 |
| [MPMCQueue](https://github.com/rigtorp/MPMCQueue/tree/b9808ede08f26fa9df4df4e081d19cace8f6c6ea) | `rigtorp_mpmcqueue` | `src/MPMCQueueTest.cpp`, including 1,000 transfers with 10 producers and 10 consumers | PCT; rounds 20; shards 1 |
| [SPSCQueue](https://github.com/rigtorp/SPSCQueue/tree/59a6a938513ea5004817383711ed35d32385d3ee) | `rigtorp_spscqueue` | `src/SPSCQueueTest.cpp`, including 100,000 transfers | build-only; rounds 1; shards 1 |
| [ReaderWriterQueue](https://github.com/cameron314/readerwriterqueue/tree/6867b56452352acf077fccd5f6cc7e3a8cfde0fb) | `moodycamel_readerwriterqueue` | 15 selected minitest cases | build-only; rounds 1; shards 8 |
| [ConcurrentQueue](https://github.com/cameron314/concurrentqueue/tree/683b9e31ea15eb69f1b81cc1defc7850d5f20b71) | `moodycamel_concurrentqueue` | 37 selected minitest cases, including timed blocking wrappers and C API tests | build-only; rounds 1; shards 13 |
| [atomic_queue](https://github.com/max0x7ba/atomic_queue/tree/b7f1befe89446752767243c5e5550779a9a5eed2) | `atomic_queue_functional` | 16 non-stress Boost.Test cases, reported as one executable | build-only; rounds 1; shards 1 |
| [Xenium](https://github.com/mpoeter/xenium/tree/1c449ae953ce2a440b0d16c5ed1181d2754860ab) | `xenium_vyukov_queue`, `xenium_structures`, `xenium_reclamation`, `xenium_left_right_parallel` | 11 bounded-queue cases, 79 other data-structure cases, 107 reclamation cases, complete left-right stress | PCT; stress: build-only; rounds Queue: 20; additional: 1; shards Queue: 4; structures: 27; reclamation: 36; stress: 1 |
| [Erez Strauss MPMC queue](https://github.com/erez-strauss/lockfree_mpmc_queue/tree/aef66f268f2b32143eb93ef857529025349c1f48) | `es_mpmc_queue` | 15 GoogleTest cases | PCT; rounds 1; shards 8 |
| [DNedic/lockfree](https://github.com/DNedic/lockfree/tree/9f8d828485507d09931e3593aaa3efa794e58a46) | `dnedic_lockfree` | All 62 Catch2 cases; supported transfer-count setting is 64 | PCT; rounds 20; shards 8 |
| [DeveloperPaul123/thread-pool](https://github.com/DeveloperPaul123/thread-pool/tree/593347df59bc5d76b5541e47913711ce1d740b06) | `dp_thread_safe_queue`, `dp_thread_pool` | Two queue contention cases and three selected pool cases | PCT; rounds Queue: 20; pool: 1; shards Queue: 2; pool: 3 |
| [concurrencpp](https://github.com/David-Haim/concurrencpp/tree/7a88f5401e15e1b64acae70077e40df1a5a9f6bf) | `concurrencpp_{inline_executor,task,generator,make_result}` | Four whole executables: inline executor, task, generator and result factories | PCT; rounds 1; shards 1 |
| [pthreadpool](https://github.com/Maratyszcza/pthreadpool/tree/560c60d342a76076f0557a3946924c6478470044) | `pthreadpool_c` | All 15 lifecycle and one-dimensional C API GoogleTest cases | PCT; rounds 1; shards 15 |
| [Boost.Lockfree](https://github.com/boostorg/lockfree/tree/fdd4d0632dd0904f6e9c656c45397fe8ef985bc9) | `boost_lockfree_*` | Six complete Boost.Test executables, containing 44 internal cases | PCT; freelist: build-only; rounds 20; freelist: 1; shards 1 |
| [YAMC](https://github.com/yohhoy/yamc/tree/4e015a7e8eb0d61c34e6928676c8c78881a72d73) | `yamc_latch_barrier`, `yamc_spinlock` | 22 latch/barrier and 16 typed spinlock/backoff cases | PCT; rounds Synchronization: 1; spinlock: 20; shards Synchronization: 5; spinlock: 4 |
| [Boost.SmartPtr](https://github.com/boostorg/smart_ptr/tree/331c50132ba92f0b05b1672cced9dbaee6614c32) | `boost_smart_ptr_*` | Seven complete executables, including four-thread and 800,000-increment tests | PCT; rounds 20; large increment test: 1; shards 1 |
| [CsLibGuarded](https://github.com/copperspice/cs_libguarded/tree/c438f3feb75f0a802113edff5619bdc6afa81ba0) | `libguarded_functional`, `libguarded_lr_stress` | Four functional Catch2 v2 cases grouped into one program, plus the complete left-right stress case | Functional: PCT; stress: build-only; rounds Functional: 20; stress: 1; shards 1 |
| [libcuckoo](https://github.com/efficient/libcuckoo/tree/0dd0b4d68fef76791a17950fde1a24f2328a58fe) | `libcuckoo_unit`, `libcuckoo_resize`, `libcuckoo_user_exceptions` | All 81 Acutest unit cases, including the C API and concurrent iterator locking | build-only; rounds 1; shards Unit: 27; resize/exceptions: 1 |
| [Boost.Atomic](https://github.com/boostorg/atomic/tree/561fc75391b709a985aa4221c822ca0584b47d92) | `boost_atomic_{atomic_api,atomic_ref_api,lockfree}` | Complete atomic API, atomic_ref API and lock-free property programs | PCT; rounds 20; shards 1 |
| [libcds](https://github.com/khizmax/libcds/tree/9985d2a87feaa3e92532e28f4ab762a82855a49c) | `libcds_queues`, `libcds_remaining_queues`, `libcds_stack`, `libcds_deque_pqueue`, `libcds_*_list` | All 189 queue, 101 stack, 16 deque, 41 priority-queue and 402 list unit cases | PCT; rounds 1; shards Queues: 8 and 50; stack: 34; deque/priority: 20; lists: 10/35/35 |
| [Boost.Sync](https://github.com/boostorg/sync/tree/afe18948b4fd6ca1a0cc26c906eb9a4801c19033) | `boost_sync_at_thread_exit` | Complete thread-exit callback test with instrumented Linux runtime | PCT; rounds 20; shards 1 |
| [cppcoro](https://github.com/lewissbaker/cppcoro/tree/391215262bd40d68ac6534810164131f5f9eb148) | `cppcoro_cancellation` | All nine functional cancellation cases as one upstream doctest 1.2 program | PCT; rounds 1; shards 1 |
| [Microsoft L4](https://github.com/microsoft/L4/tree/5971802ed808d32cfda31d8dca9dd809a0a2d68a) | `l4_epoch` | All four epoch-management cases, including the background reclamation thread, grouped as one program | PCT; rounds 20; shards 1 |
| [parallel-hashmap](https://github.com/greg7mdp/parallel-hashmap/tree/47941057f21a1605749a59ecf8effac3698a7224) | `phmap_{mutex,shared_mutex}`, `phmap_*_iteration` | 29 named mutex/shared-mutex map cases, including the complete ten-thread increment test | PCT; iteration checks: build-only; rounds 1; shards Functional: 8; iteration: 1 |
| [async_simple](https://github.com/alibaba/async_simple/tree/0c7a12b5882b2c23628117966d85fa91f26abd8c) | `async_simple_thread_pool`, `async_simple_coro_sync`, `async_simple_spin_lock_immediate` | Both thread-pool cases, plus five coroutine latch/spin-lock cases | PCT; immediate-lock case: build-only; rounds 20; shards Pool: 2; coroutine sync: 4; immediate: 1 |
| [eventpp](https://github.com/wqking/eventpp/tree/1224dd6c9bd4577d686ac42334fc545997f5ece1) | `eventpp_functional` | 80 callback, dispatcher and queue functional cases grouped as one Catch2 v2 program | PCT; rounds 1; shards 1 |
| [spdlog](https://github.com/gabime/spdlog/tree/6d9805df3f588402b17073dcd13eb569ceda864d) | `spdlog_async`, `spdlog_mpmc_queue` | Five async logging cases and all eight MPMC queue cases | PCT; rounds 1; shards Async: 5; queue: 8 |
| [Dispenso](https://github.com/facebookincubator/dispenso/tree/6fec816d57c5751b260f900d5c15a1b958a7604f) | `dispenso_sync` | Eleven latch, completion-event and reader/writer-lock cases, with the complete compiled runtime | PCT; rounds 20; shards 8 |
| [Asio](https://github.com/chriskohlhoff/asio/tree/026dce530a6c39a8aa6d98e5177482310c4a01e5) | `asio_thread_pool`, `asio_system_executor` | Whole thread-pool and system-executor programs, containing seven native cases | PCT; rounds 20; shards 1 |
| [Transwarp](https://github.com/bloomen/transwarp/tree/4c7b2e492b6c389f76d3e4001aeecf4ff516b22c) | `transwarp_tasks` | 34 of 35 task, executor and scheduling Catch2 cases | PCT; rounds 1; shards 12 |
| [YACLib](https://github.com/YACLib/YACLib/tree/fcc3c914d1fd9cf0ee91f858b67f58d69c125ae0) | `yaclib_executors` | Nine bounded pool, executor and strand GoogleTest cases; internal debug assertions enabled | PCT; rounds 20; shards 9 |
| [Muduo](https://github.com/chenshuo/muduo/tree/f1fc77e0c13b80e5086ff457362c8a86d1b609d4) | `muduo_blocking_queue`, `muduo_bounded_queue` | Complete blocking and bounded blocking queue programs, each with five consumers and 100 messages | PCT; rounds 20; shards 1 |
| [TLX](https://github.com/tlx/tlx/tree/2dd63ab839909f0b43cd02108a1869c4670b2c8e) | `tlx_semaphore`, `tlx_barriers` | Whole semaphore and mutex/spin barrier programs, with all default thread counts and loops | PCT; rounds Semaphore: 20; barriers: 1; shards 1 |
| [Boost.Thread 1.81](https://github.com/boostorg/thread/tree/743d19d7d337af9705a882f55907e3b7622514b3) | `boost_thread_*` | Five barrier/latch programs, four lifecycle programs with 22 cases, and the complete three-case call-once program | PCT; latch: build-only; rounds 20; shards 1 |
| [TinyCThread](https://github.com/tinycthread/tinycthread/tree/6957fc8383d6c7db25b60b8c849b29caab1caaee) | `tinycthread_functional` | Five original C cases grouped as one program: arguments, TLS, condition variables, yield and TLS destructors | PCT; rounds 20; shards 1 |
| [Joining-thread proposal](https://github.com/josuttis/jthread/tree/0fa8d394254886c555d6faccd0a3de819b7d47f8) | `jthread_stoken`, `jthread_stopcb`, `jthread_cvcb` | Whole stop-token API, callback construction and cancellable-wait programs; original C++17 implementation | API: PCT; wait: build-only; rounds 20; shards 1 |
| [Boost.Signals2 1.81](https://github.com/boostorg/signals2/tree/ed50b7720e91215975dd74bca2bf9741f9a56798) | `boost_signals2_*` | Whole connection, connection-blocking, deadlock-regression and threading-model programs | PCT; rounds 20; shards 1 |
| [libunifex](https://github.com/facebookexperimental/libunifex/tree/894a2c52ccc40b0849cc36055c2172d661855187) | `libunifex_*` | 106 selected event, scope, mutex and stop-source cases, including complete concurrent set/wait loops | PCT; rounds 20; shards 3 to 10 |
| [stdexec](https://github.com/NVIDIA/stdexec/tree/7cb47fab99080c5874d2afc257a8404339403e9b) | `stdexec_stop_and_queue` | All ten cases from stop-request, atomic intrusive-queue and async-scope stopping suites | PCT; rounds 20; shards 5 |
| [libfork](https://github.com/ConorWilliams/libfork/tree/2f359cdab8150c2624bbe1f904a663180ed52109) | `libfork_deque`, `libfork_example` | Bounded stack and 100-item work-stealing cases, plus the full 10,000-item deque example | Bounded: PCT; example: build-only; rounds Bounded: 20; example: 1; shards Bounded: 2; example: 1 |
| [continuable](https://github.com/Naios/continuable/tree/23a724cf5c3026155550dc802d283d713fdfd97e) | `continuable_functional` | All 35 promise, result, ready-value and executor-dispatch cases from four original files | PCT; rounds 20; shards 12 |
| [Quill](https://github.com/odygrd/quill/tree/4a026e1bd668b22d99bad2b3499c96ddecec1f14) | `quill_{bounded_queue,unbounded_queue,sequential_thread_id}`, `quill_*_stress` | Ten queue/TLS functional cases, plus both complete 163,840-transfer SPSC stress cases | Functional: PCT; stress: build-only; rounds Functional: 20; stress: 1; shards Bounded: 5; unbounded: 4; TLS/stress: 1 |
| [Concurrency Kit](https://github.com/concurrencykit/ck/tree/8f0847cfe57b1479d8e63b89028831d94d0e4d26) | `concurrency_kit_ring_spsc` | Complete SPSC ring C regression, two threads/eight slots, supported compiler-atomic backend | build-only; rounds 20; shards 1 |
| [fmt](https://github.com/fmtlib/fmt/tree/f87a75e15262614ce8aa0e6a0664df9d0823fb92) | `fmt_locking_formatter` | Original million-update locking-formatter regression and compiled fmt runtime | PCT; rounds 20; shards 1 |
| [RE2](https://github.com/google/re2/tree/4be240789d5b322df9f02b7e19c8651f3ccbf205) | `re2_dfa`, `re2_concurrent_dfa` | Two DFA API cases and the complete four-thread concurrent DFA-build case | PCT; rounds API: 20; concurrent: 1; shards API: 2; concurrent: 1 |
| [Boost.Pool 1.81](https://github.com/boostorg/pool/tree/600bcb027379b0670ccecf14f380f77e1264037f) | `boost_pool_threading` | Whole ten-thread allocator stress test, with 20,000 original iterations per thread | PCT; rounds 1; shards 1 |
| [Marl](https://github.com/google/marl/tree/b8406ab0a82524170ead6dd6c371b579bbc28b3e) | `marl_sync`, `marl_workers` | 32 selected synchronization cases, including one-/two-worker configurations and a real two-thread condition-variable handshake | PCT; rounds Existing profile: 20; worker profile: 1; shards Existing: 4; workers: 7 |
| [inkooboo/thread-pool-cpp](https://github.com/inkooboo/thread-pool-cpp/tree/af95dd88daa094f67bbd178b639c7282373a3b09) | `inkooboo_{thread_pool,thread_pool_options,fixed_function}` | All twelve pool, options and fixed-function cases from three original executables | PCT; rounds 20; shards Pool/options: 1; callable: 4 |
| [Asyncpp](https://github.com/asyncpp/asyncpp/tree/c1d3831bbccfe870880c725bee597cf92e508ea7) | `asyncpp_mutex` | Both original coroutine-mutex API cases | PCT; rounds 20; shards 2 |
| [libcoro](https://github.com/jbaldwin/libcoro/tree/277467ffdee1d7f04e93c6b4c72689c6c743f567) | `libcoro_sync_and_pool`, `libcoro_more_sync` | 50 original bounded synchronization and thread-pool cases; vendored Catch2 3.8.1 | PCT; rounds 20; shards 5 and 13 |
| [Boost.Fiber 1.81](https://github.com/boostorg/fiber/tree/3e1770607c88a7a67869bd50fdd70f6da7be19c0) | `boost_fiber_{barrier,promise,packaged_task,fss}_{post,dispatch}` | Eight whole barrier, promise, packaged-task and fiber-local-storage programs; 100 internal cases | PCT; rounds 20; shards 1 |
| [oneTBB 2021.8](https://github.com/oneapi-src/oneTBB/tree/c9497714821c3d443ee44c732609eb6850195ffb) | `onetbb_mutex_api`, `onetbb_queue_api` | Original mutex try-lock conformance across nine mutex variants, plus eleven bounded queue cases; compiled runtime | PCT; rounds Mutex: 20; queues: 1; shards Mutex: 1; queues: 6 |
| [SObjectizer](https://github.com/Stiffstream/sobjectizer/tree/e14e8557824779985c7c010473812407c3d689e5) | `sobjectizer_mpsc_locks` | Complete MPSC lock program: three lock configurations and twelve original checks | PCT; rounds 1; shards 1 |
| [cpp-httplib](https://github.com/yhirose/cpp-httplib/tree/252dbaa505dd19d2e42c7b3bd2a07a8e702c8d09) | `cpp_httplib_thread_pool` | Five bounded worker-pool cases, including four concurrent producers and 400 tasks | PCT; rounds 20; shards 5 |
| [cereal](https://github.com/USCiLab/cereal/tree/22a1b369f39be918ca79206a83c4facd759f9105) | `cereal_versioning`, `cereal_threaded_binary` | Four archive-versioning cases and two complete 100-thread binary-versioning cases | Bounded: PCT; threaded binary: build-only; rounds 1; shards 4 and 2 |
| [binlog](https://github.com/morganstanley/binlog/tree/fd20f5a7592f040141ccbdcc737386235bc8b0cf) | `binlog_session` | 22 of 24 queue, session and writer cases, including two producers and one consumer verifying 2,000 events | PCT; rounds 1; shards 6 |
| [STLab](https://github.com/stlab/stlab/tree/ef9e4eb95654cbf1539c347cae67bf86c9cba2d4) | `stlab_futures` | Six asynchronous future cases asserting values, move-only results and exceptions | PCT; rounds 1; shards 6 |
| [libuv](https://github.com/libuv/libuv/tree/338ac6ac0714e6d8043a2826c9b3bc78e85bb961) | `libuv_threads` | 16 original C thread, TLS, mutex, RWLock, barrier, condition-variable and semaphore cases | PCT; rounds 20; shards 8 |
| [Abseil](https://github.com/abseil/abseil-cpp/tree/76a21a99b8c4a316cb3dc80619df73d24994e76a) | `abseil_barrier_counter` | Five barrier, blocking-counter and call-once cases | PCT; rounds 1; shards 5 |
| [Highway](https://github.com/google/highway/tree/72cc1c9075f9467e53b488e464ae204116ee432c) | `highway_thread_pool` | Three thread-pool assignment, counter and waiter cases | PCT; rounds 1; shards 3 |
| [g3log](https://github.com/KjellKod/g3log/tree/f7014e42e48d52db0c4c973658a8027dbf7a576e) | `g3log_sinks` | Six asynchronous sink lifecycle and dispatch cases | PCT; rounds 1; shards 5 |
| [simdjson](https://github.com/simdjson/simdjson/tree/9846497219e5acf4dccaa20bb99b027a477340a3) | `simdjson_stream` | Eight document-stream cases with threaded parsing enabled | PCT; rounds 1; shards 8 |
| [mimalloc](https://github.com/microsoft/mimalloc/tree/8b08dbb8f9c8db7f01e9abe5b1a981d985e1fa46) | `mimalloc_qsbr` | Complete original QSBR reclamation program with 29 named checks | PCT; rounds 1; shards 1 |
| [nlohmann/json](https://github.com/nlohmann/json/tree/a47170346a791bfac8dbf53be3984853b953e62e) | `nlohmann_file_input` | Whole FILE-input case, 26 assertions, including cross-thread lock-release checks | PCT; rounds 1; shards 1 |
| [Corral](https://github.com/hudson-trading/corral/tree/e9ece78359266efa79fb83a4947cf648f4779fb8) | `corral_synchronization` | 23 original channel and synchronization cases grouped into one Catch2 v2 executable | PCT; rounds 1; shards 1 |
| [asynqro](https://github.com/dkormalev/asynqro/tree/4260820ffd790d27bdf5ed336c63ac49c742d770) | `asynqro_tasks`, `asynqro_tasks_untimed` | Seven worker-task/future cases; untimed task also under PCT | Seven cases: build-only; untimed: PCT; rounds 1; shards 7; untimed: 1 |
| [Sigslot](https://github.com/palacaze/sigslot/tree/b588b791b9cf7eb17ff0a74d8aebd4a61166c2e1) | `sigslot_emission`, `sigslot_recursive` | Complete ten-thread 100,000-emission test and two recursive-signal checks | PCT; rounds Emission: 1; recursive: 20; shards 1 each |
| [Trompeloeil](https://github.com/rollbear/trompeloeil/tree/29a14a3f9cc85937be6a85e684f0722d0af327af) | `trompeloeil_coroutines` | All fourteen coroutine mock cases available with C++20 | PCT; rounds 1; shards 4 |
| [Boost.LEAF](https://github.com/boostorg/leaf/tree/f502e1a9f5378f24fd0a3c38a1bb2df84251906f) | `boost_leaf_capture` | Complete async capture-result program: two batches of 100 tasks with cross-thread error payload checks | PCT; rounds 1; shards 1 |
| [Boost.UUID](https://github.com/boostorg/uuid/tree/1133e97289eb522c6053f1ef18626d2749947faf) | `boost_uuid_{v1,v6}` | Two complete shared-state generator programs: 8,192 UUIDs across eight threads per program, checking uniqueness | PCT; rounds 1; shards 1 each |
| [Boost.Container](https://github.com/boostorg/container/tree/e6e9b064b8e183c74b8fabcf1380e0b61e6c6312) | `boost_container_resources` | Resource API checks and eight-thread default-resource exchange test, 2,000 exchanges per thread; global-new counter excluded | PCT; rounds 1; shards 1 |
| [Boost.Unordered](https://github.com/boostorg/unordered/tree/636164f1357cf217374313820a457c31b50fcfc7) | `boost_unordered_{exclusive,shared}` | Two complete lock API programs; selected cases do not launch competing threads | PCT; rounds 1; shards 1 each |
| [cpp-peglib](https://github.com/yhirose/cpp-peglib/tree/a496af527e9fdb4ec5768145aa6b67e094ed4540) | `cpp_peglib_threads` | All three shared-parser statistics, logger and tracer concurrency cases | PCT; rounds 1; shards 3 |
| [GTL](https://github.com/greg7mdp/gtl/tree/086db6687a8d5bfe40219a54343f35316d4f588b) | `gtl_parallel_map` | Seven locked-map cases, including ten threads performing 10,000 increments in total | PCT; rounds 1; shards 4 |
| [CPR](https://github.com/libcpr/cpr/tree/cdbbd90fb01c29dd52ed3e19f606bb4980e71541) | `cpr_thread_pool` | Eight pool submission, result, exception, resizing and configuration cases | build-only; rounds 1; shards 4 |
| [Trantor](https://github.com/an-tao/trantor/tree/920a1378f1e1b89b9985268fe8841e97e14c170c) | `trantor_buffer` | All five message-buffer unit cases; functional coverage | PCT; rounds 1; shards 3 |
| [RapidJSON](https://github.com/Tencent/rapidjson/tree/24b5e7a8b27f42fa16b96fc70aade9106cf7102f) | `rapidjson_allocators` | All four allocator cases; functional coverage | PCT; rounds 1; shards 4 |
| [Plog](https://github.com/SergiusTheBest/plog/tree/ba0ae3d218c8297181266136b35a92833a605682) | `plog_messages` | Four BDD cases covering conditional logging, scalar/string/container messages; functional coverage | PCT; rounds 1; shards 4 |
| [Boost.Flyweight](https://github.com/boostorg/flyweight/tree/fcd6671d978652a7debe9e2530021b047d50ae41) | `boost_flyweight_basic` | Complete basic program covering three factory/locking policy configurations; functional coverage | PCT; rounds 1; shards 1 |
| [Boost.Interprocess](https://github.com/boostorg/interprocess/tree/06f5e168367408731ea2ba5b1d9428eccdd4a809) | `boost_interprocess_{spin_mutex,semaphore}` | Complete spin-mutex and semaphore programs with original threaded lock-order checks | Spin mutex: PCT; semaphore: build-only; rounds 1; shards 1 each |
| [GoogleTest](https://github.com/google/googletest/tree/6910c9d9165801d8827d628cb72eb7ea9dd538c5) | `googletest_threading` | Twelve mutex, thread wrapper and TLS cases, including thread-exit destruction | PCT; rounds 1; shards 4 |
| [Turf](https://github.com/preshing/turf/tree/29ba08510207cb1ecf4c533a4ca60a60712600ce) | `turf_mutex` | Original four-thread mutex test, 400,000 increments per thread | PCT; rounds 1; shards 1 |
| [Easylogging++](https://github.com/abumq/easyloggingpp/tree/1272515122ce559e77144a8404f419fee0423b81) | `easyloggingpp_registry` | Four registry/hit-counter cases; functional coverage | PCT; rounds 1; shards 4 |
| [Folly](https://github.com/facebook/folly/tree/5ca504b26626e25fc502ff69fdf4e8de20921103) | `folly_atomic_lists` | Seven atomic-list API/lifetime cases; threaded stress excluded; functional coverage | PCT; rounds 1; shards 4 |
| [range-v3](https://github.com/ericniebler/range-v3/tree/5ba39112d2eafbb3c851a16a537f29b445022998) | `range_v3_variant` | Complete utility variant program; functional coverage | PCT; rounds 1; shards 1 |
| [Boost.Asio 1.81](https://github.com/boostorg/asio/tree/7bd62d54858be8f5f9631933e99a36d888624acd) | `boost_asio_pool` | Complete six-case thread-pool program; threaded coverage | PCT; rounds 20; shards 1 |
| [Boost.Beast 1.81](https://github.com/boostorg/beast/tree/5e55b558e0f2f0ddc0be00fa37012b204a2bb6ff) | `beast_handlers` | Complete saved-handler and bind-handler suites: 2 internal cases, 380 checks; functional coverage | PCT; rounds 1; shards 1 |
| [caches](https://github.com/vpetrigo/caches/tree/394c2740ebe7f9b67464766478855d0988c2f32e) | `caches_policies` | All 35 LRU, LFU, FIFO and no-policy cases; functional coverage | PCT; rounds 1; shards 9 |
| [yaml-cpp](https://github.com/jbeder/yaml-cpp/tree/c5e65360373d1d99d6b6848c991cd4fcee435009) | `yaml_cpp_nodes` | 14 binary, output-wrapper and node-clone cases; compiled library instrumented; functional coverage | PCT; rounds 1; shards 5 |
| [EnTT](https://github.com/skypjack/entt/tree/1dcd7aab6548786f7672ff578639188bd2f0d837) | `entt_dispatch` | 15 dispatcher, emitter and monostate cases; functional coverage | PCT; rounds 1; shards 8 |
| [Boost.Filesystem 1.81](https://github.com/boostorg/filesystem/tree/141727b568fad2fecb77b2233a407cf4c00638b8) | `boost_filesystem_paths` | Whole path API program; filesystem implementation instrumented; functional coverage | PCT; rounds 1; shards 1 |
| [Boost.Regex 1.81](https://github.com/boostorg/regex/tree/a851f2141f644eb7cd9cdbe086c36491e52cbfb2) | `boost_regex_quick` | Whole ten-assertion credit-card matching/formatting program; regex runtime instrumented; functional coverage | PCT; rounds 1; shards 1 |
| [Boost.JSON 1.81](https://github.com/boostorg/json/tree/31b10c1b70556dfee414ef12f83d85e7d6443508) | `boost_json_errors` | Whole error/condition suite: 197 checks; JSON runtime instrumented; functional coverage | PCT; rounds 1; shards 1 |
| [Boost.URL 1.81](https://github.com/boostorg/url/tree/19b208d53d67e01c5fe44ad85851c239bcd66b7c) | `boost_url_ipv4` | Whole IPv4 address suite: 56 checks; URL runtime instrumented; functional coverage | PCT; rounds 1; shards 1 |
| [Boost.Serialization 1.81](https://github.com/boostorg/serialization/tree/0ca603daf99888bf059c01ae1bab1b27dbc35ebe) | `boost_serialization_base64` | Whole char/wchar base64 iterator program; filesystem helper instrumented; functional coverage | PCT; rounds 1; shards 1 |
| [foonathan/memory](https://github.com/foonathan/memory/tree/92a5bfc53b97955b3d685af679636e87d0f5d15a) | `foonathan_memory_alignment` | Whole internal alignment file: 4 cases, 49 assertions; alignment implementation instrumented; functional coverage | PCT; rounds 1; shards 4 |
| [rpclib](https://github.com/rpclib/rpclib/tree/463887f16ffcc4cf9ee0421bf25d49165b5e36f9) | `rpclib_dispatch` | Complete dispatcher/binding file: 16 cases; dispatch, response, handler and format implementation instrumented; functional coverage | PCT; rounds 1; shards 5 |
| [DMLC-Core](https://github.com/dmlc/dmlc-core/tree/905766e83063ceb47a8854347ed1477a22994551) | `dmlc_threaded_iterator` | Whole ThreadedIter.basics case: producer/consumer, original ten-item source, resets and recycling; threaded coverage | PCT; rounds 20; shards 1 |
| [andrewrk/libsoundio](https://github.com/andrewrk/libsoundio/tree/49a1f78b50eb0f5a49d096786a95a93874a2592a) | `soundio_ring_buffer` | Whole ring buffer basic assertion case; dummy backend; functional coverage | PCT; rounds 1; shards 1 |
| [madler/zlib](https://github.com/madler/zlib/tree/71747d1d39168833e0cae8ed84b8ce77cb049699) | `zlib_example` | Whole original compression/decompression verification program; seven completion markers | PCT; rounds 1; shards 1 |
| [lz4/lz4](https://github.com/lz4/lz4/tree/4109aa3409caa11583d8538125c4c4fca695238e) | `lz4_blocks` | 10 original bounded decode-error, null-input, alignment and stream-creation cases | PCT; rounds 1; shards 1 |
| [nothings/stb](https://github.com/nothings/stb/tree/003501f6d7a8668ce8b6d875e34dd97ad0d5d5b5) | `stb_sprintf` | Whole original sprintf comparison/assertion program; legacy implementation retained upstream under deprecated/ | PCT; rounds 1; shards 1 |
| [tidwall/btree.c](https://github.com/tidwall/btree.c/tree/48634e841e32c7c1e91d5319002bab4f5f8842f0) | `tidwall_btree_all` | Original searcher case selected with upstream substring filter; all 1,000 original elements | PCT; rounds 1; shards 1 |
| [boostorg/math](https://github.com/boostorg/math/tree/f395de082eca6ee993a15f2bdb90277eda518295) | `boost_math_sign` | Whole original sign/signbit/copysign/changesign file; 1 Boost.Test case, 228 assertions across four numeric types | PCT; rounds 1; shards 1 |
| [boostorg/multiprecision](https://github.com/boostorg/multiprecision/tree/f63a4e5d41cf8ef776b537001407f8fff88ae77f) | `boost_multiprecision_optional` | Whole original optional interoperability assertion program | PCT; rounds 1; shards 1 |
| [boost-ext/sml](https://github.com/boost-ext/sml/tree/498d7b6332e3d4e714f5bd16986b4e8add9fe1ec) | `boost_sml_thread_safe` | Original process_the_same_event callback: two competing threads, three post-join assertions; 20 rounds per seed | PCT; rounds 20; shards 1 |
| [boostorg/stacktrace](https://github.com/boostorg/stacktrace/tree/12e3743e58a7f9235610624f37bbeae83994453a) | `boost_stacktrace_numbers` | Complete numeric conversion/validation program; internal helpers, no stack unwinding; functional coverage | PCT; rounds 1; shards 1 |
| [boostorg/spirit](https://github.com/boostorg/spirit/tree/859fd9cf85e2be2ea284690ce914cb5af47159b3) | `boost_spirit_predicate` | Complete Qi and-predicate program; 2 original parser checks; functional coverage | PCT; rounds 1; shards 1 |
| [boostorg/geometry](https://github.com/boostorg/geometry/tree/13fdbb4a7de0e945f54c20988a8441aa2749f26b) | `boost_geometry_points` | Complete point_xy file; 51 original checks plus one bridge return-status check; functional coverage | PCT; rounds 1; shards 1 |
| [vincentlaucsb/csv-parser](https://github.com/vincentlaucsb/csv-parser/tree/705ea5cf5c38b51cf03a3e4425c3f820b9b532da) | `csv_indexed_pool` | Complete indexed task-pool file; 4 cases, 201 assertions, serial paths and two-/three-worker exception/reuse/generation workloads; threaded and functional coverage | PCT; rounds 20; shards 4 |
| [emil-e/rapidcheck](https://github.com/emil-e/rapidcheck/tree/2c3c4365aca21ef4e612768fdc95b1ce8b39a651) | `rapidcheck_apply_tuple` | Complete ApplyTuple file; 1 grouped Catch case, 3 sections, 9 assertions; deterministic utility coverage; functional coverage | PCT; rounds 1; shards 1 |
| [jeremy-rifkin/cpptrace](https://github.com/jeremy-rifkin/cpptrace/tree/91b6b78e408a8b1c0b7146c9034a03156c082da2) | `cpptrace_views` | Complete string_view and span files; 4 GoogleTest cases; string-view implementation instrumented, no unwinding coverage; functional coverage | PCT; rounds 1; shards 2 |

The campaign runs each configured target with seeds 1729 and 1730. Tests
inside an already registered executable are discovered automatically;
no per-case Bazel targets or hand-maintained case lists are needed. Suite filters
may limit initial coverage, as recorded below.

DNedic's upstream CMake exposes `TEST_MT_TRANSFER_CNT`; the farm uses 64
instead of its native default of 10240. Cache-layout definitions preserve
the upstream defaults (`LOCKFREE_CACHE_COHERENT=1`, cache line length 64).
This includes its existing multithreaded tests without changing their
algorithms or assertions. The native CMake sanitizer flags are not enabled
in this LTest profile.

| [facebook/zstd](https://github.com/facebook/zstd/tree/49cf51799ea051457f57243527aa2058f999f005) | `zstd_work_queues` | 8 original ThreadPool/WorkQueue cases: fixed worker pools and SPSC/SPMC/MPMC queues; threaded | PCT; rounds 20; shards 4 |
| [google/leveldb](https://github.com/google/leveldb/tree/bb74ef739973a70ca9f0d90788a1da89b788c0ad) | `leveldb_no_destructor` | Whole no_destructor_test.cc; 2 cases; functional lifetime utility | PCT; rounds 1; shards 2 |
| [uNetworking/uWebSockets](https://github.com/uNetworking/uWebSockets/tree/838754e2b2e1cc5b580d737843c15e8eeae426a4) | `uwebsockets_topics` | Whole TopicTree.cpp: three callback/check scenarios and original 100-topic loop; functional | PCT; rounds 1; shards 1 |
| [eidheim/Simple-Web-Server](https://github.com/eidheim/Simple-Web-Server/tree/35ebb10782507f887802df64a2b6bfc8b427d81f) | `simple_web_server_status` | Whole status_code_test.cpp; 18 original assertions; functional | PCT; rounds 1; shards 1 |
| [eidheim/Simple-WebSocket-Server](https://github.com/eidheim/Simple-WebSocket-Server/tree/1c4b98e7f22875c7e0280bc8c852c1a1be250a14) | `simple_websocket_crypto` | Whole crypto_test.cpp; original Base64/hash/PBKDF vectors; functional | PCT; rounds 1; shards 1 |
| [boostorg/context](https://github.com/boostorg/context/tree/dbe0b27303c2a834b87ef67ac07e6a8e22f7ad8e) | `boost_context_apply` | Whole test_apply.cpp; original lightweight checks; functional context-call utilities | PCT; rounds 1; shards 1 |
| [chronoxor/CppCommon](https://github.com/chronoxor/CppCommon/tree/9eba9ba6034a2b408a50fb84593adb8730e5e954) | `cppcommon_atomic_queues` | Whole SPSC-ring, MPMC-ring and MPSC-linked queue test files; 3 cases / 61 assertions; functional queue APIs | PCT; rounds 1; shards 3 |
| [ReactiveX/RxCpp](https://github.com/ReactiveX/RxCpp/tree/90758767f7299ff94ba7f359944fde479a7aeb92) | `rxcpp_all_operator` | Whole v4.1.1 operators/all.cpp; 5 grouped scenarios / 10 assertions; functional virtual-time scheduler | PCT; rounds 1; shards 1 |
| [zaphoyd/websocketpp](https://github.com/zaphoyd/websocketpp/tree/4dfe1be74e684acca19ac1cf96cce0df9eac2a2d) | `websocketpp_uri` | Whole test/utility/uri.cpp; 20 grouped cases / 82 assertions; functional | PCT; rounds 1; shards 1 |
| [boostorg/coroutine2](https://github.com/boostorg/coroutine2/tree/d7e1c1c4abcf8c1e90097279e485edea0b253a80) | `boost_coroutine2_api` | Whole test_coroutine.cpp; 20 grouped cases / 112 assertions; cooperative coroutine execution | PCT; rounds 1; shards 1 |
| [boostorg/log](https://github.com/boostorg/log/tree/3f22dbe131908e6d72c47c9d17b221ddae873bfc) | `boost_log_once_blocks` | Whole util_once_block.cpp; 3 grouped cases / 44 assertions, original 20-thread x 100-loop initialization/retry; threaded | PCT; rounds 1; shards 1 |
| [DiligentGraphics/DiligentCore](https://github.com/DiligentGraphics/DiligentCore/tree/c555e4d26de3f414eaf792fa16c0c24827619b17) | `diligent_thread_signals` | 4 original TickSignal cases; fixed one-worker handshakes and signal coalescing; threaded | PCT; rounds 20; shards 2 |
| [nemequ/portable-snippets](https://github.com/nemequ/portable-snippets/tree/84abba93ff3d52c87e08ba81de1cc6615a42b72e) | `portable_atomic_api` | Whole tests/atomic.c; 2 grouped Munit cases, int32/int64 enabled; functional atomic API | PCT; rounds 1; shards 1 |
| [sustrik/libdill](https://github.com/sustrik/libdill/tree/32d0e8b733416208e0412a56490332772bc5c6e1) | `libdill_scheduler_tree` | Whole tests/rbtree.c including original scheduler-tree implementation; functional | PCT; rounds 1; shards 1 |
| [hnes/libaco](https://github.com/hnes/libaco/tree/d00631a9e143a8711c0a6e7b603a72b1e379b661) | `libaco_coroutine_tutorial` | Whole test_aco_tutorial_0.c; original six yields, counter and exit assertions; cooperative coroutine execution | PCT; rounds 1; shards 1 |
| [tidwall/neco](https://github.com/tidwall/neco/tree/84ed4c4f8bc7d5ea471327e63a0e37272cc9b7cb) | `neco_error_contract` | Whole tests/test_errors.c; 4 grouped error-contract helpers; functional | PCT; rounds 1; shards 1 |
| [cginternals/cppfs](https://github.com/cginternals/cppfs/tree/948774623fc39f9380d44728a7e0e92bf5e17863) | `cppfs_paths` | Whole FilePath_test.cpp; 1 case; functional | PCT; rounds 1; shards 1 |
| [Naios/idle](https://github.com/Naios/idle/tree/0948673577001ad729e3111fe476e038e4c342c8) | `idle_flat_set` | Whole core/flat_set.cpp; 1 grouped case / 12 assertions; functional | PCT; rounds 1; shards 1 |
| [google/benchmark](https://github.com/google/benchmark/tree/fbd453799701cdf0fcbdff56dbbb8ab7e6d78534) | `benchmark_statistics` | Whole statistics_gtest.cc; 4 cases; functional worker-runtime statistics | PCT; rounds 1; shards 2 |
| [chaiscript/ChaiScript](https://github.com/chaiscript/ChaiScript/tree/f635b51e3f8e95868210edfc66fdbd8e475710f5) | `chaiscript_async_lifetime` | Whole async_engine_lifetime_test.cpp; original 3 lifetime iterations, two 5,000-iteration async tasks and final result==42 check; threaded | PCT; rounds 1; shards 1 |
| [ninja-build/ninja](https://github.com/ninja-build/ninja/tree/3ccb2270e8ef5a84bb31c4651c0df84440f30362) | `ninja_edit_distance` | Whole edit_distance_test.cc; 4 cases; functional parallel-executor utility | PCT; rounds 1; shards 2 |
| [sogou/workflow](https://github.com/sogou/workflow/tree/0a19fb5a8905d02cf99b1d6c766c0bbf35fda373) | `workflow_uri_parser` | Whole uriparser_unittest.cc; 1 case; functional asynchronous-runtime utility | PCT; rounds 1; shards 1 |
| [emilk/loguru](https://github.com/emilk/loguru/tree/ba2240d19baedc5a6727383040ff309810f0f825) | `loguru_callbacks` | Whole loguru_test.cpp compiled; upstream callback branch selected; 6 original callback checks; functional synchronized logging | PCT; rounds 1; shards 1 |
| [DNedic/lfbb](https://github.com/DNedic/lfbb/tree/4a703deec55d40da026ce3517742fe69788537b5) | `lfbb_buffer_api` | Whole tests/tests.cpp; 9 cases / 20 assertions; functional atomic SPSC bip-buffer API | PCT; rounds 1; shards 3 |
| [Tastyep/TaskManager](https://github.com/Tastyep/TaskManager/tree/df7e9b089b87f102f19b7530d71f59b987c68431) | `taskmanager_priority_queue` | Whole PriorityQueueTest.cpp; 7 cases; functional scheduler queue utility | PCT; rounds 1; shards 2 |
| [ConorWilliams/ConcurrentDeque](https://github.com/ConorWilliams/ConcurrentDeque/tree/1552c895c60b2ca8986abd3f3e4fd38847687d25) | `riften_deque_steal` | 2 original deque cases: basic operations and four competing stealers; 5 assertions; threaded | PCT; rounds 20; shards 2 |
| [hosseinmoein/Leopard](https://github.com/hosseinmoein/Leopard/tree/c7b42a4431e9cae7314e0512b1f64cd537e338d0) | `leopard_parallel_accumulate` | Whole par_accumulate_tester.cc; original five-worker, 10,003-element sum with result assertion; threaded | PCT; rounds 1; shards 1 |
| [attractivechaos/klib](https://github.com/attractivechaos/klib/tree/97a0fcb790b43b9e5da8994f4671021fec036f19) | `klib_strings` | Whole kstring_test.c and kstring.c; original string/line checks and nfail exit status; functional | PCT; rounds 1; shards 1 |
| [skypjack/uvw](https://github.com/skypjack/uvw/tree/bf9c298ea6598e78913c6cd186211412ddac04d6) | `uvw_emitter` | Whole emitter.cpp; 2 cases; functional event dispatch and error reporting | PCT; rounds 1; shards 2 |
| [bloomberg/quantum](https://github.com/bloomberg/quantum/tree/378705317553aeeeb7839d48f81fc83e9c6f3bf4) | `quantum_auxiliary` | Whole quantum_auxiliary_tests.cpp; 2 cases; functional coroutine-runtime utilities | PCT; rounds 1; shards 2 |
| [apache/brpc](https://github.com/apache/brpc/tree/07bcdad23a358a1370d9e6d3b28033e110c30bbe) | `brpc_atomic_operations` | Whole atomicops_unittest.cc; 6 cases; functional x86 atomic API, assembly opaque to LLVM instrumentation | PCT; rounds 1; shards 3 |
| [SFML/SFML](https://github.com/SFML/SFML/tree/20692a5c5de9a320ff12f81068ee35ee26af6e49) | `sfml_angles` | Whole Angle.test.cpp and original SystemUtil.cpp support; 1 case / 153 reported checks; functional | PCT; rounds 1; shards 1 |
| [CrowCpp/Crow](https://github.com/CrowCpp/Crow/tree/618a37246de8348d6a27c9645d13ae416f5cef2a) | `crow_utility` | Whole test_utility.cpp; 9 cases / 79 assertions; functional asynchronous-server utilities | PCT; rounds 1; shards 3 |
| [jlblancoc/nanoflann](https://github.com/jlblancoc/nanoflann/tree/745848938673254ac6494582c63ee43de4d1d22b) | `nanoflann_node_layout` | 3 original node-layout cases including unchanged alignment sweep N=20..1999 step37; functional | PCT; rounds 1; shards 3 |
| [agency-library/agency](https://github.com/agency-library/agency/tree/d4814704501f377d0cda2f4cf92982c85311d461) | `agency_ready_future` | Whole always_ready_future.cpp; future validity/moves/continuations and four std::async conversions; async coverage | PCT; rounds 1; shards 1 |
| [sustrik/libmill](https://github.com/sustrik/libmill/tree/e8937e624757663f5379018cae3f2b3e916afb6c) | `libmill_coroutine_storage` | Whole tests/cls.c; original seven coroutine-local storage assertions; cooperative coroutine execution | PCT; rounds 1; shards 1 |
| [apache/thrift](https://github.com/apache/thrift/tree/e69f8c08fa1581c41f7543a87938a98c2aca2206) | `thrift_uuid` | Whole TUuidTest.cpp and TUuid.cpp; 14 grouped cases; functional threaded-RPC utility | PCT; rounds 1; shards 1 |
| [bdwgc/libatomic_ops](https://github.com/bdwgc/libatomic_ops/tree/c7901207f871e80c973bfeae71f04f7b59c69636) | `libatomic_ops_api` | Nine complete original test_atomic_include.h API helpers; functional; unsupported double-word primitives reported separately | PCT; rounds 1; shards 1 |
| [greensky00/skiplist](https://github.com/greensky00/skiplist/tree/7f44208038857002b83223aeda0321f0f464da6e) | `greensky_containers` | Six original container_test.cc map/set helpers, including lazy-GC variants; original ten-element loops and failure returns; functional | PCT; rounds 1; shards 1 |

| [gperftools/gperftools](https://github.com/gperftools/gperftools/tree/87bb04e13d35c622328e6c36d27f46bdab06f705) | `gperftools_function_ref` | Whole function_ref_test.cc; 2 GoogleTest cases; functional allocator callback utility | PCT; rounds 1; shards 2 |
| [rttrorg/rttr](https://github.com/rttrorg/rttr/tree/7edbd580cfad509a3253c733e70144e36f02ecd4) | `rttr_enum_flags` | Whole enum_flags_test.cpp; 8 grouped cases / 46 checks; functional reflection utility | PCT; rounds 1; shards 1 |
| [redboltz/mqtt_cpp](https://github.com/redboltz/mqtt_cpp/tree/282b0aac345793f785cfc37abced6ec019cebe1c) | `mqtt_value_allocator` | Whole ut_value_allocator.cpp; 7 grouped Boost.Test cases / 126 checks; functional broker allocation utility | PCT; rounds 1; shards 1 |
| [QBDI/QBDI](https://github.com/QBDI/QBDI/tree/3318580550215a0c7a64e9c2476e02eb5fc55f14) | `qbdi_ranges` | Original Range-UnitTest case; 663 checks; functional deterministic interval API | PCT; rounds 1; shards 1 |
| [facil-io/cstl](https://github.com/facil-io/cstl/tree/f1ac61b2f1697030736cca5ec65fedd8b1068620) | `cstl_thread_helpers` | Four complete basic/identity/mutex helpers from tests/threads.c; original thread creation, joining and live identity handshake; threaded | PCT; rounds 1; shards 1 |
| [bloomberg/bde](https://github.com/bloomberg/bde/tree/a4465cdbe7417a3edb4d036542e8622b68a12b05) | `bde_bsllock` | Original bsls_bsllock.t.cpp case 2; guard ownership/release and two child-thread handshakes; threaded | PCT; rounds 1; shards 1 |
| [ned14/quickcpplib](https://github.com/ned14/quickcpplib/tree/15063607c24a5a6cb3bf4fa2770b57bb64e0a840) | `quickcpp_spinlock_api` | Two original binary/shared spinlock cases; 16 checks; functional lock API | PCT; rounds 1; shards 1 |
| [ned14/outcome](https://github.com/ned14/outcome/tree/32f203695dea0073722699890d8f3faca58ff9bb) | `outcome_comparison` | Whole comparison.cpp; 1 grouped case / 28 checks; functional result comparisons | PCT; rounds 1; shards 1 |
| [microsoft/snmalloc](https://github.com/microsoft/snmalloc/tree/429346094239a08cc08e8ae1306fcab052fa8cf7) | `snmalloc_bits` | Whole func/bits/bits.cc; original 64 ctz and 64 clz abort checks; functional allocator bit helpers | PCT; rounds 1; shards 1 |
| [pistacheio/pistache](https://github.com/pistacheio/pistache/tree/a7b0dc9ec01b96b95bde55331d83e27a9bf800b9) | `pistache_typeid` | Whole typeid_test.cc; original seven runtime type-identity checks; functional | PCT; rounds 1; shards 1 |
| [boostorg/process](https://github.com/boostorg/process/tree/3db86ac69f509e2735d4c3fa9f687a3686d7a373) | `boost_process_cstring` | Whole v2/cstring_ref.cpp; 1 grouped Boost.Test case / 42 checks; functional process-runtime string view | PCT; rounds 1; shards 1 |
| [xiph/flac](https://github.com/xiph/flac/tree/e94ff9f68b8e7dbd3e9f8b1ac18a8eca1914f181) | `flac_format` | Whole test_libFLAC/format.c; 175 original sample-rate and UTF-8/comment validity vectors with failure returns; functional threaded encoder utility | PCT; rounds 1; shards 1 |
| [scylladb/seastar](https://github.com/scylladb/seastar/tree/0f51d560d97ebceba7084ae28e94c9fb4ba4fb81) | `seastar_fixed_buffer` | Original fixed circular-buffer test_edge_cases; 24 checks; functional reactor utility | PCT; rounds 1; shards 1 |
| [zeromq/libzmq](https://github.com/zeromq/libzmq/tree/46493370217ac135246617fa2f6ac819d8b61bfc) | `libzmq_atomic_counter` | Whole test_atomics.cpp; 1 native Unity case / 10 checks; functional atomic-counter API | PCT; rounds 1; shards 1 |
| [ithewei/libhv](https://github.com/ithewei/libhv/tree/060a4b6c0cf8ae252741d0a58976376eac02e8c5) | `libhv_base64` | Complete original internal Base64 test helper; two assertions; functional event-runtime encoding utility | PCT; rounds 1; shards 1 |
| [romange/helio](https://github.com/romange/helio/tree/961a34da652ef91ec5ced9c43b70af24473d5478) | `helio_string_sso` | Whole string_view_sso_test.cc; original 100 size iterations / 200 checks; functional fiber-runtime storage | PCT; rounds 1; shards 1 |
| [h2o/h2o](https://github.com/h2o/h2o/tree/8c137fa1da5bb335335483a51cf17efd8af6ac5a) | `h2o_time` | Whole time.c unit suite; 7 picotest checks; functional threaded server time utility | PCT; rounds 1; shards 1 |
| [ConorWilliams/Threadpool](https://github.com/ConorWilliams/Threadpool/tree/a757265d75c189ad0fd0e429c166efb6281f2770) | `thiefpool_waiting` | Original Heterogenous waiting jobs - 2 thread case; two workers, twenty futures / twenty checks; threaded | PCT; rounds 1; shards 1 |
| [google/tcmalloc](https://github.com/google/tcmalloc/tree/56203b7187253d11075d04fdeaacf1c18e157f42) | `tcmalloc_prefetch` | Whole prefetch_test.cc; 9 original sanity checks; functional allocator prefetch API only | PCT; rounds 1; shards 3 |
| [facebook/rocksdb](https://github.com/facebook/rocksdb/tree/4c38c45ac10a73ff933b20610925da828e52c8ae) | `rocksdb_coding` | Six original bounded Coding cases, including overflow, truncation and strings; grouped functional database utility | PCT; rounds 1; shards 1 |
| [drogonframework/drogon](https://github.com/drogonframework/drogon/tree/360980c9cd7205b94a0728a10eaa8cff19656977) | `drogon_ostream` | Whole OStringStreamTest.cc; 7 runtime checks in 1 native case; functional async server utility | PCT; rounds 1; shards 1 |
| [owent/libcopp](https://github.com/owent/libcopp/tree/5415988b5be0c13369d05c0ad2d8cf5e6ce66255) | `libcopp_rc_ptr` | Six original rc_ptr move/factory/ownership cases; supported native GTest backend; functional coroutine utility | PCT; rounds 1; shards 3 |
| [protocolbuffers/protobuf](https://github.com/protocolbuffers/protobuf/tree/f0dc78d7e6e331b8c6bb2d5283e06aa26883ca7c) | `protobuf_stringpiece` | Whole v21.12 stringpiece_unittest.cc; 12 enabled runtime cases; functional arena/runtime string utility | PCT; rounds 1; shards 4 |
| [libevent/libevent](https://github.com/libevent/libevent/tree/d82464a277d0f42703702c4dfd9af6af38595a83) | `libevent_minheap` | Whole regress_minheap.c; original 1024 insertions / 512 erasures and heap checks; functional event-runtime queue | PCT; rounds 1; shards 1 |
| [oatpp/oatpp](https://github.com/oatpp/oatpp/tree/f83d648fd82dc222ef88aabbafb68efbd7d7bf50) | `oatpp_base64` | Whole Base64Test.cpp; three original validity checks and native UnitTest leak reporting; functional async server utility | PCT; rounds 1; shards 1 |

| [eclipse-paho/paho.mqtt.cpp](https://github.com/eclipse-paho/paho.mqtt.cpp/tree/561db58ddc4b2f9fdf652cd072a87bba0e274923) | `paho_buffer_ref` | functional asynchronous MQTT runtime buffer ownership API | PCT; rounds 1; shards 4 |
| [eclipse-paho/paho.mqtt.c](https://github.com/eclipse-paho/paho.mqtt.c/tree/4a939ddb01eea581a32fd6f0adcfee51b91d2601) | `paho_base64` | functional threaded MQTT runtime Base64 vectors; complete original self-test | PCT; rounds 1; shards 1 |
| [cesanta/mongoose](https://github.com/cesanta/mongoose/tree/b766c656158aded41bc16fae43c45d513fca0a3d) | `mongoose_helpers` | functional six complete original HTTP/runtime string and buffer helpers | PCT; rounds 1; shards 1 |
| [google/glog](https://github.com/google/glog/tree/53d58e4531c7c90f71ddab503d915e027432447a) | `glog_stl_logging` | functional synchronized logger STL formatting; complete original executable | PCT; rounds 1; shards 1 |
| [gflags/gflags](https://github.com/gflags/gflags/tree/bdda022e7c34ab865c96fc933604b4b3e617d74d) | `gflags_state_helpers` | functional mutex-protected flag registry and value/state restoration; three complete original helpers | PCT; rounds 1; shards 1 |
| [cisco/openh264](https://github.com/cisco/openh264/tree/1bca62311e447fd9c39fc93de2c4b96cd5ce971c) | `openh264_list` | functional video worker-runtime task-list helpers; original bounded cases | PCT; rounds 1; shards 3 |
| [FFmpeg/FFmpeg](https://github.com/FFmpeg/FFmpeg/tree/0ea6606418c4602a9de5d43657b7b2f56b0f9681) | `ffmpeg_fate_tests` | Four complete concurrent CPU initialization, thread-message queue, FIFO muxer and scaler programs; [validation limits](ffmpeg-redis.md) | PCT; rounds 1; shards 1 per program; UUID smoke manual |
| [google/highwayhash](https://github.com/google/highwayhash/tree/f8381f3331d9c56a9792f9b4a35f61c41108c39e) | `highwayhash_tasks` | threaded original four-worker RunTasks test; three timed tasks and final sum assertion | PCT; rounds 1; shards 1 |
| [urcu/userspace-rcu](https://github.com/urcu/userspace-rcu/tree/645fdc9b720606440a3b1ed74ad394e8eaad796b) | `urcu_atomic_api` | functional RCU atomic API; all original widths/offsets/17-operation vectors, native TAP reporting | PCT; rounds 1; shards 1 |
| [mjansson/rpmalloc](https://github.com/mjansson/rpmalloc/tree/b8455bb84368ea58cc163c62e12b8fa8c4112e8b) | `rpmalloc_overflow` | functional threaded allocator calloc multiplication-overflow rejection; complete original helper | PCT; rounds 1; shards 1 |
| [KDAB/KDBindings](https://github.com/KDAB/KDBindings/tree/4b76386c2f5f3a3e288e4a78157ad0180117643c) | `kdbindings_evaluator` | threaded complete ConnectionEvaluator case including two-thread deferred connection/emission subcases | PCT; rounds 1; shards 1 |
| [Cylix/cpp_redis](https://github.com/Cylix/cpp_redis/tree/de0e2665ab2fb058f8dd378aac2462ddc053e119) | `cpp_redis_reply` | functional asynchronous Redis client reply value/error API | PCT; rounds 1; shards 3 |
| [pocoproject/poco](https://github.com/pocoproject/poco/tree/b6147eed0e69c92fdf8764eab2c197afa5296c53) | `poco_byte_order` | functional worker runtime byte-order suite; all four original CppUnit cases with native engine | PCT; rounds 1; shards 1 |
| [Mbed-TLS/mbedtls](https://github.com/Mbed-TLS/mbedtls/tree/22098d41c6620ce07cf8a0134d37302355e1e5ef) | `mbedtls_base64` | functional TLS runtime Base64 vectors; complete original built-in self-test at v3.6.3 | PCT; rounds 1; shards 1 |
| [Alairion/not-enough-standards](https://github.com/Alairion/not-enough-standards/tree/9013a68ab88ded4b2ad07b594b5e5cb4d40c685c) | `nes_thread_pool` | threaded complete original task checkpoint/fence smoke test; original hardware-concurrency worker count | PCT; rounds 1; shards 1 |
| [DanEngelbrecht/bikeshed](https://github.com/DanEngelbrecht/bikeshed/tree/99237939acb93f71c0c02cfcb39ef88883659e39) | `bikeshed_tasks` | functional lock-free task scheduler; complete original SingleTask native JCTest case | PCT; rounds 1; shards 1 |
| [PlatformLab/NanoLog](https://github.com/PlatformLab/NanoLog/tree/2a94d70f9d1db4da416053b1b926387fa068a59b) | `nanolog_packer` | functional asynchronous logger pack/unpack and nibbler vectors; excludes original death-test case | PCT; rounds 1; shards 4 |
| [davisking/dlib](https://github.com/davisking/dlib/tree/9dfc591c950a45f7cdc399b961473927da4e892f) | `dlib_byte_order` | functional threaded runtime byte-order conversions; complete original registered tester with native framework support | PCT; rounds 1; shards 1 |
| [libplctag/libplctag](https://github.com/libplctag/libplctag/tree/7712ed7f1ee05ba0ebfca641b3f5c43da52a66ed) | `libplctag_platform_strings` | functional PLC worker runtime integer/float conversion; complete original stale-errno regression executable | PCT; rounds 1; shards 1 |
| [redis/hiredis](https://github.com/redis/hiredis/tree/5bb7f030f6631b243438cf0fdd3be84352b905bb) | `hiredis_protocol` | functional Redis TLS/thread-locking runtime command formatting and reply parser; two complete original helpers | PCT; rounds 1; shards 1 |
| [grpc/grpc](https://github.com/grpc/grpc/tree/32a21d399e1351de5ea34059233ef8f5cb3e7261) | `grpc_bitset` | functional RPC worker runtime bitset initialization/full-set and integer/empty vectors; original loops unchanged | PCT; rounds 1; shards 4 |
| [nghttp2/nghttp2](https://github.com/nghttp2/nghttp2/tree/d76b8331d16200df3d969d94438a96495ffbe42b) | `nghttp2_base64` | functional threaded HTTP/2 server runtime Base64 vectors; complete original native Munit suite at v1.61.0 | PCT; rounds 1; shards 1 |
| [redis/redis](https://github.com/redis/redis/tree/a76a3689a0706dcec7955051e09bdba8dc7cefd8) | `redis_crc64` (manual) | Concurrent server retained; serial internal C groups excluded; server/driver integration pending | build-only default; CRC64 smoke manual |
| [log4cplus/log4cplus](https://github.com/log4cplus/log4cplus/tree/1747e1617bfc57c47ffb684e8b0598f54eb949bc) | `log4cplus_strings` | functional synchronized logging runtime string helpers; complete original Catch case and all sections | PCT; rounds 1; shards 1 |
| [civetweb/civetweb](https://github.com/civetweb/civetweb/tree/d7ba35bbb649209c66e582d5a0244ba988a15159) | `civetweb_helpers` | functional web worker runtime MIME/case comparison/query/URL helpers; five complete original Check cases, native engine no-fork mode; pinned published v1.16 | PCT; rounds 1; shards 1 |

## Framework engines

- [GoogleTest 1.16.0](https://github.com/google/googletest/tree/6910c9d9165801d8827d628cb72eb7ea9dd538c5)
  is built from pinned sources, without the LTest plugin.
- [Catch2 3.3.2](https://github.com/catchorg/Catch2/tree/3f0283de7a9c43200033da996ff9093be3ac84dc)
  matches DNedic's upstream dependency. Its pinned amalgamated engine is
  built normally; modular headers and a default user configuration expose
  the original test macros.
- Boost.Test uses the worker image's Boost 1.81 headers. Its engine is
  built separately without instrumentation. The small main adapter and
  consumer tests are instrumented. The image's package/compiler fingerprint
  participates in remote action keys.
- DeveloperPaul123's tests use their upstream [doctest 2.5.3](https://github.com/doctest/doctest/tree/2d0a9359a60c51affe2a9bebb1be1dca47868151).
  Taskflow retains its vendored doctest 2.4.7. Each framework's discovery
  companion and instrumented executable compile the same test sources.

- libcuckoo retains its vendored Acutest engine and test registry. The
  original runner compiles natively with its main renamed; a small
  instrumented entry bridge calls it. All unit-test bodies, including the
  C API wrapper implementation, are instrumented. Cases are listed with
  `--list`, filtered and partitioned automatically. Native TAP must report
  exactly one intended case per round. Acutest's own subprocess execution
  is disabled because LTest already controls fresh-child attempts.

- stdexec uses its required [Catch2 3.14.0](https://github.com/catchorg/Catch2/tree/b670de4fe12ac7c5e858b7de3a14fb4bd18c760e)
  as a separate pinned framework engine. Its supported POSIX-signal
  handlers are disabled, matching the upstream test configuration. Earlier
  consumers retain their original framework versions.

Instrumenting the complete Boost.Test engine initially caused
`counter_wraparound` to exceed its built-in 10-second wall-clock alarm.
The native Docker control passed that case with 39,402 assertions. After
separating the framework engine, all 16 selected cases passed under RR and
random, including `counter_wraparound`. The alarm and test body remain
unchanged.

The five-project expansion keeps each upstream framework engine native:
cereal retains doctest 2.4.7, binlog retains its doctest 2.4.6 wrapper and
extensions, and STLab uses the pinned doctest dependency. Cereal's generated
translation unit removes only the framework implementation directive; all
test bodies remain byte-for-byte intact. STLab retains its original `main`
and its required `pre_exit()` call. The Linux execution configuration is
generated from upstream templates, including the default hardware-sized
pool and source-archive version fallback of 0.0.0. The execution split is
only a required dependency, not an additional tested project.

libuv's `TEST_IMPL` declarations are read automatically from six unchanged
C test sources to generate GoogleTest registrations. The original C bodies
and assertion macros execute directly. The Linux C implementation is built
both natively for discovery and with LTest instrumentation for exploration.
The doctest adapter translates `!` exclusions into doctest's native
`--test-case-exclude` option for both discovery and execution; an adapter
regression guards this distinction.

## Coverage limits

The table describes configured selections. It does not establish that every
profile passes or that every test exercises concurrent behavior. Functional
selections in qualifying concurrent products are identified separately.

Upstream test bodies, assertions, worker counts and loop bounds remain intact.
Framework engines and required native helpers stay native; consumer code is
instrumented. Project definitions record manual selections and excluded cases.

Timeouts, child crashes and incomplete reports are infrastructure outcomes.
Reported assertions and deadlocks require diagnosis before attribution to an
upstream library; clock-sensitive tests may expose runtime-model limitations.
Use the [coverage audit](concurrency-coverage.md),
[FFmpeg/Redis contracts](ffmpeg-redis.md) and project-local metadata for detailed
selection boundaries and unresolved outcomes.
