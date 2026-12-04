# Concurrency eligibility audit

Audit date: 2026-10-28. Every pinned source archive was reviewed from the Docker
Bazel source cache. This policy applies to the entire farm catalog.

A project qualifies when its product sources implement worker/task execution,
synchronization, atomic shared-state management, or deliberate per-thread state
isolation. General-purpose libraries can qualify through internal concurrency
code. Examples, benchmarks, vendored dependencies, native test engines and
formatting/serialization adapters for atomic types do not independently qualify
the containing project. A repository without qualifying product code can stay
only when a retained consumer requires it, with the dependency path recorded.
A shared-pointer type or a thread-safety claim alone is insufficient evidence.

Eligibility is separate from selected-test coverage. Several retained projects
currently run functional tests; that does not demonstrate concurrent execution
of their internal synchronization code. The source catalog marks functional
selections. Newly added profiles should prefer existing bounded concurrent tests
and keep original test bodies, assertions, loop bounds and worker counts intact.
Respect the requested popularity cutoff and retain native framework engines.

The [LLVM TSan corpus](../comparison/llvm_tsan/README.md) is an opt-in campaign
outside the default farm catalog. The pinned runtime implements synchronization
tracking in [tsan_rtl_mutex.cpp](https://github.com/llvm/llvm-project/blob/llvmorg-19.1.7/compiler-rt/lib/tsan/rtl/tsan_rtl_mutex.cpp)
and uses its upstream lit recipes and FileCheck verdicts for native regression tests.

The [GenMC corpus](../comparison/genmc/README.md) is also opt-in. The pinned
interpreter models thread creation, joins and mutex operations in
[Execution.cpp](https://github.com/MPI-SWS/genmc/blob/v0.20.0/lli/Runtime/Execution.cpp).
The pinned GoogleTest and RapidCheck archives build GenMC's
[upstream unit tests](https://github.com/MPI-SWS/genmc/blob/v0.20.0/tests/unit/CMakeLists.txt).

The [Relacy corpus](../comparison/relacy/README.md) runs its upstream test
executables. Relacy implements its modeled thread scheduler in
[context.hpp](https://github.com/dvyukov/relacy/blob/v0.1.0/relacy/context.hpp)
and atomic operations in
[atomic.hpp](https://github.com/dvyukov/relacy/blob/v0.1.0/relacy/atomic.hpp).

At the cleanup checkpoint, the audit removed 69 source repositories, 71 default PCT profiles, 167 root
build declarations, 69 overlays and 29 exclusive bridge/support files. The
post-cleanup build had 123 pinned archives: 111 classified by product concurrency
implementation and 12 by framework/helper dependency role. A dependency-role
archive may itself contain synchronization or also have an upstream test profile.
Different framework revisions remain separate archives. That source
table had 111 project rows; archive counts and project rows are different units.
The expansions below add 89 qualifying projects and their required helpers.
Current totals are 200 project rows and 217 archives: 200 project implementation
roles and 17 dependency archive roles.

The default project campaign has 473 PCT profiles / 3,722 two-seed shard
actions. These configured counts include failing and incomplete selections.
Manual profiles, the stack regression and native controls are separate. See the
[coverage audit](concurrency-coverage.md) for boundaries. The installed LTest SDK
is a declared build dependency.

## Retained product implementations

Each link names an implementation location at the pinned revision. These are
repository-eligibility findings, not claims that the current selected test
executes that implementation. Full source hashes/snippets and broader scan
results are saved with the ignored audit evidence.

| Repository | Archive | Product-code evidence |
| --- | --- | --- |
| [khizmax/libcds](https://github.com/khizmax/libcds) | `libcds` | [cds/algo/flat_combining/kernel.h:228](https://github.com/khizmax/libcds/blob/9985d2a87feaa3e92532e28f4ab762a82855a49c/cds/algo/flat_combining/kernel.h#L228) — Lock guard for flat-combining shared operations |
| [boostorg/atomic](https://github.com/boostorg/atomic) | `boost_atomic` | [include/boost/atomic/atomic.hpp:53](https://github.com/boostorg/atomic/blob/561fc75391b709a985aa4221c822ca0584b47d92/include/boost/atomic/atomic.hpp#L53) — BOOST_STATIC_ASSERT_MSG(sizeof(value_type) > 0u, "boost::atomic<T> requires T to be a complete type"); |
| [efficient/libcuckoo](https://github.com/efficient/libcuckoo) | `libcuckoo` | [libcuckoo/bucket_container.hh:355](https://github.com/efficient/libcuckoo/blob/0dd0b4d68fef76791a17950fde1a24f2328a58fe/libcuckoo/bucket_container.hh#L355) — std::atomic<size_type> hashpower_; |
| [copperspice/cs_libguarded](https://github.com/copperspice/cs_libguarded) | `libguarded` | [src/cs_lr_guarded.h:125](https://github.com/copperspice/cs_libguarded/blob/c438f3feb75f0a802113edff5619bdc6afa81ba0/src/cs_lr_guarded.h#L125) — Left/right guarded object manages readers with atomic counts |
| [boostorg/smart_ptr](https://github.com/boostorg/smart_ptr) | `boost_smart_ptr` | [include/boost/smart_ptr/detail/atomic_count_gcc.hpp:41](https://github.com/boostorg/smart_ptr/blob/331c50132ba92f0b05b1672cced9dbaee6614c32/include/boost/smart_ptr/detail/atomic_count_gcc.hpp#L41) — using __gnu_cxx::__atomic_add; |
| [yohhoy/yamc](https://github.com/yohhoy/yamc) | `yamc` | [include/checked_mutex.hpp:79](https://github.com/yohhoy/yamc/blob/4e015a7e8eb0d61c34e6928676c8c78881a72d73/include/checked_mutex.hpp#L79) — Mutex-guarded ownership checks |
| [boostorg/lockfree](https://github.com/boostorg/lockfree) | `boost_lockfree` | [include/boost/lockfree/detail/atomic.hpp:65](https://github.com/boostorg/lockfree/blob/fdd4d0632dd0904f6e9c656c45397fe8ef985bc9/include/boost/lockfree/detail/atomic.hpp#L65) — using boost::atomic; |
| [Maratyszcza/pthreadpool](https://github.com/Maratyszcza/pthreadpool) | `pthreadpool` | [src/pthreads.c:87](https://github.com/Maratyszcza/pthreadpool/blob/560c60d342a76076f0557a3946924c6478470044/src/pthreads.c#L87) — pthread_mutex_lock(&threadpool->completion_mutex); |
| [David-Haim/concurrencpp](https://github.com/David-Haim/concurrencpp) | `concurrencpp` | [include/concurrencpp/executors/manual_executor.h:16](https://github.com/David-Haim/concurrencpp/blob/7a88f5401e15e1b64acae70077e40df1a5a9f6bf/include/concurrencpp/executors/manual_executor.h#L16) — mutable std::mutex m_lock; |
| [DeveloperPaul123/thread-pool](https://github.com/DeveloperPaul123/thread-pool) | `dp_thread_pool` | [include/thread_pool/thread_pool.h:34](https://github.com/DeveloperPaul123/thread-pool/blob/593347df59bc5d76b5541e47913711ce1d740b06/include/thread_pool/thread_pool.h#L34) — typename ThreadType = std::jthread> |
| [DNedic/lockfree](https://github.com/DNedic/lockfree) | `dnedic_lockfree` | [lockfree/spsc/queue.hpp:100](https://github.com/DNedic/lockfree/blob/9f8d828485507d09931e3593aaa3efa794e58a46/lockfree/spsc/queue.hpp#L100) — Atomic read/write indexes in the SPSC queue |
| [erez-strauss/lockfree_mpmc_queue](https://github.com/erez-strauss/lockfree_mpmc_queue) | `es_mpmc_queue` | [mpmc_queue.h:140](https://github.com/erez-strauss/lockfree_mpmc_queue/blob/aef66f268f2b32143eb93ef857529025349c1f48/mpmc_queue.h#L140) — false  // clang++ uses builtin for std::atomic<__int128> |
| [mpoeter/xenium](https://github.com/mpoeter/xenium) | `xenium` | [xenium/chase_work_stealing_deque.hpp:64](https://github.com/mpoeter/xenium/blob/1c449ae953ce2a440b0d16c5ed1181d2754860ab/xenium/chase_work_stealing_deque.hpp#L64) — std::atomic<std::size_t> _bottom; |
| [max0x7ba/atomic_queue](https://github.com/max0x7ba/atomic_queue) | `atomic_queue` | [include/atomic_queue/atomic_queue.h:220](https://github.com/max0x7ba/atomic_queue/blob/b7f1befe89446752767243c5e5550779a9a5eed2/include/atomic_queue/atomic_queue.h#L220) — static_assert(std::atomic<T>::is_always_lock_free, "Queue element type T is not atomic. Use AtomicQueue2/AtomicQueueB2 for such element types."); |
| [cameron314/readerwriterqueue](https://github.com/cameron314/readerwriterqueue) | `readerwriterqueue` | [atomicops.h:233](https://github.com/cameron314/readerwriterqueue/blob/6867b56452352acf077fccd5f6cc7e3a8cfde0fb/atomicops.h#L233) — case memory_order_acquire: AE_TSAN_ANNOTATE_ACQUIRE(); std::atomic_thread_fence(std::memory_order_acquire); break; |
| [cameron314/concurrentqueue](https://github.com/cameron314/concurrentqueue) | `concurrentqueue` | [concurrentqueue.h:110](https://github.com/cameron314/concurrentqueue/blob/683b9e31ea15eb69f1b81cc1defc7850d5f20b71/concurrentqueue.h#L110) — static_assert(sizeof(std::thread::id) == 4 \|\| sizeof(std::thread::id) == 8, "std::thread::id is expected to be either 4 or 8 bytes"); |
| [taskflow/taskflow](https://github.com/taskflow/taskflow) | `taskflow` | [taskflow/core/executor.hpp:1288](https://github.com/taskflow/taskflow/blob/9d9cea031a7f4c8ec97179668c34ee47378e5a99/taskflow/core/executor.hpp#L1288) — Executor starts worker threads |
| [rigtorp/MPMCQueue](https://github.com/rigtorp/MPMCQueue) | `mpmcqueue` | [include/rigtorp/MPMCQueue.h:107](https://github.com/rigtorp/MPMCQueue/blob/b9808ede08f26fa9df4df4e081d19cace8f6c6ea/include/rigtorp/MPMCQueue.h#L107) — alignas(hardwareInterferenceSize) std::atomic<size_t> turn = {0}; |
| [rigtorp/SPSCQueue](https://github.com/rigtorp/SPSCQueue) | `spscqueue` | [include/rigtorp/SPSCQueue.h:232](https://github.com/rigtorp/SPSCQueue/blob/59a6a938513ea5004817383711ed35d32385d3ee/include/rigtorp/SPSCQueue.h#L232) — alignas(kCacheLineSize) std::atomic<size_t> writeIdx_ = {0}; |
| [boostorg/sync](https://github.com/boostorg/sync) | `boost_sync` | [include/boost/sync/detail/condition_variables/basic_condition_variable_windows.hpp:142](https://github.com/boostorg/sync/blob/afe18948b4fd6ca1a0cc26c906eb9a4801c19033/include/boost/sync/detail/condition_variables/basic_condition_variable_windows.hpp#L142) — boost::atomic< std::size_t > m_total_waiter_count; |
| [lewissbaker/cppcoro](https://github.com/lewissbaker/cppcoro) | `cppcoro` | [include/cppcoro/async_auto_reset_event.hpp:64](https://github.com/lewissbaker/cppcoro/blob/391215262bd40d68ac6534810164131f5f9eb148/include/cppcoro/async_auto_reset_event.hpp#L64) — mutable std::atomic<std::uint64_t> m_state; |
| [greg7mdp/parallel-hashmap](https://github.com/greg7mdp/parallel-hashmap) | `parallel_hashmap` | [parallel_hashmap/phmap.h:2560](https://github.com/greg7mdp/parallel-hashmap/blob/47941057f21a1605749a59ecf8effac3698a7224/parallel_hashmap/phmap.h#L2560) — static thread_local size_t counter = 0; |
| [microsoft/L4](https://github.com/microsoft/L4) | `l4` | [inc/L4/Epoch/EpochActionManager.h:40](https://github.com/microsoft/L4/blob/5971802ed808d32cfda31d8dca9dd809a0a2d68a/inc/L4/Epoch/EpochActionManager.h#L40) — using Lock = std::lock_guard<Mutex>; |
| [alibaba/async_simple](https://github.com/alibaba/async_simple) | `async_simple` | [async_simple/Executor.h:180](https://github.com/alibaba/async_simple/blob/0c7a12b5882b2c23628117966d85fa91f26abd8c/async_simple/Executor.h#L180) — std::thread([this, func = std::move(func), dur, slot]() { |
| [wqking/eventpp](https://github.com/wqking/eventpp) | `eventpp` | [include/eventpp/callbacklist.h:175](https://github.com/wqking/eventpp/blob/1224dd6c9bd4577d686ac42334fc545997f5ece1/include/eventpp/callbacklist.h#L175) — std::lock_guard<Mutex> lockGuard(mutex); |
| [gabime/spdlog](https://github.com/gabime/spdlog) | `spdlog` | [include/spdlog/async.h:43](https://github.com/gabime/spdlog/blob/6d9805df3f588402b17073dcd13eb569ceda864d/include/spdlog/async.h#L43) — std::lock_guard<std::recursive_mutex> tp_lock(mutex); |
| [facebookincubator/dispenso](https://github.com/facebookincubator/dispenso) | `dispenso` | [dispenso/async_request.h:102](https://github.com/facebookincubator/dispenso/blob/6fec816d57c5751b260f900d5c15a1b958a7604f/dispenso/async_request.h#L102) — alignas(kCacheLineSize) std::atomic<RequestState> state_ = {kNone}; |
| [bloomen/transwarp](https://github.com/bloomen/transwarp) | `transwarp` | [include/transwarp.h:803](https://github.com/bloomen/transwarp/blob/4c7b2e492b6c389f76d3e4001aeecf4ff516b22c/include/transwarp.h#L803) — Thread-pool worker wakeup condition variable |
| [YACLib/YACLib](https://github.com/YACLib/YACLib) | `yaclib` | [include/yaclib/coro/shared_mutex.hpp:29](https://github.com/YACLib/YACLib/blob/fcc3c914d1fd9cf0ee91f858b67f58d69c125ae0/include/yaclib/coro/shared_mutex.hpp#L29) — std::lock_guard lock{_lock}; |
| [chriskohlhoff/asio](https://github.com/chriskohlhoff/asio) | `asio` | [include/asio/detail/atomic_count.hpp:42](https://github.com/chriskohlhoff/asio/blob/026dce530a6c39a8aa6d98e5177482310c4a01e5/include/asio/detail/atomic_count.hpp#L42) — typedef std::atomic<long> atomic_count; |
| [chenshuo/muduo](https://github.com/chenshuo/muduo) | `muduo` | [muduo/base/AsyncLogging.h:63](https://github.com/chenshuo/muduo/blob/f1fc77e0c13b80e5086ff457362c8a86d1b609d4/muduo/base/AsyncLogging.h#L63) — std::atomic<bool> running_; |
| [boostorg/thread](https://github.com/boostorg/thread) | `boost_thread` | [include/boost/thread/barrier.hpp:220](https://github.com/boostorg/thread/blob/743d19d7d337af9705a882f55907e3b7622514b3/include/boost/thread/barrier.hpp#L220) — boost::unique_lock < boost::mutex > lock(m_mutex); |
| [tlx/tlx](https://github.com/tlx/tlx) | `tlx` | [tlx/algorithm/parallel_multiway_merge.hpp:76](https://github.com/tlx/tlx/blob/2dd63ab839909f0b43cd02108a1869c4670b2c8e/tlx/algorithm/parallel_multiway_merge.hpp#L76) — size_t num_threads = std::thread::hardware_concurrency()) |
| [tinycthread/tinycthread](https://github.com/tinycthread/tinycthread) | `tinycthread` | [source/tinycthread.c:56](https://github.com/tinycthread/tinycthread/blob/6957fc8383d6c7db25b60b8c849b29caab1caaee/source/tinycthread.c#L56) — int mtx_init(mtx_t *mtx, int type) |
| [josuttis/jthread](https://github.com/josuttis/jthread) | `jthread` | [source/condition_variable_any2.hpp:42](https://github.com/josuttis/jthread/blob/0fa8d394254886c555d6faccd0a3de819b7d47f8/source/condition_variable_any2.hpp#L42) — std::mutex m = {}; |
| [boostorg/signals2](https://github.com/boostorg/signals2) | `boost_signals2` | [include/boost/signals2/detail/lwm_pthreads.hpp:34](https://github.com/boostorg/signals2/blob/ed50b7720e91215975dd74bca2bf9741f9a56798/include/boost/signals2/detail/lwm_pthreads.hpp#L34) — pthread_mutex_t m_; |
| [facebookexperimental/libunifex](https://github.com/facebookexperimental/libunifex) | `libunifex` | [include/unifex/async_auto_reset_event.hpp:91](https://github.com/facebookexperimental/libunifex/blob/894a2c52ccc40b0849cc36055c2172d661855187/include/unifex/async_auto_reset_event.hpp#L91) — std::mutex mutex_; |
| [NVIDIA/stdexec](https://github.com/NVIDIA/stdexec) | `stdexec` | [include/exec/asio/completion_token.hpp:185](https://github.com/NVIDIA/stdexec/blob/7cb47fab99080c5874d2afc257a8404339403e9b/include/exec/asio/completion_token.hpp#L185) — std::recursive_mutex           m_; |
| [ConorWilliams/libfork](https://github.com/ConorWilliams/libfork) | `libfork` | [include/libfork/core/ext/deque.hpp:13](https://github.com/ConorWilliams/libfork/blob/2f359cdab8150c2624bbe1f904a663180ed52109/include/libfork/core/ext/deque.hpp#L13) — #include <atomic>      // for atomic, atomic_thread_fence, memory_order, memo... |
| [Naios/continuable](https://github.com/Naios/continuable) | `continuable` | [include/continuable/detail/connection/connection-all.hpp:62](https://github.com/Naios/continuable/blob/23a724cf5c3026155550dc802d283d713fdfd97e/include/continuable/detail/connection/connection-all.hpp#L62) — std::atomic<std::size_t> left_; |
| [taskflow/work-stealing-queue](https://github.com/taskflow/work-stealing-queue) | `taskflow_wsq` | [wsq.hpp:45](https://github.com/taskflow/work-stealing-queue/blob/5f1eb7eefcf8f7d5b4c018b5423fbab7c0fb5a04/wsq.hpp#L45) — std::atomic<T>* S; |
| [odygrd/quill](https://github.com/odygrd/quill) | `quill` | [include/quill/Backend.h:48](https://github.com/odygrd/quill/blob/4a026e1bd668b22d99bad2b3499c96ddecec1f14/include/quill/Backend.h#L48) — std::call_once(detail::BackendManager::instance().get_start_once_flag(), |
| [mbrossard/threadpool](https://github.com/mbrossard/threadpool) | `mbrossard_threadpool` | [src/threadpool.c:74](https://github.com/mbrossard/threadpool/blob/9f7df71c1274fbb6af5a25a1d190044d9c1eda08/src/threadpool.c#L74) — pthread_mutex_t lock; |
| [concurrencykit/ck](https://github.com/concurrencykit/ck) | `concurrency_kit` | [include/ck_pr.h:110](https://github.com/concurrencykit/ck/blob/8f0847cfe57b1479d8e63b89028831d94d0e4d26/include/ck_pr.h#L110) — CK_PR_FENCE_EMIT(atomic_load) |
| [fmtlib/fmt](https://github.com/fmtlib/fmt) | `fmt` | [include/fmt/format-inl.h:1481](https://github.com/fmtlib/fmt/blob/f87a75e15262614ce8aa0e6a0664df9d0823fb92/include/fmt/format-inl.h#L1481) — FILE locking/unlocking for shared output |
| [google/re2](https://github.com/google/re2) | `re2` | [re2/dfa.cc:126](https://github.com/google/re2/blob/4be240789d5b322df9f02b7e19c8651f3ccbf205/re2/dfa.cc#L126) — std::atomic<State*> next_[0];   // Outgoing arrows from State, |
| [boostorg/pool](https://github.com/boostorg/pool) | `boost_pool` | [include/boost/pool/detail/mutex.hpp:48](https://github.com/boostorg/pool/blob/600bcb027379b0670ccecf14f380f77e1264037f/include/boost/pool/detail/mutex.hpp#L48) — typedef std::mutex default_mutex; |
| [google/marl](https://github.com/google/marl) | `marl` | [include/marl/blockingcall.h:37](https://github.com/google/marl/blob/b8406ab0a82524170ead6dd6c371b579bbc28b3e/include/marl/blockingcall.h#L37) — auto thread = std::thread( |
| [inkooboo/thread-pool-cpp](https://github.com/inkooboo/thread-pool-cpp) | `inkooboo_thread_pool` | [include/thread_pool/mpmc_bounded_queue.hpp:96](https://github.com/inkooboo/thread-pool-cpp/blob/af95dd88daa094f67bbd178b639c7282373a3b09/include/thread_pool/mpmc_bounded_queue.hpp#L96) — std::atomic<size_t> sequence; |
| [asyncpp/asyncpp](https://github.com/asyncpp/asyncpp) | `asyncpp` | [include/asyncpp/channel.h:26](https://github.com/asyncpp/asyncpp/blob/c1d3831bbccfe870880c725bee597cf92e508ea7/include/asyncpp/channel.h#L26) — std::atomic<bool> m_closed{false}; |
| [jbaldwin/libcoro](https://github.com/jbaldwin/libcoro) | `libcoro` | [include/coro/condition_variable.hpp:159](https://github.com/jbaldwin/libcoro/blob/277467ffdee1d7f04e93c6b4c72689c6c743f567/include/coro/condition_variable.hpp#L159) — std::atomic<bool> m_awaiter_completed{false}; |
| [boostorg/fiber](https://github.com/boostorg/fiber) | `boost_fiber` | [include/boost/fiber/algo/algorithm.hpp:33](https://github.com/boostorg/fiber/blob/3e1770607c88a7a67869bd50fdd70f6da7be19c0/include/boost/fiber/algo/algorithm.hpp#L33) — std::atomic< std::size_t >    use_count_{ 0 }; |
| [oneapi-src/oneTBB](https://github.com/oneapi-src/oneTBB) | `onetbb` | [include/oneapi/tbb/collaborative_call_once.h:45](https://github.com/oneapi-src/oneTBB/blob/c9497714821c3d443ee44c732609eb6850195ffb/include/oneapi/tbb/collaborative_call_once.h#L45) — std::atomic<std::int64_t> m_ref_count{0}; |
| [Stiffstream/sobjectizer](https://github.com/Stiffstream/sobjectizer) | `sobjectizer` | [dev/so_5/disp/active_obj/pub.cpp:138](https://github.com/Stiffstream/sobjectizer/blob/e14e8557824779985c7c010473812407c3d689e5/dev/so_5/disp/active_obj/pub.cpp#L138) — Dispatcher locks shared state |
| [yhirose/cpp-httplib](https://github.com/yhirose/cpp-httplib) | `cpp_httplib` | [httplib.h:207](https://github.com/yhirose/cpp-httplib/blob/252dbaa505dd19d2e42c7b3bd2a07a8e702c8d09/httplib.h#L207) — ((std::max)(8u, std::thread::hardware_concurrency() > 0                      \ |
| [USCiLab/cereal](https://github.com/USCiLab/cereal) | `cereal` | [include/cereal/details/static_object.hpp:92](https://github.com/USCiLab/cereal/blob/22a1b369f39be918ca79206a83c4facd759f9105/include/cereal/details/static_object.hpp#L92) — LockGuard(std::mutex & m) : lock(m) {} |
| [morganstanley/binlog](https://github.com/morganstanley/binlog) | `binlog` | [include/binlog/Session.hpp:193](https://github.com/morganstanley/binlog/blob/fd20f5a7592f040141ccbdcc737386235bc8b0cf/include/binlog/Session.hpp#L193) — std::mutex _mutex; |
| [libuv/libuv](https://github.com/libuv/libuv) | `libuv` | [include/uv/unix.h:129](https://github.com/libuv/libuv/blob/338ac6ac0714e6d8043a2826c9b3bc78e85bb961/include/uv/unix.h#L129) — typedef pthread_once_t uv_once_t; |
| [stlab/libraries](https://github.com/stlab/libraries) | `stlab` | [include/stlab/concurrency/await.hpp:75](https://github.com/stlab/libraries/blob/ef9e4eb95654cbf1539c347cae67bf86c9cba2d4/include/stlab/concurrency/await.hpp#L75) — std::mutex m; |
| [abseil/abseil-cpp](https://github.com/abseil/abseil-cpp) | `abseil` | [absl/base/call_once.h:52](https://github.com/abseil/abseil-cpp/blob/76a21a99b8c4a316cb3dc80619df73d24994e76a/absl/base/call_once.h#L52) — std::atomic<uint32_t>* absl_nonnull ControlWord( |
| [google/highway](https://github.com/google/highway) | `highway` | [hwy/abort.cc:25](https://github.com/google/highway/blob/72cc1c9075f9467e53b488e464ae204116ee432c/hwy/abort.cc#L25) — std::atomic<WarnFunc>& AtomicWarnFunc() { |
| [KjellKod/g3log](https://github.com/KjellKod/g3log) | `g3log` | [src/crashhandler_unix.cpp:40](https://github.com/KjellKod/g3log/blob/f7014e42e48d52db0c4c973658a8027dbf7a576e/src/crashhandler_unix.cpp#L40) — std::atomic<bool> gBlockForFatal{true}; |
| [simdjson/simdjson](https://github.com/simdjson/simdjson) | `simdjson` | [include/simdjson/dom/document_stream-inl.h:21](https://github.com/simdjson/simdjson/blob/9846497219e5acf4dccaa20bb99b027a477340a3/include/simdjson/dom/document_stream-inl.h#L21) — std::unique_lock<std::mutex> lock(locking_mutex); |
| [microsoft/mimalloc](https://github.com/microsoft/mimalloc) | `mimalloc` | [include/mimalloc/atomic.h:35](https://github.com/microsoft/mimalloc/blob/8b08dbb8f9c8db7f01e9abe5b1a981d985e1fa46/include/mimalloc/atomic.h#L35) — #define  _Atomic(tp)              std::atomic<tp> |
| [nlohmann/json](https://github.com/nlohmann/json) | `nlohmann_json` | [include/nlohmann/detail/input/simd_scan.hpp:160](https://github.com/nlohmann/json/blob/a47170346a791bfac8dbf53be3984853b953e62e/include/nlohmann/detail/input/simd_scan.hpp#L160) — Atomic shared CPU-feature detection cache |
| [hudson-trading/corral](https://github.com/hudson-trading/corral) | `corral` | [corral/ThreadPool.h:88](https://github.com/hudson-trading/corral/blob/e9ece78359266efa79fb83a4947cf648f4779fb8/corral/ThreadPool.h#L88) — explicit CancelToken(std::atomic<CancelState>& state) noexcept |
| [dkormalev/asynqro](https://github.com/dkormalev/asynqro) | `asynqro` | [include/asynqro/future.h:182](https://github.com/dkormalev/asynqro/blob/4260820ffd790d27bdf5ed336c63ac49c742d770/include/asynqro/future.h#L182) — std::mutex mutex; |
| [palacaze/sigslot](https://github.com/palacaze/sigslot) | `sigslot` | [include/sigslot/signal.hpp:399](https://github.com/palacaze/sigslot/blob/b588b791b9cf7eb17ff0a74d8aebd4a61166c2e1/include/sigslot/signal.hpp#L399) — std::atomic<bool> state {true}; |
| [boostorg/leaf](https://github.com/boostorg/leaf) | `boost_leaf` | [include/boost/leaf/config/tls_array.hpp:57](https://github.com/boostorg/leaf/blob/f502e1a9f5378f24fd0a3c38a1bb2df84251906f/include/boost/leaf/config/tls_array.hpp#L57) — using atomic_unsigned_int = std::atomic<unsigned int>; |
| [boostorg/uuid](https://github.com/boostorg/uuid) | `boost_uuid` | [include/boost/uuid/time_generator_v1.hpp:50](https://github.com/boostorg/uuid/blob/1133e97289eb522c6053f1ef18626d2749947faf/include/boost/uuid/time_generator_v1.hpp#L50) — std::atomic<state_type>* ps_ = nullptr; |
| [boostorg/container](https://github.com/boostorg/container) | `boost_container` | [include/boost/container/detail/atomic_ptr.hpp:149](https://github.com/boostorg/container/blob/e6e9b064b8e183c74b8fabcf1380e0b61e6c6312/include/boost/container/detail/atomic_ptr.hpp#L149) — return __atomic_load_n(const_cast<T *const *>(pp), __ATOMIC_ACQUIRE); |
| [boostorg/unordered](https://github.com/boostorg/unordered) | `boost_unordered` | [include/boost/unordered/detail/foa/concurrent_table.hpp:213](https://github.com/boostorg/unordered/blob/636164f1357cf217374313820a457c31b50fcfc7/include/boost/unordered/detail/foa/concurrent_table.hpp#L213) — std::atomic<Integral> n; |
| [yhirose/cpp-peglib](https://github.com/yhirose/cpp-peglib) | `cpp_peglib` | [peglib.h:884](https://github.com/yhirose/cpp-peglib/blob/a496af527e9fdb4ec5768145aa6b67e094ed4540/peglib.h#L884) — inline std::atomic<uint64_t> &rule_changes() { |
| [greg7mdp/gtl](https://github.com/greg7mdp/gtl) | `gtl` | [include/gtl/intrusive.hpp:330](https://github.com/greg7mdp/gtl/blob/086db6687a8d5bfe40219a54343f35316d4f588b/include/gtl/intrusive.hpp#L330) — using type = std::atomic<unsigned int>; |
| [libcpr/cpr](https://github.com/libcpr/cpr) | `cpr` | [cpr/async.cpp:15](https://github.com/libcpr/cpr/blob/cdbbd90fb01c29dd52ed3e19f606bb4980e71541/cpr/async.cpp#L15) — std::call_once(s_getFlag, [&context] { s_pInstance = new GlobalThreadPool(context); }); |
| [an-tao/trantor](https://github.com/an-tao/trantor) | `trantor` | [trantor/net/EventLoop.cc:66](https://github.com/an-tao/trantor/blob/920a1378f1e1b89b9985268fe8841e97e14c170c/trantor/net/EventLoop.cc#L66) — thread_local EventLoop *t_loopInThisThread = nullptr; |
| [Tencent/rapidjson](https://github.com/Tencent/rapidjson) | `rapidjson` | [include/rapidjson/document.h:1237](https://github.com/Tencent/rapidjson/blob/24b5e7a8b27f42fa16b96fc70aade9106cf7102f/include/rapidjson/document.h#L1237) — Thread-local null-value scratch storage |
| [SergiusTheBest/plog](https://github.com/SergiusTheBest/plog) | `plog` | [include/plog/Util.h:552](https://github.com/SergiusTheBest/plog/blob/ba0ae3d218c8297181266136b35a92833a605682/include/plog/Util.h#L552) — Portable mutex wrapper for shared logging state |
| [boostorg/flyweight](https://github.com/boostorg/flyweight) | `boost_flyweight` | [include/boost/flyweight/concurrent_factory.hpp:125](https://github.com/boostorg/flyweight/blob/fcd6671d978652a7debe9e2530021b047d50ae41/include/boost/flyweight/concurrent_factory.hpp#L125) — std::unique_lock<std::mutex> lk{m}; |
| [boostorg/interprocess](https://github.com/boostorg/interprocess) | `boost_interprocess` | [include/boost/interprocess/detail/atomic.hpp:165](https://github.com/boostorg/interprocess/blob/06f5e168367408731ea2ba5b1d9428eccdd4a809/include/boost/interprocess/detail/atomic.hpp#L165) — #define BOOST_INTERPROCESS_ATOMIC_LOAD32(mem)           __atomic_load_n((mem), __ATOMIC_SEQ_CST) |
| [preshing/turf](https://github.com/preshing/turf) | `turf` | [turf/impl/Mutex_CPP11.h:30](https://github.com/preshing/turf/blob/29ba08510207cb1ecf4c533a4ca60a60712600ce/turf/impl/Mutex_CPP11.h#L30) — Mutex wrapper acquires a standard mutex |
| [abumq/easyloggingpp](https://github.com/abumq/easyloggingpp) | `easyloggingpp` | [src/easylogging++.cc:2304](https://github.com/abumq/easyloggingpp/blob/1272515122ce559e77144a8404f419fee0423b81/src/easylogging++.cc#L2304) — std::mutex m; |
| [facebook/folly](https://github.com/facebook/folly) | `folly` | [folly/AtomicHashArray.h:363](https://github.com/facebook/folly/blob/5ca504b26626e25fc502ff69fdf4e8de20921103/folly/AtomicHashArray.h#L363) — static std::atomic<KeyT>* cellKeyPtr(const value_type& r) { |
| [ericniebler/range-v3](https://github.com/ericniebler/range-v3) | `range_v3` | [include/range/v3/utility/random.hpp:449](https://github.com/ericniebler/range-v3/blob/5ba39112d2eafbb3c851a16a537f29b445022998/include/range/v3/utility/random.hpp#L449) — Lock-protected RNG seeding and per-thread engines |
| [vpetrigo/caches](https://github.com/vpetrigo/caches) | `caches` | [include/caches/cache.hpp:254](https://github.com/vpetrigo/caches/blob/394c2740ebe7f9b67464766478855d0988c2f32e/include/caches/cache.hpp#L254) — Cache operations protect shared state with a mutex |
| [boostorg/asio](https://github.com/boostorg/asio) | `boost_asio` | [include/boost/asio/detail/atomic_count.hpp:39](https://github.com/boostorg/asio/blob/7bd62d54858be8f5f9631933e99a36d888624acd/include/boost/asio/detail/atomic_count.hpp#L39) — typedef std::atomic<long> atomic_count; |
| [boostorg/beast](https://github.com/boostorg/beast) | `boost_beast` | [include/boost/beast/websocket/detail/service.ipp:25](https://github.com/boostorg/beast/blob/5e55b558e0f2f0ddc0be00fa37012b204a2bb6ff/include/boost/beast/websocket/detail/service.ipp#L25) — WebSocket service locks its shared implementation list |
| [jbeder/yaml-cpp](https://github.com/jbeder/yaml-cpp) | `yaml_cpp` | [include/yaml-cpp/node/detail/node.h:181](https://github.com/jbeder/yaml-cpp/blob/c5e65360373d1d99d6b6848c991cd4fcee435009/include/yaml-cpp/node/detail/node.h#L181) — static YAML_CPP_API std::atomic<size_t> m_amount; |
| [skypjack/entt](https://github.com/skypjack/entt) | `entt` | [src/entt/core/type_info.hpp:19](https://github.com/skypjack/entt/blob/1dcd7aab6548786f7672ff578639188bd2f0d837/src/entt/core/type_info.hpp#L19) — Optional atomic shared type-ID allocation |
| [boostorg/filesystem](https://github.com/boostorg/filesystem) | `boost_filesystem` | [src/path.cpp:1347](https://github.com/boostorg/filesystem/blob/141727b568fad2fecb77b2233a407cf4c00638b8/src/path.cpp#L1347) — Atomic publication of the shared path locale |
| [boostorg/regex](https://github.com/boostorg/regex) | `boost_regex` | [include/boost/regex/pending/static_mutex.hpp:67](https://github.com/boostorg/regex/blob/a851f2141f644eb7cd9cdbe086c36491e52cbfb2/include/boost/regex/pending/static_mutex.hpp#L67) — pthread_mutex_t m_mutex; |
| [boostorg/json](https://github.com/boostorg/json) | `boost_json` | [include/boost/json/detail/shared_resource.hpp:35](https://github.com/boostorg/json/blob/31b10c1b70556dfee414ef12f83d85e7d6443508/include/boost/json/detail/shared_resource.hpp#L35) — std::atomic<std::size_t> refs{ 1 }; |
| [boostorg/url](https://github.com/boostorg/url) | `boost_url` | [include/boost/url/grammar/detail/impl/recycled.ipp:30](https://github.com/boostorg/url/blob/19b208d53d67e01c5fe44ad85851c239bcd66b7c/include/boost/url/grammar/detail/impl/recycled.ipp#L30) — std::mutex m; |
| [boostorg/serialization](https://github.com/boostorg/serialization) | `boost_serialization` | [include/boost/serialization/detail/shared_count_132.hpp:114](https://github.com/boostorg/serialization/blob/0ca603daf99888bf059c01ae1bab1b27dbc35ebe/include/boost/serialization/detail/shared_count_132.hpp#L114) — Mutex-protected legacy shared ownership counts |
| [foonathan/memory](https://github.com/foonathan/memory) | `foonathan_memory` | [include/foonathan/memory/allocator_storage.hpp:178](https://github.com/foonathan/memory/blob/92a5bfc53b97955b3d685af679636e87d0f5d15a/include/foonathan/memory/allocator_storage.hpp#L178) — std::lock_guard<actual_mutex> lock(*this); |
| [rpclib/rpclib](https://github.com/rpclib/rpclib) | `rpclib` | [include/rpc/client.h:80](https://github.com/rpclib/rpclib/blob/463887f16ffcc4cf9ee0421bf25d49165b5e36f9/include/rpc/client.h#L80) — std::future<RPCLIB_MSGPACK::object_handle> async_call(std::string const &func_name, |
| [dmlc/dmlc-core](https://github.com/dmlc/dmlc-core) | `dmlc_core` | [include/dmlc/blockingconcurrentqueue.h:240](https://github.com/dmlc/dmlc-core/blob/905766e83063ceb47a8854347ed1477a22994551/include/dmlc/blockingconcurrentqueue.h#L240) — std::atomic<ssize_t> m_count; |
| [andrewrk/libsoundio](https://github.com/andrewrk/libsoundio) | `soundio` | [src/atomics.h:19](https://github.com/andrewrk/libsoundio/blob/49a1f78b50eb0f5a49d096786a95a93874a2592a/src/atomics.h#L19) — std::atomic<long> x; |
| [madler/zlib](https://github.com/madler/zlib) | `zlib` | [zutil.h:283](https://github.com/madler/zlib/blob/71747d1d39168833e0cae8ed84b8ce77cb049699/zutil.h#L283) — if (!atomic_load(&state->done)) { |
| [lz4/lz4](https://github.com/lz4/lz4) | `lz4` | [lib/lz4frame.c:1473](https://github.com/lz4/lz4/blob/4109aa3409caa11583d8538125c4c4fca695238e/lib/lz4frame.c#L1473) — typedef CRITICAL_SECTION   LZ4F_mutex_t; |
| [nothings/stb](https://github.com/nothings/stb) | `stb` | [deprecated/stb.h:11686](https://github.com/nothings/stb/blob/003501f6d7a8668ce8b6d875e34dd97ad0d5d5b5/deprecated/stb.h#L11686) — CRITICAL_SECTION *p = (CRITICAL_SECTION *) malloc(sizeof(*p)); |
| [tidwall/btree.c](https://github.com/tidwall/btree.c) | `tidwall_btree` | [btree.c:59](https://github.com/tidwall/btree.c/blob/48634e841e32c7c1e91d5319002bab4f5f8842f0/btree.c#L59) — return atomic_load(ptr); |
| [boostorg/math](https://github.com/boostorg/math) | `boost_math` | [include/boost/math/constants/constants.hpp:99](https://github.com/boostorg/math/blob/f395de082eca6ee993a15f2bdb90277eda518295/include/boost/math/constants/constants.hpp#L99) — boost::once_flag f = BOOST_ONCE_INIT;\ |
| [boostorg/multiprecision](https://github.com/boostorg/multiprecision) | `boost_multiprecision` | [include/boost/multiprecision/detail/atomic.hpp:20](https://github.com/boostorg/multiprecision/blob/f63a4e5d41cf8ef776b537001407f8fff88ae77f/include/boost/multiprecision/detail/atomic.hpp#L20) — using atomic_counter_type = std::atomic<int>; |
| [boost-ext/sml](https://github.com/boost-ext/sml) | `boost_sml` | [include/boost/sml.hpp:1984](https://github.com/boost-ext/sml/blob/498d7b6332e3d4e714f5bd16986b4e8add9fe1ec/include/boost/sml.hpp#L1984) — thread_safe policy acquires/releases the supplied lock |
| [boostorg/stacktrace](https://github.com/boostorg/stacktrace) | `boost_stacktrace` | [include/boost/stacktrace/detail/libbacktrace_impls.hpp:97](https://github.com/boostorg/stacktrace/blob/12e3743e58a7f9235610624f37bbeae83994453a/include/boost/stacktrace/detail/libbacktrace_impls.hpp#L97) — Per-thread backend state to avoid concurrent shared-state crashes |
| [boostorg/spirit](https://github.com/boostorg/spirit) | `boost_spirit` | [include/boost/spirit/home/classic/core/non_terminal/impl/grammar.ipp:163](https://github.com/boostorg/spirit/blob/859fd9cf85e2be2ea284690ce914cb5af47159b3/include/boost/spirit/home/classic/core/non_terminal/impl/grammar.ipp#L163) — Mutex-protected grammar helper state |
| [boostorg/geometry](https://github.com/boostorg/geometry) | `boost_geometry` | [include/boost/geometry/srs/shared_grids_std.hpp:48](https://github.com/boostorg/geometry/blob/13fdbb4a7de0e945f54c20988a8441aa2749f26b/include/boost/geometry/srs/shared_grids_std.hpp#L48) — Shared/exclusive locking of cached coordinate grids |
| [vincentlaucsb/csv-parser](https://github.com/vincentlaucsb/csv-parser) | `csv_parser` | [include/internal/common.hpp:324](https://github.com/vincentlaucsb/csv-parser/blob/705ea5cf5c38b51cf03a3e4425c3f820b9b532da/include/internal/common.hpp#L324) — std::call_once(init_once_, [this, &factory]() { |
| [emil-e/rapidcheck](https://github.com/emil-e/rapidcheck) | `rapidcheck` | [include/rapidcheck/Gen.hpp:54](https://github.com/emil-e/rapidcheck/blob/2c3c4365aca21ef4e612768fdc95b1ce8b39a651/include/rapidcheck/Gen.hpp#L54) — Atomic reference counts for shared generators |
| [jeremy-rifkin/cpptrace](https://github.com/jeremy-rifkin/cpptrace) | `cpptrace` | [src/binary/elf.cpp:472](https://github.com/jeremy-rifkin/cpptrace/blob/91b6b78e408a8b1c0b7146c9034a03156c082da2/src/binary/elf.cpp#L472) — Mutex-protected binary metadata/cache operations |

| [facebook/zstd](https://github.com/facebook/zstd) | `zstd` | [contrib/pzstd/utils/WorkQueue.h:65](https://github.com/facebook/zstd/blob/49cf51799ea051457f57243527aa2058f999f005/contrib/pzstd/utils/WorkQueue.h#L65) — Mutex-protected producer and consumer queue operations |
| [google/leveldb](https://github.com/google/leveldb) | `leveldb` | [db/skiplist.h:155](https://github.com/google/leveldb/blob/bb74ef739973a70ca9f0d90788a1da89b788c0ad/db/skiplist.h#L155) — Acquire/release publication and traversal of skiplist nodes |
| [uNetworking/uWebSockets](https://github.com/uNetworking/uWebSockets) | `uwebsockets` | [src/Loop.h:207](https://github.com/uNetworking/uWebSockets/blob/838754e2b2e1cc5b580d737843c15e8eeae426a4/src/Loop.h#L207) — Locked cross-thread callback enqueueing in event loop |
| [eidheim/Simple-Web-Server](https://github.com/eidheim/Simple-Web-Server) | `simple_web_server` | [server_http.hpp:405](https://github.com/eidheim/Simple-Web-Server/blob/35ebb10782507f887802df64a2b6bfc8b427d81f/server_http.hpp#L405) — Connection set protected during asynchronous server lifetime |
| [eidheim/Simple-WebSocket-Server](https://github.com/eidheim/Simple-WebSocket-Server) | `simple_websocket_server` | [server_ws.hpp:341](https://github.com/eidheim/Simple-WebSocket-Server/blob/1c4b98e7f22875c7e0280bc8c852c1a1be250a14/server_ws.hpp#L341) — Connection set protected by mutex |
| [boostorg/context](https://github.com/boostorg/context) | `boost_context_upstream` | [src/continuation.cpp:24](https://github.com/boostorg/context/blob/dbe0b27303c2a834b87ef67ac07e6a8e22f7ad8e/src/continuation.cpp#L24) — Thread-local active execution contexts and lifecycle |
| [chronoxor/CppCommon](https://github.com/chronoxor/CppCommon) | `cppcommon` | [include/threads/mpmc_ring_queue.inl:61](https://github.com/chronoxor/CppCommon/blob/9eba9ba6034a2b408a50fb84593adb8730e5e954/include/threads/mpmc_ring_queue.inl#L61) — CAS-based concurrent queue producer reservation |
| [ReactiveX/RxCpp](https://github.com/ReactiveX/RxCpp) | `rxcpp` | [Rx/v2/src/rxcpp/schedulers/rx-newthread.hpp:149](https://github.com/ReactiveX/RxCpp/blob/90758767f7299ff94ba7f359944fde479a7aeb92/Rx/v2/src/rxcpp/schedulers/rx-newthread.hpp#L149) — Scheduler owns and starts worker threads |
| [zaphoyd/websocketpp](https://github.com/zaphoyd/websocketpp) | `websocketpp` | [websocketpp/impl/connection_impl.hpp:123](https://github.com/zaphoyd/websocketpp/blob/4dfe1be74e684acca19ac1cf96cce0df9eac2a2d/websocketpp/impl/connection_impl.hpp#L123) — Mutex-protected outgoing message queue |
| [boostorg/coroutine2](https://github.com/boostorg/coroutine2) | `boost_coroutine2` | [include/boost/coroutine2/detail/pull_control_block_cc.ipp:146](https://github.com/boostorg/coroutine2/blob/d7e1c1c4abcf8c1e90097279e485edea0b253a80/include/boost/coroutine2/detail/pull_control_block_cc.ipp#L146) — Cooperative coroutine context resumption |
| [boostorg/log](https://github.com/boostorg/log) | `boost_log` | [src/once_block.cpp:410](https://github.com/boostorg/log/blob/3f22dbe131908e6d72c47c9d17b221ddae873bfc/src/once_block.cpp#L410) — Mutex/condition protocol coordinates once-only execution and retry |
| [DiligentGraphics/DiligentCore](https://github.com/DiligentGraphics/DiligentCore) | `diligent_core` | [Common/interface/ThreadSignal.hpp:131](https://github.com/DiligentGraphics/DiligentCore/blob/c555e4d26de3f414eaf792fa16c0c24827619b17/Common/interface/ThreadSignal.hpp#L131) — Atomic signal state and wait/notify synchronization |
| [nemequ/portable-snippets](https://github.com/nemequ/portable-snippets) | `portable_snippets` | [once/once.h:105](https://github.com/nemequ/portable-snippets/blob/84abba93ff3d52c87e08ba81de1cc6615a42b72e/once/once.h#L105) — Atomic compare-and-exchange state machine for once initialization |
| [sustrik/libdill](https://github.com/sustrik/libdill) | `libdill` | [cr.c:155](https://github.com/sustrik/libdill/blob/32d0e8b733416208e0412a56490332772bc5c6e1/cr.c#L155) — Scheduler resumes blocked cooperative coroutines |
| [hnes/libaco](https://github.com/hnes/libaco) | `libaco` | [aco.c:364](https://github.com/hnes/libaco/blob/d00631a9e143a8711c0a6e7b603a72b1e379b661/aco.c#L364) — Coroutine scheduler restores and transfers execution stacks |
| [tidwall/neco](https://github.com/tidwall/neco) | `neco` | [neco.c:1924](https://github.com/tidwall/neco/blob/84ed4c4f8bc7d5ea471327e63a0e37272cc9b7cb/neco.c#L1924) — Atomic spin-lock protects scheduler shared state |
| [cginternals/cppfs](https://github.com/cginternals/cppfs) | `cppfs` | [source/cppfs/source/windows/LocalFileWatcher.cpp:100](https://github.com/cginternals/cppfs/blob/948774623fc39f9380d44728a7e0e92bf5e17863/source/cppfs/source/windows/LocalFileWatcher.cpp#L100) — Windows file watcher protects callback state with critical sections |
| [Naios/idle](https://github.com/Naios/idle) | `idle` | [lib/idle/interface/io_context.cpp:56](https://github.com/Naios/idle/blob/0948673577001ad729e3111fe476e038e4c342c8/lib/idle/interface/io_context.cpp#L56) — Runtime owns asynchronous I/O worker threads |
| [google/benchmark](https://github.com/google/benchmark) | `google_benchmark` | [src/benchmark_runner.cc:207](https://github.com/google/benchmark/blob/fbd453799701cdf0fcbdff56dbbb8ab7e6d78534/src/benchmark_runner.cc#L207) — Runner starts and joins product worker threads |
| [chaiscript/ChaiScript](https://github.com/chaiscript/ChaiScript) | `chaiscript` | [include/chaiscript/chaiscript_threading.hpp:83](https://github.com/chaiscript/ChaiScript/blob/f635b51e3f8e95868210edfc66fdbd8e475710f5/include/chaiscript/chaiscript_threading.hpp#L83) — Per-thread map isolates script dispatch state |
| [ninja-build/ninja](https://github.com/ninja-build/ninja) | `ninja_upstream` | [src/subprocess-posix.cc:323](https://github.com/ninja-build/ninja/blob/3ccb2270e8ef5a84bb31c4651c0df84440f30362/src/subprocess-posix.cc#L323) — Parallel subprocess manager owns and multiplexes concurrent build workers |
| [sogou/workflow](https://github.com/sogou/workflow) | `workflow` | [src/kernel/thrdpool.c:234](https://github.com/sogou/workflow/blob/0a19fb5a8905d02cf99b1d6c766c0bbf35fda373/src/kernel/thrdpool.c#L234) — Worker pool creates pthreads and coordinates task queue |
| [emilk/loguru](https://github.com/emilk/loguru) | `loguru` | [loguru.cpp:1489](https://github.com/emilk/loguru/blob/ba2240d19baedc5a6727383040ff309810f0f825/loguru.cpp#L1489) — Logger owns asynchronous flush worker; also protects callbacks with recursive mutex |
| [DNedic/lfbb](https://github.com/DNedic/lfbb) | `lfbb` | [lfbb/src/lfbb.c:135](https://github.com/DNedic/lfbb/blob/4a703deec55d40da026ce3517742fe69788537b5/lfbb/src/lfbb.c#L135) — Acquire/release atomic publication of SPSC read/write segments |
| [Tastyep/TaskManager](https://github.com/Tastyep/TaskManager) | `taskmanager` | [src/detail/Threadpool.cpp:40](https://github.com/Tastyep/TaskManager/blob/df7e9b089b87f102f19b7530d71f59b987c68431/src/detail/Threadpool.cpp#L40) — Worker task queue protected by mutex and condition variable |
| [ConorWilliams/ConcurrentDeque](https://github.com/ConorWilliams/ConcurrentDeque) | `riften_deque` | [include/riften/deque.hpp:207](https://github.com/ConorWilliams/ConcurrentDeque/blob/1552c895c60b2ca8986abd3f3e4fd38847687d25/include/riften/deque.hpp#L207) — CAS arbitration between owner and competing stealers |
| [hosseinmoein/Leopard](https://github.com/hosseinmoein/Leopard) | `leopard` | [include/Leopard/ThreadPool.tcc:440](https://github.com/hosseinmoein/Leopard/blob/c7b42a4431e9cae7314e0512b1f64cd537e338d0/include/Leopard/ThreadPool.tcc#L440) — Atomic shutdown arbitration and worker task execution |
| [attractivechaos/klib](https://github.com/attractivechaos/klib) | `klib` | [kthread.c:59](https://github.com/attractivechaos/klib/blob/97a0fcb790b43b9e5da8994f4671021fec036f19/kthread.c#L59) — Parallel-for worker creation and work stealing |
| [skypjack/uvw](https://github.com/skypjack/uvw) | `uvw` | [src/uvw/thread.ipp:53](https://github.com/skypjack/uvw/blob/bf9c298ea6598e78913c6cd186211412ddac04d6/src/uvw/thread.ipp#L53) — Owns thread callback, creation, joinable state and joining over libuv |
| [bloomberg/quantum](https://github.com/bloomberg/quantum) | `quantum` | [quantum/impl/quantum_condition_variable_impl.h:206](https://github.com/bloomberg/quantum/blob/378705317553aeeeb7839d48f81fc83e9c6f3bf4/quantum/impl/quantum_condition_variable_impl.h#L206) — Atomic wakeup handshake for coroutine/thread condition waits |
| [apache/brpc](https://github.com/apache/brpc) | `brpc` | [src/bthread/mutex.cpp:358](https://github.com/apache/brpc/blob/07bcdad23a358a1370d9e6d3b28033e110c30bbe/src/bthread/mutex.cpp#L358) — Synchronization and contention profiling in RPC worker runtime |
| [SFML/SFML](https://github.com/SFML/SFML) | `sfml` | [src/SFML/Window/GlContext.cpp:555](https://github.com/SFML/SFML/blob/20692a5c5de9a320ff12f81068ee35ee26af6e49/src/SFML/Window/GlContext.cpp#L555) — GL context ownership protected by shared-context mutex |
| [CrowCpp/Crow](https://github.com/CrowCpp/Crow) | `crow` | [include/crow/http_server.h:158](https://github.com/CrowCpp/Crow/blob/618a37246de8348d6a27c9645d13ae416f5cef2a/include/crow/http_server.h#L158) — HTTP server dispatches asynchronous worker tasks |
| [jlblancoc/nanoflann](https://github.com/jlblancoc/nanoflann) | `nanoflann` | [include/nanoflann.hpp:2277](https://github.com/jlblancoc/nanoflann/blob/745848938673254ac6494582c63ee43de4d1d22b/include/nanoflann.hpp#L2277) — Parallel tree builder spawns async tasks with atomic task accounting |
| [agency-library/agency](https://github.com/agency-library/agency) | `agency` | [agency/detail/concurrency/thread_pool.hpp:48](https://github.com/agency-library/agency/blob/d4814704501f377d0cda2f4cf92982c85311d461/agency/detail/concurrency/thread_pool.hpp#L48) — Thread pool owns workers and a concurrent task queue |
| [sustrik/libmill](https://github.com/sustrik/libmill) | `libmill` | [cr.c:137](https://github.com/sustrik/libmill/blob/e8937e624757663f5379018cae3f2b3e916afb6c/cr.c#L137) — Ready-queue scheduling and cooperative coroutine resumption |
| [apache/thrift](https://github.com/apache/thrift) | `apache_thrift` | [lib/cpp/src/thrift/concurrency/ThreadManager.cpp:233](https://github.com/apache/thrift/blob/e69f8c08fa1581c41f7543a87938a98c2aca2206/lib/cpp/src/thrift/concurrency/ThreadManager.cpp#L233) — Mutex-protected thread-pool worker queue management |
| [bdwgc/libatomic_ops](https://github.com/bdwgc/libatomic_ops) | `libatomic_ops` | [src/atomic_ops/sysdeps/gcc/x86.h:292](https://github.com/bdwgc/libatomic_ops/blob/c7901207f871e80c973bfeae71f04f7b59c69636/src/atomic_ops/sysdeps/gcc/x86.h#L292) — Native compare-and-swap synchronization primitive |
| [greensky00/skiplist](https://github.com/greensky00/skiplist) | `greensky_skiplist` | [include/sl_map.h:349](https://github.com/greensky00/skiplist/blob/7f44208038857002b83223aeda0321f0f464da6e/include/sl_map.h#L349) — Atomic node reclamation protocol in concurrent map |

## Retained framework and helper dependencies

These retained declarations/overlays resolve the dependency roles. Bazel's full
analysis checks the transitive graph, and representative runs exercise FXdiv,
function2, Boost helpers and the shared native engines.

| Archive | Repository | Retained consumer examples |
| --- | --- | --- |
| `fxdiv` | [Maratyszcza/FXdiv](https://github.com/Maratyszcza/FXdiv) | `pthreadpool overlay` |
| `doctest` | [doctest/doctest](https://github.com/doctest/doctest) | `dp_thread_safe_queue`, `dp_thread_pool`, `stlab_doctest_runtime`, `stlab_serial_queue` |
| `catch2` | [catchorg/Catch2](https://github.com/catchorg/Catch2) | `dnedic_lockfree`, `spdlog_async`, `spdlog_mpmc_queue`, `spdlog_mpmc_queue_native` |
| `googletest` | [google/googletest](https://github.com/google/googletest) | `xenium_vyukov_queue`, `es_mpmc_queue`, `pthreadpool_c`, `yamc_latch_barrier` |
| `stdexec_catch2` | [catchorg/Catch2](https://github.com/catchorg/Catch2) | `stdexec_stop_and_queue`, `libfork_deque_native_objects`, `libfork_deque_objects`, `libfork_deque` |
| `function2` | [Naios/function2](https://github.com/Naios/function2) | `continuable overlay` |
| `stlab_execution` | [stlab/stlab-execution](https://github.com/stlab/stlab-execution) | `stlab_native_library`, `stlab_library`, `stlab overlay` |
| `trompeloeil` | [rollbear/trompeloeil](https://github.com/rollbear/trompeloeil) | `trompeloeil_coroutines` |
| `catch2_v2` | [catchorg/Catch2](https://github.com/catchorg/Catch2) | `corral_catch2_runtime`, `rapidcheck_apply_tuple`, `rapidcheck_apply_tuple_native` |
| `boost_core` | [boostorg/core](https://github.com/boostorg/core) | `boost_leaf overlay`, `boost_uuid overlay`, `boost_container overlay`, `boost_unordered overlay` |
| `boost_compat` | [boostorg/compat](https://github.com/boostorg/compat) | `boost_leaf overlay`, `boost_uuid overlay`, `boost_container overlay`, `boost_unordered overlay` |
| `boost_move` | [boostorg/move](https://github.com/boostorg/move) | `boost_container overlay`, `boost_interprocess overlay` |

| `munit` | [nemequ/munit](https://github.com/nemequ/munit) | `portable_atomic_api` -> `@portable_snippets//tests/atomic.c` -> native `@munit//:munit`; engine excluded from tested-project total |

## Removed repositories

The pinned product sources were checked using focused and broader searches,
including platform locks, atomic aliases, extensionless headers, and supported
configurations. No retained build declaration needs these archives. Metadata
and source scan evidence remain under the ignored result directory. Historical
campaigns are kept as historical records and do not re-enable these integrations.

| Repository | Removed archive | Decision |
| --- | --- | --- |
| [microsoft/GSL](https://github.com/microsoft/GSL) | `gsl` | No qualifying concurrency implementation in reviewed product sources; not required by retained targets |
| [martinus/unordered_dense](https://github.com/martinus/unordered_dense) | `unordered_dense` | No qualifying concurrency implementation in reviewed product sources; not required by retained targets |
| [TartanLlama/expected](https://github.com/TartanLlama/expected) | `tl_expected` | No qualifying concurrency implementation in reviewed product sources; not required by retained targets |
| [TartanLlama/optional](https://github.com/TartanLlama/optional) | `tl_optional` | No qualifying concurrency implementation in reviewed product sources; not required by retained targets |
| [danielaparker/jsoncons](https://github.com/danielaparker/jsoncons) | `jsoncons` | No qualifying concurrency implementation in reviewed product sources; not required by retained targets |
| [boostorg/optional](https://github.com/boostorg/optional) | `boost_optional` | No qualifying concurrency implementation in reviewed product sources; not required by retained targets |
| [google/crc32c](https://github.com/google/crc32c) | `crc32c` | No qualifying concurrency implementation in reviewed product sources; not required by retained targets |
| [mpark/variant](https://github.com/mpark/variant) | `mpark_variant` | No qualifying concurrency implementation in reviewed product sources; not required by retained targets |
| [CLIUtils/CLI11](https://github.com/CLIUtils/CLI11) | `cli11` | Threading matches are in fuzz drivers; parser implementation has no qualifying concurrency code |
| [google/snappy](https://github.com/google/snappy) | `snappy` | No qualifying concurrency implementation in reviewed product sources; not required by retained targets |
| [marzer/tomlplusplus](https://github.com/marzer/tomlplusplus) | `tomlplusplus` | No qualifying concurrency implementation in reviewed product sources; not required by retained targets |
| [jarro2783/cxxopts](https://github.com/jarro2783/cxxopts) | `cxxopts` | No qualifying concurrency implementation in reviewed product sources; not required by retained targets |
| [taocpp/PEGTL](https://github.com/taocpp/PEGTL) | `pegtl` | No qualifying concurrency implementation in reviewed product sources; not required by retained targets |
| [serge-sans-paille/frozen](https://github.com/serge-sans-paille/frozen) | `frozen` | No qualifying concurrency implementation in reviewed product sources; not required by retained targets |
| [Tessil/robin-map](https://github.com/Tessil/robin-map) | `robin_map` | No qualifying concurrency implementation in reviewed product sources; not required by retained targets |
| [nemtrif/utfcpp](https://github.com/nemtrif/utfcpp) | `utfcpp` | No qualifying concurrency implementation in reviewed product sources; not required by retained targets |
| [Tessil/hopscotch-map](https://github.com/Tessil/hopscotch-map) | `hopscotch_map` | No qualifying concurrency implementation in reviewed product sources; not required by retained targets |
| [Tessil/ordered-map](https://github.com/Tessil/ordered-map) | `ordered_map` | No qualifying concurrency implementation in reviewed product sources; not required by retained targets |
| [zeux/pugixml](https://github.com/zeux/pugixml) | `pugixml` | No qualifying concurrency implementation in reviewed product sources; not required by retained targets |
| [Neargye/magic_enum](https://github.com/Neargye/magic_enum) | `magic_enum` | No qualifying concurrency implementation in reviewed product sources; not required by retained targets |
| [boostorg/hana](https://github.com/boostorg/hana) | `boost_hana` | No qualifying concurrency implementation in reviewed product sources; not required by retained targets |
| [boostorg/pfr](https://github.com/boostorg/pfr) | `boost_pfr` | No qualifying concurrency implementation in reviewed product sources; not required by retained targets |
| [boostorg/nowide](https://github.com/boostorg/nowide) | `boost_nowide` | No qualifying concurrency implementation in reviewed product sources; not required by retained targets |
| [p-ranav/argparse](https://github.com/p-ranav/argparse) | `argparse` | No qualifying concurrency implementation in reviewed product sources; not required by retained targets |
| [Neargye/nameof](https://github.com/Neargye/nameof) | `nameof` | No qualifying concurrency implementation in reviewed product sources; not required by retained targets |
| [martinus/robin-hood-hashing](https://github.com/martinus/robin-hood-hashing) | `robin_hood` | No qualifying concurrency implementation in reviewed product sources; not required by retained targets |
| [martinus/nanobench](https://github.com/martinus/nanobench) | `nanobench` | Benchmark barriers/atomic includes and bundled comparison binaries do not implement concurrency |
| [Tessil/sparse-map](https://github.com/Tessil/sparse-map) | `sparse_map` | No qualifying concurrency implementation in reviewed product sources; not required by retained targets |
| [Tessil/array-hash](https://github.com/Tessil/array-hash) | `array_hash` | No qualifying concurrency implementation in reviewed product sources; not required by retained targets |
| [Tessil/hat-trie](https://github.com/Tessil/hat-trie) | `hat_trie` | No qualifying concurrency implementation in reviewed product sources; not required by retained targets |
| [dropbox/json11](https://github.com/dropbox/json11) | `json11` | No qualifying concurrency implementation in reviewed product sources; not required by retained targets |
| [sheredom/hashmap.h](https://github.com/sheredom/hashmap.h) | `sheredom_hashmap` | No qualifying concurrency implementation in reviewed product sources; not required by retained targets |
| [sheredom/utf8.h](https://github.com/sheredom/utf8.h) | `sheredom_utf8` | No qualifying concurrency implementation in reviewed product sources; not required by retained targets |
| [sheredom/json.h](https://github.com/sheredom/json.h) | `sheredom_json` | No qualifying concurrency implementation in reviewed product sources; not required by retained targets |
| [brofield/simpleini](https://github.com/brofield/simpleini) | `simpleini` | No qualifying concurrency implementation in reviewed product sources; not required by retained targets |
| [gulrak/filesystem](https://github.com/gulrak/filesystem) | `ghc_filesystem` | No qualifying concurrency implementation in reviewed product sources; not required by retained targets |
| [rollbear/strong_type](https://github.com/rollbear/strong_type) | `strong_type` | No qualifying concurrency implementation in reviewed product sources; not required by retained targets |
| [foonathan/type_safe](https://github.com/foonathan/type_safe) | `type_safe` | No qualifying concurrency implementation in reviewed product sources; not required by retained targets |
| [TartanLlama/function_ref](https://github.com/TartanLlama/function_ref) | `tl_function_ref` | No qualifying concurrency implementation in reviewed product sources; not required by retained targets |
| [mpark/patterns](https://github.com/mpark/patterns) | `mpark_patterns` | No qualifying concurrency implementation in reviewed product sources; not required by retained targets |
| [eyalz800/zpp_bits](https://github.com/eyalz800/zpp_bits) | `zpp_bits` | No qualifying concurrency implementation in reviewed product sources; not required by retained targets |
| [c42f/tinyformat](https://github.com/c42f/tinyformat) | `tinyformat` | No qualifying concurrency implementation in reviewed product sources; not required by retained targets |
| [cbeck88/visit_struct](https://github.com/cbeck88/visit_struct) | `visit_struct` | No qualifying concurrency implementation in reviewed product sources; not required by retained targets |
| [nonstd-lite/string-view-lite](https://github.com/nonstd-lite/string-view-lite) | `string_view_lite` | No qualifying concurrency implementation in reviewed product sources; not required by retained targets |
| [nonstd-lite/span-lite](https://github.com/nonstd-lite/span-lite) | `span_lite` | No qualifying concurrency implementation in reviewed product sources; not required by retained targets |
| [nonstd-lite/optional-lite](https://github.com/nonstd-lite/optional-lite) | `optional_lite` | No qualifying concurrency implementation in reviewed product sources; not required by retained targets |
| [nonstd-lite/expected-lite](https://github.com/nonstd-lite/expected-lite) | `expected_lite` | No qualifying concurrency implementation in reviewed product sources; not required by retained targets |
| [nonstd-lite/any-lite](https://github.com/nonstd-lite/any-lite) | `any_lite` | No qualifying concurrency implementation in reviewed product sources; not required by retained targets |
| [nonstd-lite/variant-lite](https://github.com/nonstd-lite/variant-lite) | `variant_lite` | No qualifying concurrency implementation in reviewed product sources; not required by retained targets |
| [gsl-lite/gsl-lite](https://github.com/gsl-lite/gsl-lite) | `gsl_lite` | No qualifying concurrency implementation in reviewed product sources; not required by retained targets |
| [mapbox/variant](https://github.com/mapbox/variant) | `mapbox_variant` | No qualifying concurrency implementation in reviewed product sources; not required by retained targets |
| [fraillt/bitsery](https://github.com/fraillt/bitsery) | `bitsery` | Atomic serialization adapter only; no worker or shared-state synchronization implementation |
| [kokke/tiny-AES-c](https://github.com/kokke/tiny-AES-c) | `tiny_aes` | No qualifying concurrency implementation in reviewed product sources; not required by retained targets |
| [taocpp/json](https://github.com/taocpp/json) | `tao_json` | No qualifying concurrency implementation in reviewed product sources; not required by retained targets |
| [sgorsten/linalg](https://github.com/sgorsten/linalg) | `linalg` | No qualifying concurrency implementation in reviewed product sources; not required by retained targets |
| [skeeto/optparse](https://github.com/skeeto/optparse) | `optparse` | No qualifying concurrency implementation in reviewed product sources; not required by retained targets |
| [zserge/jsmn](https://github.com/zserge/jsmn) | `jsmn` | No qualifying concurrency implementation in reviewed product sources; not required by retained targets |
| [bitwizeshift/result](https://github.com/bitwizeshift/result) | `bit_result` | No qualifying concurrency implementation in reviewed product sources; not required by retained targets |
| [fastfloat/fast_float](https://github.com/fastfloat/fast_float) | `fast_float` | No qualifying concurrency implementation in reviewed product sources; not required by retained targets |
| [ebiggers/libdeflate](https://github.com/ebiggers/libdeflate) | `libdeflate` | Codec/dispatch code; no qualifying worker or synchronization implementation or retained dependency |
| [boostorg/algorithm](https://github.com/boostorg/algorithm) | `boost_algorithm` | No qualifying concurrency implementation in reviewed product sources; not required by retained targets |
| [ReneNyffenegger/cpp-base64](https://github.com/ReneNyffenegger/cpp-base64) | `cpp_base64` | No qualifying concurrency implementation in reviewed product sources; not required by retained targets |
| [Thalhammer/jwt-cpp](https://github.com/Thalhammer/jwt-cpp) | `jwt_cpp` | No qualifying concurrency implementation in reviewed product sources; not required by retained targets |
| [p-ranav/tabulate](https://github.com/p-ranav/tabulate) | `tabulate` | Threading match is in an example; table implementation has no qualifying concurrency code |
| [troydhanson/uthash](https://github.com/troydhanson/uthash) | `uthash` | No qualifying concurrency implementation in reviewed product sources; not required by retained targets |
| [d99kris/rapidcsv](https://github.com/d99kris/rapidcsv) | `rapidcsv` | No qualifying concurrency implementation in reviewed product sources; not required by retained targets |
| [rollbear/lift](https://github.com/rollbear/lift) | `lift` | No qualifying concurrency implementation in reviewed product sources; not required by retained targets |
| [kainjow/Mustache](https://github.com/kainjow/Mustache) | `mustache` | No qualifying concurrency implementation in reviewed product sources; not required by retained targets |
| [pantor/inja](https://github.com/pantor/inja) | `inja` | No qualifying concurrency implementation in reviewed product sources; not required by retained targets |

## Twenty-five more product implementations (2026-10-29)

All 25 tested repositories have at least 100 observed stars. The evidence below
is from pinned product code, excluding tests, examples and vendored engines.
Three selected profiles exercise threads; 22 are functional. Eligibility does
not imply their concurrent implementations were exercised by these selections.

| Repository | Product implementation witness | Eligibility reason | Selected coverage |
| --- | --- | --- | --- |
| [gperftools/gperftools](https://github.com/gperftools/gperftools/tree/87bb04e13d35c622328e6c36d27f46bdab06f705) | [`src/thread_cache_ptr.h:137`](https://github.com/gperftools/gperftools/blob/87bb04e13d35c622328e6c36d27f46bdab06f705/src/thread_cache_ptr.h#L137) | Allocator isolates per-thread cache state | functional allocator-runtime callback utility |
| [rttrorg/rttr](https://github.com/rttrorg/rttr/tree/7edbd580cfad509a3253c733e70144e36f02ecd4) | [`src/rttr/detail/type/type_register.cpp:494`](https://github.com/rttrorg/rttr/blob/7edbd580cfad509a3253c733e70144e36f02ecd4/src/rttr/detail/type/type_register.cpp#L494) | Reflection type registration protected by mutex | functional reflection-runtime enum flags |
| [redboltz/mqtt_cpp](https://github.com/redboltz/mqtt_cpp/tree/282b0aac345793f785cfc37abced6ec019cebe1c) | [`include/mqtt/broker/session_state.hpp:205`](https://github.com/redboltz/mqtt_cpp/blob/282b0aac345793f785cfc37abced6ec019cebe1c/include/mqtt/broker/session_state.hpp#L205) | Broker serializes shared offline-message state | functional MQTT broker allocation utility |
| [QBDI/QBDI](https://github.com/QBDI/QBDI/tree/3318580550215a0c7a64e9c2476e02eb5fc55f14) | [`src/Engine/LLVMCPU.cpp:92`](https://github.com/QBDI/QBDI/blob/3318580550215a0c7a64e9c2476e02eb5fc55f14/src/Engine/LLVMCPU.cpp#L92) | Concurrent engine construction synchronizes one-time LLVM target initialization | functional DBI runtime interval utility; deterministic original case |
| [facil-io/cstl](https://github.com/facil-io/cstl/tree/f1ac61b2f1697030736cca5ec65fedd8b1068620) | [`fio-stl/002 threads.h:253`](https://github.com/facil-io/cstl/blob/f1ac61b2f1697030736cca5ec65fedd8b1068620/fio-stl/002%20threads.h#L253) | Thread lifecycle implementation with pthread create/join and mutex backend | threaded bounded original basic/identity helpers plus functional mutex API |
| [bloomberg/bde](https://github.com/bloomberg/bde/tree/a4465cdbe7417a3edb4d036542e8622b68a12b05) | [`groups/bsl/bsls/bsls_bsllockimpl_pthread.h:125`](https://github.com/bloomberg/bde/blob/a4465cdbe7417a3edb4d036542e8622b68a12b05/groups/bsl/bsls/bsls_bsllockimpl_pthread.h#L125) | Mutex ownership and release implementation | threaded original guard ownership/release case; case 1 wall-clock ordering failure retained separately |
| [ned14/quickcpplib](https://github.com/ned14/quickcpplib/tree/15063607c24a5a6cb3bf4fa2770b57bb64e0a840) | [`include/quickcpplib/spinlock.hpp:210`](https://github.com/ned14/quickcpplib/blob/15063607c24a5a6cb3bf4fa2770b57bb64e0a840/include/quickcpplib/spinlock.hpp#L210) | CAS spinlock acquire and release protocol | functional spinlock API; unchanged two original cases |
| [ned14/outcome](https://github.com/ned14/outcome/tree/32f203695dea0073722699890d8f3faca58ff9bb) | [`include/outcome/detail/coroutine_support.ipp:447`](https://github.com/ned14/outcome/blob/32f203695dea0073722699890d8f3faca58ff9bb/include/outcome/detail/coroutine_support.ipp#L447) | Atomic coroutine resumption handshake | functional result/outcome equality comparisons |
| [microsoft/snmalloc](https://github.com/microsoft/snmalloc/tree/429346094239a08cc08e8ae1306fcab052fa8cf7) | [`src/snmalloc/ds_aal/prevent_fork.h:69`](https://github.com/microsoft/snmalloc/blob/429346094239a08cc08e8ae1306fcab052fa8cf7/src/snmalloc/ds_aal/prevent_fork.h#L69) | Atomic coordination between allocator workers and fork handlers | functional concurrent-allocator bit helpers; 128 checked 64-bit cases |
| [pistacheio/pistache](https://github.com/pistacheio/pistache/tree/a7b0dc9ec01b96b95bde55331d83e27a9bf800b9) | [`src/common/pist_timelog.cc:48`](https://github.com/pistacheio/pistache/blob/a7b0dc9ec01b96b95bde55331d83e27a9bf800b9/src/common/pist_timelog.cc#L48) | Shared thread timing registry protected by mutex | functional HTTP runtime type identity; complete original seven-check case |
| [boostorg/process](https://github.com/boostorg/process/tree/3db86ac69f509e2735d4c3fa9f687a3686d7a373) | [`include/boost/process/system.hpp:66`](https://github.com/boostorg/process/blob/3db86ac69f509e2735d4c3fa9f687a3686d7a373/include/boost/process/system.hpp#L66) | Child-process completion published atomically by asynchronous callback and polled by caller | functional asynchronous process runtime C-string view |
| [xiph/flac](https://github.com/xiph/flac/tree/e94ff9f68b8e7dbd3e9f8b1ac18a8eca1914f181) | [`src/libFLAC/stream_encoder.c:3526`](https://github.com/xiph/flac/blob/e94ff9f68b8e7dbd3e9f8b1ac18a8eca1914f181/src/libFLAC/stream_encoder.c#L3526) | Encoder starts parallel encoding worker threads | functional threaded encoder sample-rate and UTF-8/comment format validity; whole original suite |
| [scylladb/seastar](https://github.com/scylladb/seastar/tree/0f51d560d97ebceba7084ae28e94c9fb4ba4fb81) | [`include/seastar/core/smp.hh:329`](https://github.com/scylladb/seastar/blob/0f51d560d97ebceba7084ae28e94c9fb4ba4fb81/include/seastar/core/smp.hh#L329) | Per-thread SMP reactor ownership and cross-core task queues | functional asynchronous reactor fixed circular buffer; original edge case only |
| [zeromq/libzmq](https://github.com/zeromq/libzmq/tree/46493370217ac135246617fa2f6ac819d8b61bfc) | [`src/atomic_ptr.hpp:184`](https://github.com/zeromq/libzmq/blob/46493370217ac135246617fa2f6ac819d8b61bfc/src/atomic_ptr.hpp#L184) | CAS pointer synchronization for concurrent message queues | functional original atomic-counter C API; native vendored Unity engine |
| [ithewei/libhv](https://github.com/ithewei/libhv/tree/060a4b6c0cf8ae252741d0a58976376eac02e8c5) | [`base/hmutex.h:14`](https://github.com/ithewei/libhv/blob/060a4b6c0cf8ae252741d0a58976376eac02e8c5/base/hmutex.h#L14) | Event-runtime mutex locking implementation | functional event-loop runtime Base64; complete original internal test helper |
| [romange/helio](https://github.com/romange/helio/tree/961a34da652ef91ec5ced9c43b70af24473d5478) | [`base/spinlock.h:63`](https://github.com/romange/helio/blob/961a34da652ef91ec5ced9c43b70af24473d5478/base/spinlock.h#L63) | Atomic reader/writer spinlock arbitration | functional fiber-runtime string storage; 100 original size iterations |
| [h2o/h2o](https://github.com/h2o/h2o/tree/8c137fa1da5bb335335483a51cf17efd8af6ac5a) | [`lib/common/multithread.c:229`](https://github.com/h2o/h2o/blob/8c137fa1da5bb335335483a51cf17efd8af6ac5a/lib/common/multithread.c#L229) | Server owns worker threads and locked message queues | functional multithreaded HTTP server time parsing/formatting; native picotest |
| [ConorWilliams/Threadpool](https://github.com/ConorWilliams/Threadpool/tree/a757265d75c189ad0fd0e429c166efb6281f2770) | [`include/riften/thiefpool.hpp:71`](https://github.com/ConorWilliams/Threadpool/blob/a757265d75c189ad0fd0e429c166efb6281f2770/include/riften/thiefpool.hpp#L71) | Pool starts fixed worker threads and steals queued tasks | threaded original two-worker, twenty-future sleeping-task test; native doctest engine |
| [google/tcmalloc](https://github.com/google/tcmalloc/tree/56203b7187253d11075d04fdeaacf1c18e157f42) | [`tcmalloc/transfer_cache.h:364`](https://github.com/google/tcmalloc/blob/56203b7187253d11075d04fdeaacf1c18e157f42/tcmalloc/transfer_cache.h#L364) | Allocator publishes active concurrent cache-shard accounting atomically | functional concurrent-allocator prefetch API sanity; nine original checked calls |
| [facebook/rocksdb](https://github.com/facebook/rocksdb/tree/4c38c45ac10a73ff933b20610925da828e52c8ae) | [`util/threadpool_imp.cc:211`](https://github.com/facebook/rocksdb/blob/4c38c45ac10a73ff933b20610925da828e52c8ae/util/threadpool_imp.cc#L211) | Database worker pool serializes task queue/state | functional database integer/string coding; six bounded original cases |
| [drogonframework/drogon](https://github.com/drogonframework/drogon/tree/360980c9cd7205b94a0728a10eaa8cff19656977) | [`lib/inc/drogon/CacheMap.h:126`](https://github.com/drogonframework/drogon/blob/360980c9cd7205b94a0728a10eaa8cff19656977/lib/inc/drogon/CacheMap.h#L126) | Server cache expiry buckets protected across threads | functional asynchronous HTTP server string stream; native original Drogon test engine and registration support |
| [owent/libcopp](https://github.com/owent/libcopp/tree/5415988b5be0c13369d05c0ad2d8cf5e6ce66255) | [`src/libcotask/impl/task_impl.cpp:72`](https://github.com/owent/libcopp/blob/5415988b5be0c13369d05c0ad2d8cf5e6ce66255/src/libcotask/impl/task_impl.cpp#L72) | Atomic cooperative-task status transition protocol | functional cooperative runtime ownership utility; six original runtime-asserting cases, supported GTest backend |
| [protocolbuffers/protobuf](https://github.com/protocolbuffers/protobuf/tree/f0dc78d7e6e331b8c6bb2d5283e06aa26883ca7c) | [`src/google/protobuf/arena.cc:502`](https://github.com/protocolbuffers/protobuf/blob/f0dc78d7e6e331b8c6bb2d5283e06aa26883ca7c/src/google/protobuf/arena.cc#L502) | Arena publishes per-thread allocation blocks atomically | functional concurrent arena/runtime StringPiece; complete original thirteen-case suite |
| [libevent/libevent](https://github.com/libevent/libevent/tree/d82464a277d0f42703702c4dfd9af6af38595a83) | [`evthread_pthread.c:79`](https://github.com/libevent/libevent/blob/d82464a277d0f42703702c4dfd9af6af38595a83/evthread_pthread.c#L79) | Event runtime implements pthread mutex callbacks | functional concurrent event-runtime minheap; original 1024 insertions, 512 erasures and heap assertions |
| [oatpp/oatpp](https://github.com/oatpp/oatpp/tree/f83d648fd82dc222ef88aabbafb68efbd7d7bf50) | [`src/oatpp/data/type/Type.cpp:54`](https://github.com/oatpp/oatpp/blob/f83d648fd82dc222ef88aabbafb68efbd7d7bf50/src/oatpp/data/type/Type.cpp#L54) | Async server type registry protected by shared mutex | functional async server Base64; original UnitTest driver and leak-check reporting native |

`thiefpool_deque` is the required v1.1.0 dependency of the new Thiefpool
consumer. It is another archive version of the retained ConcurrentDeque project,
not another tested project. Function2 is reused at its existing exact upstream
required pin. Google Benchmark and Trantor gain native helper targets for Helio
and Drogon; all previous profiles and archive pins remain unchanged.

The JSON evidence stores source hashes and contextual snippets for these
witnesses. 25/25 Docker native controls and 25/25 PCT profiles pass at seeds 1729/1730: 66 shard actions (0 cached, 66 executed), 100 JUnit invocations and 100 exploration rounds. All 198 artifact digests/lengths and 126 original source hashes pass audit. All 24 existing adapter checks and the new binary-output regression pass (25 checks); all 240 prior labels preserve execution attributes.

No full-catalog campaign was run. See [catalog](catalog.md)
for selection, failure and native-engine boundaries.

## Twenty-five additional repositories (third expansion, 2026-10-29)

All 25 projects meet the requested cutoff. These pinned product-source
witnesses exclude examples, tests and vendored frameworks. Three selected
profiles are threaded; 22 are functional.

| Repository | Product implementation witness | Selected coverage |
| --- | --- | --- |
| [eclipse-paho/paho.mqtt.cpp](https://github.com/eclipse-paho/paho.mqtt.cpp/tree/561db58ddc4b2f9fdf652cd072a87bba0e274923) | [include/mqtt/thread_queue.h:32](https://github.com/eclipse-paho/paho.mqtt.cpp/blob/561db58ddc4b2f9fdf652cd072a87bba0e274923/include/mqtt/thread_queue.h#L32) | functional asynchronous MQTT runtime buffer ownership API |
| [eclipse-paho/paho.mqtt.c](https://github.com/eclipse-paho/paho.mqtt.c/tree/4a939ddb01eea581a32fd6f0adcfee51b91d2601) | [src/Thread.c:77](https://github.com/eclipse-paho/paho.mqtt.c/blob/4a939ddb01eea581a32fd6f0adcfee51b91d2601/src/Thread.c#L77) | functional threaded MQTT runtime Base64 vectors; complete original self-test |
| [cesanta/mongoose](https://github.com/cesanta/mongoose/tree/b766c656158aded41bc16fae43c45d513fca0a3d) | [src/queue.c:7](https://github.com/cesanta/mongoose/blob/b766c656158aded41bc16fae43c45d513fca0a3d/src/queue.c#L7) | functional six complete original HTTP/runtime string and buffer helpers |
| [google/glog](https://github.com/google/glog/tree/53d58e4531c7c90f71ddab503d915e027432447a) | [src/logging.cc:42](https://github.com/google/glog/blob/53d58e4531c7c90f71ddab503d915e027432447a/src/logging.cc#L42) | functional synchronized logger STL formatting; complete original executable |
| [gflags/gflags](https://github.com/gflags/gflags/tree/bdda022e7c34ab865c96fc933604b4b3e617d74d) | [src/mutex.h:290](https://github.com/gflags/gflags/blob/bdda022e7c34ab865c96fc933604b4b3e617d74d/src/mutex.h#L290) | functional mutex-protected flag registry and value/state restoration; three complete original helpers |
| [cisco/openh264](https://github.com/cisco/openh264/tree/1bca62311e447fd9c39fc93de2c4b96cd5ce971c) | [codec/common/src/WelsThreadLib.cpp:247](https://github.com/cisco/openh264/blob/1bca62311e447fd9c39fc93de2c4b96cd5ce971c/codec/common/src/WelsThreadLib.cpp#L247) | functional video worker-runtime task-list helpers; original bounded cases |
| [FFmpeg/FFmpeg](https://github.com/FFmpeg/FFmpeg/tree/0ea6606418c4602a9de5d43657b7b2f56b0f9681) | [libavutil/slicethread.c:189](https://github.com/FFmpeg/FFmpeg/blob/0ea6606418c4602a9de5d43657b7b2f56b0f9681/libavutil/slicethread.c#L189) | functional threaded multimedia runtime UUID parsing; complete original failure-return test |
| [google/highwayhash](https://github.com/google/highwayhash/tree/f8381f3331d9c56a9792f9b4a35f61c41108c39e) | [highwayhash/data_parallel.h:68](https://github.com/google/highwayhash/blob/f8381f3331d9c56a9792f9b4a35f61c41108c39e/highwayhash/data_parallel.h#L68) | threaded original four-worker RunTasks test; three timed tasks and final sum assertion |
| [urcu/userspace-rcu](https://github.com/urcu/userspace-rcu/tree/645fdc9b720606440a3b1ed74ad394e8eaad796b) | [src/urcu.c:134](https://github.com/urcu/userspace-rcu/blob/645fdc9b720606440a3b1ed74ad394e8eaad796b/src/urcu.c#L134) | functional RCU atomic API; all original widths/offsets/17-operation vectors, native TAP reporting |
| [mjansson/rpmalloc](https://github.com/mjansson/rpmalloc/tree/b8455bb84368ea58cc163c62e12b8fa8c4112e8b) | [rpmalloc/rpmalloc.c:331](https://github.com/mjansson/rpmalloc/blob/b8455bb84368ea58cc163c62e12b8fa8c4112e8b/rpmalloc/rpmalloc.c#L331) | functional threaded allocator calloc multiplication-overflow rejection; complete original helper |
| [KDAB/KDBindings](https://github.com/KDAB/KDBindings/tree/4b76386c2f5f3a3e288e4a78157ad0180117643c) | [src/kdbindings/connection_evaluator.h:66](https://github.com/KDAB/KDBindings/blob/4b76386c2f5f3a3e288e4a78157ad0180117643c/src/kdbindings/connection_evaluator.h#L66) | threaded complete ConnectionEvaluator case including two-thread deferred connection/emission subcases |
| [Cylix/cpp_redis](https://github.com/Cylix/cpp_redis/tree/de0e2665ab2fb058f8dd378aac2462ddc053e119) | [includes/cpp_redis/core/client.hpp:224](https://github.com/Cylix/cpp_redis/blob/de0e2665ab2fb058f8dd378aac2462ddc053e119/includes/cpp_redis/core/client.hpp#L224) | functional asynchronous Redis client reply value/error API |
| [pocoproject/poco](https://github.com/pocoproject/poco/tree/b6147eed0e69c92fdf8764eab2c197afa5296c53) | [Foundation/src/ThreadPool.cpp:85](https://github.com/pocoproject/poco/blob/b6147eed0e69c92fdf8764eab2c197afa5296c53/Foundation/src/ThreadPool.cpp#L85) | functional worker runtime byte-order suite; all four original CppUnit cases with native engine |
| [Mbed-TLS/mbedtls](https://github.com/Mbed-TLS/mbedtls/tree/22098d41c6620ce07cf8a0134d37302355e1e5ef) | [library/threading.c:83](https://github.com/Mbed-TLS/mbedtls/blob/22098d41c6620ce07cf8a0134d37302355e1e5ef/library/threading.c#L83) | functional TLS runtime Base64 vectors; complete original built-in self-test at v3.6.3 |
| [Alairion/not-enough-standards](https://github.com/Alairion/not-enough-standards/tree/9013a68ab88ded4b2ad07b594b5e5cb4d40c685c) | [include/nes/thread_pool.hpp:870](https://github.com/Alairion/not-enough-standards/blob/9013a68ab88ded4b2ad07b594b5e5cb4d40c685c/include/nes/thread_pool.hpp#L870) | threaded complete original task checkpoint/fence smoke test; original hardware-concurrency worker count |
| [DanEngelbrecht/bikeshed](https://github.com/DanEngelbrecht/bikeshed/tree/99237939acb93f71c0c02cfcb39ef88883659e39) | [src/bikeshed.h:113](https://github.com/DanEngelbrecht/bikeshed/blob/99237939acb93f71c0c02cfcb39ef88883659e39/src/bikeshed.h#L113) | functional lock-free task scheduler; complete original SingleTask native JCTest case |
| [PlatformLab/NanoLog](https://github.com/PlatformLab/NanoLog/tree/2a94d70f9d1db4da416053b1b926387fa068a59b) | [runtime/RuntimeLogger.cc:104](https://github.com/PlatformLab/NanoLog/blob/2a94d70f9d1db4da416053b1b926387fa068a59b/runtime/RuntimeLogger.cc#L104) | functional asynchronous logger pack/unpack and nibbler vectors; excludes original death-test case |
| [davisking/dlib](https://github.com/davisking/dlib/tree/9dfc591c950a45f7cdc399b961473927da4e892f) | [dlib/threads/threads_kernel_2.cpp:58](https://github.com/davisking/dlib/blob/9dfc591c950a45f7cdc399b961473927da4e892f/dlib/threads/threads_kernel_2.cpp#L58) | functional threaded runtime byte-order conversions; complete original registered tester with native framework support |
| [libplctag/libplctag](https://github.com/libplctag/libplctag/tree/7712ed7f1ee05ba0ebfca641b3f5c43da52a66ed) | [src/platform/posix/platform.c:665](https://github.com/libplctag/libplctag/blob/7712ed7f1ee05ba0ebfca641b3f5c43da52a66ed/src/platform/posix/platform.c#L665) | functional PLC worker runtime integer/float conversion; complete original stale-errno regression executable |
| [redis/hiredis](https://github.com/redis/hiredis/tree/5bb7f030f6631b243438cf0fdd3be84352b905bb) | [ssl.c:147](https://github.com/redis/hiredis/blob/5bb7f030f6631b243438cf0fdd3be84352b905bb/ssl.c#L147) | functional Redis TLS/thread-locking runtime command formatting and reply parser; two complete original helpers |
| [grpc/grpc](https://github.com/grpc/grpc/tree/32a21d399e1351de5ea34059233ef8f5cb3e7261) | [src/core/lib/event_engine/thread_pool/work_stealing_thread_pool.cc:206](https://github.com/grpc/grpc/blob/32a21d399e1351de5ea34059233ef8f5cb3e7261/src/core/lib/event_engine/thread_pool/work_stealing_thread_pool.cc#L206) | functional RPC worker runtime bitset initialization/full-set and integer/empty vectors; original loops unchanged |
| [nghttp2/nghttp2](https://github.com/nghttp2/nghttp2/tree/d76b8331d16200df3d969d94438a96495ffbe42b) | [src/HttpServer.cc:1847](https://github.com/nghttp2/nghttp2/blob/d76b8331d16200df3d969d94438a96495ffbe42b/src/HttpServer.cc#L1847) | functional threaded HTTP/2 server runtime Base64 vectors; complete original native Munit suite at v1.61.0 |
| [redis/redis](https://github.com/redis/redis/tree/a76a3689a0706dcec7955051e09bdba8dc7cefd8) | [src/bio.c:172](https://github.com/redis/redis/blob/a76a3689a0706dcec7955051e09bdba8dc7cefd8/src/bio.c#L172) | functional background-worker server original CRC64 correctness mode; supported custom arguments omit timing benchmarks |
| [log4cplus/log4cplus](https://github.com/log4cplus/log4cplus/tree/1747e1617bfc57c47ffb684e8b0598f54eb949bc) | [src/queue.cxx:57](https://github.com/log4cplus/log4cplus/blob/1747e1617bfc57c47ffb684e8b0598f54eb949bc/src/queue.cxx#L57) | functional synchronized logging runtime string helpers; complete original Catch case and all sections |
| [civetweb/civetweb](https://github.com/civetweb/civetweb/tree/d7ba35bbb649209c66e582d5a0244ba988a15159) | [src/civetweb.c:659](https://github.com/civetweb/civetweb/blob/d7ba35bbb649209c66e582d5a0244ba988a15159/src/civetweb.c#L659) | functional web worker runtime MIME/case comparison/query/URL helpers; five complete original Check cases, native engine no-fork mode; pinned published v1.16 |

Nadir supplies Bikeshed's original threading helper; `ng_munit` is nghttp2
v1.61.0's exact native Munit gitlink; Check supplies CivetWeb's native assertion
engine. These three archives are dependencies, not new tested projects. JSON
evidence records source hashes and contextual snippets for every witness.

25/25 Docker native controls and 25/25 PCT profiles pass at seeds 1729/1730: 76 freshly executed seeded shard actions, 290 JUnit invocations and 290 exploration rounds. All 228 artifact digests/lengths, 107 compiled-source hashes and 25 adapter checks pass. All 265 prior test labels preserve their execution attributes.

[Selection and failure boundaries](catalog.md).
Only this batch was run; no full-catalog campaign is claimed.


## Threaded FFmpeg and Redis audit (2026-10-29)

Pinned revisions, archive hashes, popularity observations and catalog eligibility
are unchanged. Four FFmpeg workloads have source and native worker-creation
proofs. Single-threaded FATE cases and Redis's 26 internal C groups are excluded
from default execution; the earlier UUID/CRC64 smoke profiles are now manual.
[The coverage audit](ffmpeg-redis.md) records the exact selection,
original workload bounds, instrumentation contract and remaining server/fixture
integration boundaries. No full-catalog run is claimed.
