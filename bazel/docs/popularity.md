# Repository popularity audit

GitHub star counts observed on 2026-10-26 (UTC), using GitHub's public
repository API and exact repository-page star counters. Counts can change.
Links below point to the repositories used for the observations; redirected
repositories use their current canonical names.

The selection cutoff is 100 stars. Boost modules are exempt because they
belong to Boost. The cutoff selects tested projects, rather than required
build dependencies: FXdiv remains because pthreadpool requires it. Source
revisions and hashes remain pinned; builds do not query popularity online.

At the cleanup checkpoint, the concurrency audit removed 69 repositories,
reducing the source table from 180 to 111 rows. After the expansions below,
the current catalog has 200 project rows, 217 archives including native helpers,
and 473 default PCT profiles / 3,722 two-seed shard actions, including the
pending FFmpeg failures recorded in [the coverage audit](ffmpeg-redis.md).
The [catalog-wide concurrency expansion](concurrency-coverage.md) adds test
selections within existing pinned repositories. It adds no repositories and
does not refresh the historical popularity observations.
See [concurrency policy](concurrency-policy.md) for
all retained product-code evidence and dependency paths. The star observations
and dated validation records below are historical; neither popularity nor an
earlier successful functional run establishes current eligibility. No star
counts were refreshed for this cleanup.

## Removed integrations

| Repository | Stars | Previous role |
| --- | ---: | --- |
| [alugowski/task-thread-pool](https://github.com/alugowski/task-thread-pool) | 49 | Enabled tests |
| [diffstorm/ConcurrentHashMap](https://github.com/diffstorm/ConcurrentHashMap) | 16 | Enabled tests |
| [dpuyda/scheduling](https://github.com/dpuyda/scheduling) | 69 | Enabled tests |
| [Felforge/orderBook](https://github.com/Felforge/orderBook) | 1 | Enabled tests |
| [KahanaT800/CPP-MPMC-ThreadPool](https://github.com/KahanaT800/CPP-MPMC-ThreadPool) | 0 | Enabled tests |
| [mitsuba-renderer/nanothread](https://github.com/mitsuba-renderer/nanothread) | 97 | Manual candidate |
| [rvaser/thread_pool](https://github.com/rvaser/thread_pool) | 19 | Enabled tests |
| [stlab/stlab-execution](https://github.com/stlab/stlab-execution) | 0 | Enabled tests |

## Retained archives at the 2026-10-26 checkpoint

This includes supporting libraries and manual candidates as well as enabled
test projects. The configured-suite table in [catalog](catalog.md)
is the list of enabled projects.

| Repository | Archive name | Stars | Selection |
| --- | --- | ---: | --- |
| [alibaba/async_simple](https://github.com/alibaba/async_simple) | `async_simple` | 2,209 | Meets cutoff |
| [asyncpp/asyncpp](https://github.com/asyncpp/asyncpp) | `asyncpp` | 110 | Meets cutoff |
| [bloomen/transwarp](https://github.com/bloomen/transwarp) | `transwarp` | 632 | Meets cutoff |
| [boostorg/atomic](https://github.com/boostorg/atomic) | `boost_atomic` | 67 | Boost exemption |
| [boostorg/fiber](https://github.com/boostorg/fiber) | `boost_fiber` | 512 | Boost exemption |
| [boostorg/lockfree](https://github.com/boostorg/lockfree) | `boost_lockfree` | 161 | Boost exemption |
| [boostorg/pool](https://github.com/boostorg/pool) | `boost_pool` | 58 | Boost exemption |
| [boostorg/signals2](https://github.com/boostorg/signals2) | `boost_signals2` | 90 | Boost exemption |
| [boostorg/smart_ptr](https://github.com/boostorg/smart_ptr) | `boost_smart_ptr` | 111 | Boost exemption |
| [boostorg/sync](https://github.com/boostorg/sync) | `boost_sync` | 19 | Boost exemption |
| [boostorg/thread](https://github.com/boostorg/thread) | `boost_thread` | 211 | Boost exemption |
| [cameron314/concurrentqueue](https://github.com/cameron314/concurrentqueue) | `concurrentqueue` | 12,528 | Meets cutoff |
| [cameron314/readerwriterqueue](https://github.com/cameron314/readerwriterqueue) | `readerwriterqueue` | 4,635 | Meets cutoff |
| [catchorg/Catch2](https://github.com/catchorg/Catch2) | `catch2` | 21,534 | Meets cutoff |
| [catchorg/Catch2](https://github.com/catchorg/Catch2) | `stdexec_catch2` | 21,534 | Meets cutoff |
| [chenshuo/muduo](https://github.com/chenshuo/muduo) | `muduo` | 16,277 | Meets cutoff |
| [chriskohlhoff/asio](https://github.com/chriskohlhoff/asio) | `asio` | 6,218 | Meets cutoff |
| [concurrencykit/ck](https://github.com/concurrencykit/ck) | `concurrency_kit` | 2,710 | Meets cutoff |
| [ConorWilliams/libfork](https://github.com/ConorWilliams/libfork) | `libfork` | 901 | Meets cutoff |
| [copperspice/cs_libguarded](https://github.com/copperspice/cs_libguarded) | `libguarded` | 246 | Meets cutoff |
| [David-Haim/concurrencpp](https://github.com/David-Haim/concurrencpp) | `concurrencpp` | 2,774 | Meets cutoff |
| [DNedic/lockfree](https://github.com/DNedic/lockfree) | `dnedic_lockfree` | 988 | Meets cutoff |
| [doctest/doctest](https://github.com/doctest/doctest) | `doctest` | 6,902 | Meets cutoff |
| [efficient/libcuckoo](https://github.com/efficient/libcuckoo) | `libcuckoo` | 1,752 | Meets cutoff |
| [erez-strauss/lockfree_mpmc_queue](https://github.com/erez-strauss/lockfree_mpmc_queue) | `es_mpmc_queue` | 265 | Meets cutoff |
| [facebookexperimental/libunifex](https://github.com/facebookexperimental/libunifex) | `libunifex` | 1,724 | Meets cutoff |
| [facebookincubator/dispenso](https://github.com/facebookincubator/dispenso) | `dispenso` | 312 | Meets cutoff |
| [fmtlib/fmt](https://github.com/fmtlib/fmt) | `fmt` | 25,896 | Meets cutoff |
| [gabime/spdlog](https://github.com/gabime/spdlog) | `spdlog` | 29,709 | Meets cutoff |
| [google/googletest](https://github.com/google/googletest) | `googletest` | 39,664 | Meets cutoff |
| [google/marl](https://github.com/google/marl) | `marl` | 2,002 | Meets cutoff |
| [google/re2](https://github.com/google/re2) | `re2` | 9,833 | Meets cutoff |
| [greg7mdp/parallel-hashmap](https://github.com/greg7mdp/parallel-hashmap) | `parallel_hashmap` | 3,224 | Meets cutoff |
| [inkooboo/thread-pool-cpp](https://github.com/inkooboo/thread-pool-cpp) | `inkooboo_thread_pool` | 585 | Meets cutoff |
| [jbaldwin/libcoro](https://github.com/jbaldwin/libcoro) | `libcoro` | 968 | Meets cutoff |
| [josuttis/jthread](https://github.com/josuttis/jthread) | `jthread` | 198 | Meets cutoff |
| [khizmax/libcds](https://github.com/khizmax/libcds) | `libcds` | 2,746 | Meets cutoff |
| [lewissbaker/cppcoro](https://github.com/lewissbaker/cppcoro) | `cppcoro` | 3,888 | Meets cutoff |
| [Maratyszcza/FXdiv](https://github.com/Maratyszcza/FXdiv) | `fxdiv` | 61 | Required pthreadpool dependency |
| [Maratyszcza/pthreadpool](https://github.com/Maratyszcza/pthreadpool) | `pthreadpool` | 395 | Meets cutoff |
| [max0x7ba/atomic_queue](https://github.com/max0x7ba/atomic_queue) | `atomic_queue` | 1,901 | Meets cutoff |
| [mbrossard/threadpool](https://github.com/mbrossard/threadpool) | `mbrossard_threadpool` | 900 | Meets cutoff |
| [microsoft/L4](https://github.com/microsoft/L4) | `l4` | 210 | Meets cutoff |
| [mpoeter/xenium](https://github.com/mpoeter/xenium) | `xenium` | 659 | Meets cutoff |
| [Naios/continuable](https://github.com/Naios/continuable) | `continuable` | 852 | Meets cutoff |
| [Naios/function2](https://github.com/Naios/function2) | `function2` | 607 | Meets cutoff |
| [NVIDIA/stdexec](https://github.com/NVIDIA/stdexec) | `stdexec` | 2,471 | Meets cutoff |
| [odygrd/quill](https://github.com/odygrd/quill) | `quill` | 3,070 | Meets cutoff |
| [ptsouchlos/thread-pool](https://github.com/ptsouchlos/thread-pool) | `dp_thread_pool` | 570 | Meets cutoff |
| [rigtorp/MPMCQueue](https://github.com/rigtorp/MPMCQueue) | `mpmcqueue` | 1,581 | Meets cutoff |
| [rigtorp/SPSCQueue](https://github.com/rigtorp/SPSCQueue) | `spscqueue` | 1,319 | Meets cutoff |
| [Stiffstream/sobjectizer](https://github.com/Stiffstream/sobjectizer) | `sobjectizer` | 628 | Meets cutoff |
| [taskflow/taskflow](https://github.com/taskflow/taskflow) | `taskflow` | 12,213 | Meets cutoff |
| [taskflow/work-stealing-queue](https://github.com/taskflow/work-stealing-queue) | `taskflow_wsq` | 342 | Meets cutoff |
| [tinycthread/tinycthread](https://github.com/tinycthread/tinycthread) | `tinycthread` | 1,043 | Meets cutoff |
| [tlx/tlx](https://github.com/tlx/tlx) | `tlx` | 457 | Meets cutoff |
| [uxlfoundation/oneTBB](https://github.com/uxlfoundation/oneTBB) | `onetbb` | 6,770 | Meets cutoff |
| [wqking/eventpp](https://github.com/wqking/eventpp) | `eventpp` | 1,683 | Meets cutoff |
| [YACLib/YACLib](https://github.com/YACLib/YACLib) | `yaclib` | 299 | Meets cutoff |
| [yohhoy/yamc](https://github.com/yohhoy/yamc) | `yamc` | 124 | Meets cutoff |

## Cleanup validation

Docker Bazel queries resolved the retained dependency graph, including manual
probes. The default target set is exactly the previous catalog minus the
31 targets belonging to the seven removed enabled projects. All retained
Boost modules and pthreadpool's FXdiv dependency still resolve.

The [retained-suite check](http://localhost:8080/invocation/29fdc1aa-3fff-4ba0-88af-d0ec525c0b4c)
passed pthreadpool and Boost.Sync under RR with both campaign seeds:
32 seeded test actions across the two targets. No complete combined
51-repository rerun is claimed.

## Five-project expansion (2026-10-26 UTC)

GitHub's public API was queried again for these newly selected projects.
Counts below are observations, not build inputs.

| Repository | Bazel archive | Stars | Selection |
| --- | --- | ---: | --- |
| [yhirose/cpp-httplib](https://github.com/yhirose/cpp-httplib) | `cpp_httplib` | 16,942 | Meets cutoff |
| [USCiLab/cereal](https://github.com/USCiLab/cereal) | `cereal` | 4,711 | Meets cutoff |
| [morganstanley/binlog](https://github.com/morganstanley/binlog) | `binlog` | 796 | Meets cutoff |
| [stlab/stlab](https://github.com/stlab/stlab) | `stlab` | 682 | Meets cutoff |
| [libuv/libuv](https://github.com/libuv/libuv) | `libuv` | 27,285 | Meets cutoff |
| [stlab/stlab-execution](https://github.com/stlab/stlab-execution) | `stlab_execution` | 0 | Required STLab runtime dependency only |

`stlab/libraries` redirects to `stlab/stlab`. The zero-star execution split
is restored solely as a dependency of that eligible project. Its own tests
remain excluded, and it does not count as a sixth tested repository. The
historical removal table above records its former independent integration.


## Second five-project expansion (2026-10-26 UTC)

GitHub's public repository API supplied these observations for the newly
pinned projects. All five exceed the existing 100-star cutoff. These counts
are observations rather than build inputs; source commits remain pinned.

| Repository | Bazel archive | Stars | Selection |
| --- | --- | ---: | --- |
| [abseil/abseil-cpp](https://github.com/abseil/abseil-cpp) | `abseil` | 18,170 | Meets cutoff |
| [google/highway](https://github.com/google/highway) | `highway` | 5,948 | Meets cutoff |
| [KjellKod/g3log](https://github.com/KjellKod/g3log) | `g3log` | 966 | Meets cutoff |
| [simdjson/simdjson](https://github.com/simdjson/simdjson) | `simdjson` | 24,465 | Meets cutoff |
| [microsoft/mimalloc](https://github.com/microsoft/mimalloc) | `mimalloc` | 13,497 | Meets cutoff |


## Third five-project expansion (2026-10-27 UTC)

GitHub repository API observations for the five newly tested projects.
All exceed the existing 100-star cutoff; counts are not build inputs.

| Repository | Bazel archive | Stars | Selection |
| --- | --- | ---: | --- |
| [nlohmann/json](https://github.com/nlohmann/json) | `nlohmann_json` | 50,809 | Meets cutoff |
| [hudson-trading/corral](https://github.com/hudson-trading/corral) | `corral` | 301 | Meets cutoff |
| [dkormalev/asynqro](https://github.com/dkormalev/asynqro) | `asynqro` | 132 | Meets cutoff |
| [palacaze/sigslot](https://github.com/palacaze/sigslot) | `sigslot` | 913 | Meets cutoff |
| [rollbear/trompeloeil](https://github.com/rollbear/trompeloeil) | `trompeloeil` | 883 | Meets cutoff |

Catch2 2.13.9 is pinned separately as Corral's native test-framework
dependency. It does not count as another tested repository.


## Ten-project expansion (2026-10-27 UTC)

GitHub API observations from candidate selection are recorded below.
Boost.Unordered uses the agreed Boost-module exemption. The other tested
projects meet the 100-star cutoff. Builds use pinned revisions and hashes;
these observations are not build inputs.

| Repository | Bazel archive | Stars | Selection |
| --- | --- | ---: | --- |
| [boostorg/leaf](https://github.com/boostorg/leaf) | `boost_leaf` | 339 | Meets cutoff |
| [boostorg/uuid](https://github.com/boostorg/uuid) | `boost_uuid` | 125 | Meets cutoff |
| [boostorg/container](https://github.com/boostorg/container) | `boost_container` | 127 | Meets cutoff |
| [boostorg/unordered](https://github.com/boostorg/unordered) | `boost_unordered` | 93 | Boost exemption |
| [yhirose/cpp-peglib](https://github.com/yhirose/cpp-peglib) | `cpp_peglib` | 1,066 | Meets cutoff |
| [greg7mdp/gtl](https://github.com/greg7mdp/gtl) | `gtl` | 331 | Meets cutoff |
| [libcpr/cpr](https://github.com/libcpr/cpr) | `cpr` | 7,458 | Meets cutoff |
| [an-tao/trantor](https://github.com/an-tao/trantor) | `trantor` | 506 | Meets cutoff |
| [Tencent/rapidjson](https://github.com/Tencent/rapidjson) | `rapidjson` | 15,147 | Meets cutoff |
| [SergiusTheBest/plog](https://github.com/SergiusTheBest/plog) | `plog` | 2,596 | Meets cutoff |

Boost.Core, Boost.Compat and Boost.Move are pinned header dependencies only
(156, 11 and 23 stars respectively when fetched). They add no tested
repositories to the total. Plog's star observation is retained from the
preceding candidate audit; the remaining project observations are dated
2026-10-27 in the local evidence.


## Second ten-project expansion (2026-10-27 UTC)

GitHub's repository API supplied the initial observations. After its public
API rate limit was reached, exact `stargazerCount` values from GitHub's
repository pages supplied the remaining observations. Source archives stay
pinned; builds never query popularity. Flyweight uses the agreed Boost-module
exemption. All other newly tested projects exceed 100 stars.

| Repository | Bazel archive | Stars | Selection |
| --- | --- | ---: | --- |
| [boostorg/flyweight](https://github.com/boostorg/flyweight) | `boost_flyweight` | 15 | Boost exemption |
| [boostorg/interprocess](https://github.com/boostorg/interprocess) | `boost_interprocess` | 188 | Meets cutoff |
| [microsoft/GSL](https://github.com/microsoft/GSL) | `gsl` | 6,731 | Meets cutoff |
| [google/googletest](https://github.com/google/googletest) | `googletest` | 39,670 | Meets cutoff |
| [martinus/unordered_dense](https://github.com/martinus/unordered_dense) | `unordered_dense` | 1,505 | Meets cutoff |
| [TartanLlama/expected](https://github.com/TartanLlama/expected) | `tl_expected` | 1,893 | Meets cutoff |
| [TartanLlama/optional](https://github.com/TartanLlama/optional) | `tl_optional` | 924 | Meets cutoff |
| [preshing/turf](https://github.com/preshing/turf) | `turf` | 561 | Meets cutoff |
| [abumq/easyloggingpp](https://github.com/abumq/easyloggingpp) | `easyloggingpp` | 3,933 | Meets cutoff |
| [danielaparker/jsoncons](https://github.com/danielaparker/jsoncons) | `jsoncons` | 854 | Meets cutoff |

GoogleTest was already a required native framework dependency; this expansion
adds its own original mutex/TLS tests, so it now counts as a tested project.
Its source revision and framework configuration are retained. Easylogging++
is archived upstream but exceeds the popularity cutoff. Repository metadata
and the relevant page snapshots are retained with the local evidence.


## Thirteen-project expansion (2026-10-27 UTC)

Dated observations from GitHub's public repository pages/API are recorded
below. Boost.Optional uses the agreed Boost-module exemption; the other
twelve newly tested repositories meet the 100-star cutoff. Builds use pinned
commits and hashes, and do not depend on changing star counts.

| Repository | Bazel archive | Stars | Selection |
| --- | --- | ---: | --- |
| [boostorg/optional](https://github.com/boostorg/optional) | `boost_optional` | 60 | Boost exemption |
| [google/crc32c](https://github.com/google/crc32c) | `crc32c` | 516 | Meets cutoff |
| [mpark/variant](https://github.com/mpark/variant) | `mpark_variant` | 716 | Meets cutoff |
| [CLIUtils/CLI11](https://github.com/CLIUtils/CLI11) | `cli11` | 4,508 | Meets cutoff |
| [facebook/folly](https://github.com/facebook/folly) | `folly` | 30,553 | Meets cutoff |
| [ericniebler/range-v3](https://github.com/ericniebler/range-v3) | `range_v3` | 4,376 | Meets cutoff |
| [google/snappy](https://github.com/google/snappy) | `snappy` | 6,625 | Meets cutoff |
| [marzer/tomlplusplus](https://github.com/marzer/tomlplusplus) | `tomlplusplus` | 2,175 | Meets cutoff |
| [jarro2783/cxxopts](https://github.com/jarro2783/cxxopts) | `cxxopts` | 4,825 | Meets cutoff |
| [taocpp/PEGTL](https://github.com/taocpp/PEGTL) | `pegtl` | 2,169 | Meets cutoff |
| [serge-sans-paille/frozen](https://github.com/serge-sans-paille/frozen) | `frozen` | 1,582 | Meets cutoff |
| [Tessil/robin-map](https://github.com/Tessil/robin-map) | `robin_map` | 1,516 | Meets cutoff |
| [nemtrif/utfcpp](https://github.com/nemtrif/utfcpp) | `utfcpp` | 2,004 | Meets cutoff |


## Nine-project expansion (2026-10-28 UTC)

GitHub's public repository API supplied the following observations during
selection. All nine projects meet the cutoff directly, including the two
Boost modules. Counts are observations rather than build inputs. Each
archive remains pinned by commit and SHA-256.

| Repository | Bazel archive | Stars | Selection |
| --- | --- | ---: | --- |
| [vpetrigo/caches](https://github.com/vpetrigo/caches) | `caches` | 384 | Meets cutoff |
| [boostorg/asio](https://github.com/boostorg/asio) | `boost_asio` | 1,627 | Meets cutoff |
| [boostorg/beast](https://github.com/boostorg/beast) | `boost_beast` | 4,830 | Meets cutoff |
| [Tessil/hopscotch-map](https://github.com/Tessil/hopscotch-map) | `hopscotch_map` | 851 | Meets cutoff |
| [Tessil/ordered-map](https://github.com/Tessil/ordered-map) | `ordered_map` | 579 | Meets cutoff |
| [jbeder/yaml-cpp](https://github.com/jbeder/yaml-cpp) | `yaml_cpp` | 6,144 | Meets cutoff |
| [zeux/pugixml](https://github.com/zeux/pugixml) | `pugixml` | 4,664 | Meets cutoff |
| [Neargye/magic_enum](https://github.com/Neargye/magic_enum) | `magic_enum` | 6,244 | Meets cutoff |
| [skypjack/entt](https://github.com/skypjack/entt) | `entt` | 13,225 | Meets cutoff |

The source catalog counts Boost.Asio separately from standalone Asio because
they are separate upstream repositories; this does not imply independent
algorithmic coverage. Full repository API responses and source hash records
are retained with the ignored nine-project validation evidence.


## Thirty-one-project expansion (2026-10-28 UTC)

Live GitHub repository API metadata and exact repository-page counters supplied
these observations. Each tested repository meets the 100-star cutoff directly;
none of the eight Boost additions uses an exemption. Sources are pinned by
full commit and SHA-256. Popularity observations are not build inputs.

| Repository | Bazel archive | Stars | Selection |
| --- | --- | ---: | --- |
| [boostorg/filesystem](https://github.com/boostorg/filesystem) | `boost_filesystem` | 181 | Meets cutoff |
| [boostorg/regex](https://github.com/boostorg/regex) | `boost_regex` | 118 | Meets cutoff |
| [boostorg/hana](https://github.com/boostorg/hana) | `boost_hana` | 1,848 | Meets cutoff |
| [boostorg/pfr](https://github.com/boostorg/pfr) | `boost_pfr` | 1,494 | Meets cutoff |
| [boostorg/json](https://github.com/boostorg/json) | `boost_json` | 480 | Meets cutoff |
| [boostorg/url](https://github.com/boostorg/url) | `boost_url` | 207 | Meets cutoff |
| [boostorg/serialization](https://github.com/boostorg/serialization) | `boost_serialization` | 135 | Meets cutoff |
| [boostorg/nowide](https://github.com/boostorg/nowide) | `boost_nowide` | 191 | Meets cutoff |
| [p-ranav/argparse](https://github.com/p-ranav/argparse) | `argparse` | 3,561 | Meets cutoff |
| [Neargye/nameof](https://github.com/Neargye/nameof) | `nameof` | 2,367 | Meets cutoff |
| [martinus/robin-hood-hashing](https://github.com/martinus/robin-hood-hashing) | `robin_hood` | 1,618 | Meets cutoff |
| [martinus/nanobench](https://github.com/martinus/nanobench) | `nanobench` | 1,749 | Meets cutoff |
| [Tessil/sparse-map](https://github.com/Tessil/sparse-map) | `sparse_map` | 370 | Meets cutoff |
| [Tessil/array-hash](https://github.com/Tessil/array-hash) | `array_hash` | 187 | Meets cutoff |
| [Tessil/hat-trie](https://github.com/Tessil/hat-trie) | `hat_trie` | 874 | Meets cutoff |
| [dropbox/json11](https://github.com/dropbox/json11) | `json11` | 2,584 | Meets cutoff |
| [sheredom/hashmap.h](https://github.com/sheredom/hashmap.h) | `sheredom_hashmap` | 464 | Meets cutoff |
| [sheredom/utf8.h](https://github.com/sheredom/utf8.h) | `sheredom_utf8` | 1,997 | Meets cutoff |
| [sheredom/json.h](https://github.com/sheredom/json.h) | `sheredom_json` | 844 | Meets cutoff |
| [brofield/simpleini](https://github.com/brofield/simpleini) | `simpleini` | 1,325 | Meets cutoff |
| [gulrak/filesystem](https://github.com/gulrak/filesystem) | `ghc_filesystem` | 1,576 | Meets cutoff |
| [rollbear/strong_type](https://github.com/rollbear/strong_type) | `strong_type` | 484 | Meets cutoff |
| [foonathan/type_safe](https://github.com/foonathan/type_safe) | `type_safe` | 1,649 | Meets cutoff |
| [foonathan/memory](https://github.com/foonathan/memory) | `foonathan_memory` | 1,620 | Meets cutoff |
| [TartanLlama/function_ref](https://github.com/TartanLlama/function_ref) | `tl_function_ref` | 183 | Meets cutoff |
| [mpark/patterns](https://github.com/mpark/patterns) | `mpark_patterns` | 687 | Meets cutoff |
| [eyalz800/zpp_bits](https://github.com/eyalz800/zpp_bits) | `zpp_bits` | 1,013 | Meets cutoff |
| [rpclib/rpclib](https://github.com/rpclib/rpclib) | `rpclib` | 1,839 | Meets cutoff |
| [dmlc/dmlc-core](https://github.com/dmlc/dmlc-core) | `dmlc_core` | 878 | Meets cutoff |
| [c42f/tinyformat](https://github.com/c42f/tinyformat) | `tinyformat` | 562 | Meets cutoff |
| [cbeck88/visit_struct](https://github.com/cbeck88/visit_struct) | `visit_struct` | 656 | Meets cutoff |

All 31 add passing native and instrumented selections; supporting libraries
are not counted as additional tested projects. Ineligible candidates such as
Boost.Describe (78), Boost.MultiIndex (59), Boost.DLL (67), Boost.Variant2 (71)
and BlockingCollection (67) were excluded. Candidates without usable existing
assertion-based tests were not promoted. Metadata responses/page snapshots,
observation times and archive digests are kept in the ignored validation evidence.


## Twenty-five-repository expansion, 2026-10-28

Live GitHub public API metadata and exact repository-page counters were observed
on 2026-10-28 (UTC). The table uses canonical names, including redirects from
martinmoene's lite repositories and bitwizeshift/expected. Exact observation
instants and original responses/page snapshots are retained with the ignored
batch evidence. Every tested addition directly meets the explicit 100-star
cutoff; the minimum is 156. The two Boost modules do not use an exemption.
Popularity is a selection observation, not a build dependency.

| Repository | Bazel archive | Observed stars | UTC observation |
| --- | --- | ---: | --- |
| [nonstd-lite/string-view-lite](https://github.com/nonstd-lite/string-view-lite) | `string_view_lite` | 479 | 2026-10-28 01:02:48 |
| [nonstd-lite/span-lite](https://github.com/nonstd-lite/span-lite) | `span_lite` | 519 | 2026-10-28 01:02:48 |
| [nonstd-lite/optional-lite](https://github.com/nonstd-lite/optional-lite) | `optional_lite` | 423 | 2026-10-28 01:02:48 |
| [nonstd-lite/expected-lite](https://github.com/nonstd-lite/expected-lite) | `expected_lite` | 561 | 2026-10-28 01:02:54 |
| [nonstd-lite/any-lite](https://github.com/nonstd-lite/any-lite) | `any_lite` | 156 | 2026-10-28 01:03:02 |
| [nonstd-lite/variant-lite](https://github.com/nonstd-lite/variant-lite) | `variant_lite` | 251 | 2026-10-28 01:02:56 |
| [gsl-lite/gsl-lite](https://github.com/gsl-lite/gsl-lite) | `gsl_lite` | 989 | 2026-10-28 01:02:50 |
| [mapbox/variant](https://github.com/mapbox/variant) | `mapbox_variant` | 384 | 2026-10-28 01:02:50 |
| [fraillt/bitsery](https://github.com/fraillt/bitsery) | `bitsery` | 1,268 | 2026-10-28 01:02:51 |
| [andrewrk/libsoundio](https://github.com/andrewrk/libsoundio) | `soundio` | 2,109 | 2026-10-28 01:03:08 |
| [madler/zlib](https://github.com/madler/zlib) | `zlib` | 7,172 | 2026-10-28 01:02:58 |
| [lz4/lz4](https://github.com/lz4/lz4) | `lz4` | 12,176 | 2026-10-28 01:02:58 |
| [nothings/stb](https://github.com/nothings/stb) | `stb` | 34,895 | 2026-10-28 01:03:11 |
| [kokke/tiny-AES-c](https://github.com/kokke/tiny-AES-c) | `tiny_aes` | 5,019 | 2026-10-28 01:03:15 |
| [tidwall/btree.c](https://github.com/tidwall/btree.c) | `tidwall_btree` | 378 | 2026-10-28 01:03:16 |
| [taocpp/json](https://github.com/taocpp/json) | `tao_json` | 683 | 2026-10-28 01:03:13 |
| [sgorsten/linalg](https://github.com/sgorsten/linalg) | `linalg` | 973 | 2026-10-28 01:04:11 |
| [skeeto/optparse](https://github.com/skeeto/optparse) | `optparse` | 379 | 2026-10-28 01:04:05 |
| [zserge/jsmn](https://github.com/zserge/jsmn) | `jsmn` | 4,204 | 2026-10-28 01:04:05 |
| [bitwizeshift/result](https://github.com/bitwizeshift/result) | `bit_result` | 313 | 2026-10-28 01:03:13 |
| [boostorg/math](https://github.com/boostorg/math) | `boost_math` | 377 | 2026-10-28 01:10:01 |
| [boostorg/multiprecision](https://github.com/boostorg/multiprecision) | `boost_multiprecision` | 268 | 2026-10-28 01:09:57 |
| [fastfloat/fast_float](https://github.com/fastfloat/fast_float) | `fast_float` | 2,136 | 2026-10-28 01:09:56 |
| [ebiggers/libdeflate](https://github.com/ebiggers/libdeflate) | `libdeflate` | 1,315 | 2026-10-28 01:02:58 |
| [boost-ext/sml](https://github.com/boost-ext/sml) | `boost_sml` | 1,416 | 2026-10-28 01:03:14 |

All 25 add passing native and PCT selections; dependencies and rejected probes
are not counted as additional tested projects. PLF Colony/List, xxHash,
tidwall/hashmap.c and Boost.UT were not promoted without complete passing
selected evidence. mapbox/eternal's available checks were constexpr-only on
this compiler; PicoSHA2's harness printed failures without propagating failure
status; no runtime test bodies were invented to pad the count. Projects below
100 stars, such as marzer/muu (29) and iboB/splat (5), were excluded. The source
catalog now retains 165 historically tested repositories, while the default
project campaign contains 226 PCT profiles; these are different units.


## Fifteen-repository expansion, 2026-10-28

Fresh GitHub public API or repository-page observations (UTC) verify that all
15 newly tested source repositories meet the explicit 100-star cutoff. The
minimum is 132; no Boost exemption is used. These four Boost modules are
related components. Exact snapshots and archive digests are retained with the
batch evidence; source commits and SHA-256 pins are in `MODULE.bazel`.
Popularity is not queried by builds.

| Repository | Archive | Stars | Observed UTC | Pinned revision |
| --- | --- | ---: | --- | --- |
| [boostorg/algorithm](https://github.com/boostorg/algorithm) | `boost_algorithm` | 132 | 2026-10-28T06:31:58.781047+00:00 | [`28dd87b90e79c5e1d9de82835125aa2bcbb3f468`](https://github.com/boostorg/algorithm/tree/28dd87b90e79c5e1d9de82835125aa2bcbb3f468) |
| [boostorg/stacktrace](https://github.com/boostorg/stacktrace) | `boost_stacktrace` | 497 | 2026-10-28T06:32:04.529743+00:00 | [`12e3743e58a7f9235610624f37bbeae83994453a`](https://github.com/boostorg/stacktrace/tree/12e3743e58a7f9235610624f37bbeae83994453a) |
| [boostorg/spirit](https://github.com/boostorg/spirit) | `boost_spirit` | 434 | 2026-10-28T06:32:06.414445+00:00 | [`859fd9cf85e2be2ea284690ce914cb5af47159b3`](https://github.com/boostorg/spirit/tree/859fd9cf85e2be2ea284690ce914cb5af47159b3) |
| [boostorg/geometry](https://github.com/boostorg/geometry) | `boost_geometry` | 517 | 2026-10-28T06:32:02.306723+00:00 | [`13fdbb4a7de0e945f54c20988a8441aa2749f26b`](https://github.com/boostorg/geometry/tree/13fdbb4a7de0e945f54c20988a8441aa2749f26b) |
| [ReneNyffenegger/cpp-base64](https://github.com/ReneNyffenegger/cpp-base64) | `cpp_base64` | 1,040 | 2026-10-28T06:32:00.088098+00:00 | [`951de609dbe27ce8864dfe47323c4ade96bee86e`](https://github.com/ReneNyffenegger/cpp-base64/tree/951de609dbe27ce8864dfe47323c4ade96bee86e) |
| [Thalhammer/jwt-cpp](https://github.com/Thalhammer/jwt-cpp) | `jwt_cpp` | 1,168 | 2026-10-28T06:32:01.409762+00:00 | [`1e9b1354e1b70fce293277d01abdd02b0082b1de`](https://github.com/Thalhammer/jwt-cpp/tree/1e9b1354e1b70fce293277d01abdd02b0082b1de) |
| [p-ranav/tabulate](https://github.com/p-ranav/tabulate) | `tabulate` | 2,178 | 2026-10-28T06:32:02.779659+00:00 | [`b26c2fe511baffaa2ae3e8c4a73c679adfdd890b`](https://github.com/p-ranav/tabulate/tree/b26c2fe511baffaa2ae3e8c4a73c679adfdd890b) |
| [troydhanson/uthash](https://github.com/troydhanson/uthash) | `uthash` | 4,790 | 2026-10-28T06:32:06.626550+00:00 | [`a49bed0b4abb7dff16c73906dcdc8a9718d582d2`](https://github.com/troydhanson/uthash/tree/a49bed0b4abb7dff16c73906dcdc8a9718d582d2) |
| [d99kris/rapidcsv](https://github.com/d99kris/rapidcsv) | `rapidcsv` | 1,080 | 2026-10-28T06:32:11.145328+00:00 | [`3c8131af7596329c50380ef3f8975e45742b1d60`](https://github.com/d99kris/rapidcsv/tree/3c8131af7596329c50380ef3f8975e45742b1d60) |
| [vincentlaucsb/csv-parser](https://github.com/vincentlaucsb/csv-parser) | `csv_parser` | 1,135 | 2026-10-28T06:32:11.924093+00:00 | [`705ea5cf5c38b51cf03a3e4425c3f820b9b532da`](https://github.com/vincentlaucsb/csv-parser/tree/705ea5cf5c38b51cf03a3e4425c3f820b9b532da) |
| [emil-e/rapidcheck](https://github.com/emil-e/rapidcheck) | `rapidcheck` | 1,113 | 2026-10-28T06:32:09.668003+00:00 | [`2c3c4365aca21ef4e612768fdc95b1ce8b39a651`](https://github.com/emil-e/rapidcheck/tree/2c3c4365aca21ef4e612768fdc95b1ce8b39a651) |
| [jeremy-rifkin/cpptrace](https://github.com/jeremy-rifkin/cpptrace) | `cpptrace` | 1,486 | 2026-10-28T06:32:12.179610+00:00 | [`91b6b78e408a8b1c0b7146c9034a03156c082da2`](https://github.com/jeremy-rifkin/cpptrace/tree/91b6b78e408a8b1c0b7146c9034a03156c082da2) |
| [rollbear/lift](https://github.com/rollbear/lift) | `lift` | 203 | 2026-10-28T06:42:53.580017+00:00 | [`4ab6e05e079febdf3c6251cbe926453a2bc2ec49`](https://github.com/rollbear/lift/tree/4ab6e05e079febdf3c6251cbe926453a2bc2ec49) |
| [kainjow/Mustache](https://github.com/kainjow/Mustache) | `mustache` | 408 | 2026-10-28T06:35:18.167949+00:00 | [`3f654942a70c46a775070d7a09ca7acfa3e205b7`](https://github.com/kainjow/Mustache/tree/3f654942a70c46a775070d7a09ca7acfa3e205b7) |
| [pantor/inja](https://github.com/pantor/inja) | `inja` | 2,005 | 2026-10-28T06:35:18.496838+00:00 | [`482473a878407a1f0412de30ccb909ac0411e628`](https://github.com/pantor/inja/tree/482473a878407a1f0412de30ccb909ac0411e628) |

## Concurrency eligibility cleanup, 2026-10-28

The requested product-concurrency/dependency requirement is now applied across
the whole catalog. The [audit ledger](concurrency-policy.md) lists 69 removed repositories
and the supporting implementation or dependency evidence for every retained
archive. Required framework engines and helper dependencies remain. Current
counts are 111 project catalog rows, 123 pinned archives and 170 default PCT
profiles; historical expansion tables above retain their original observations.

## Thirty-nine-repository expansion, 2026-10-28

Fresh public GitHub observations below apply to this batch. Every new tested
project meets the requested 100-star cutoff without an exemption (minimum 104).
Each source archive is pinned and hash-checked independently of popularity.
Munit is a required native engine and is excluded from the 39-project total.
The current catalog has 150 project rows, 163 archives and 209 default PCT
profiles. See the [final validation](catalog.md).

| Repository | Archive | Stars | Observed UTC | Pinned revision | Role |
| --- | --- | ---: | --- | --- | --- |
| [facebook/zstd](https://github.com/facebook/zstd) | `zstd` | 28,114 | 2026-10-28T16:23:35.887161+00:00 | [`49cf51799ea051457f57243527aa2058f999f005`](https://github.com/facebook/zstd/tree/49cf51799ea051457f57243527aa2058f999f005) | Tested project |
| [google/leveldb](https://github.com/google/leveldb) | `leveldb` | 39,511 | 2026-10-28T16:23:34.682084+00:00 | [`bb74ef739973a70ca9f0d90788a1da89b788c0ad`](https://github.com/google/leveldb/tree/bb74ef739973a70ca9f0d90788a1da89b788c0ad) | Tested project |
| [uNetworking/uWebSockets](https://github.com/uNetworking/uWebSockets) | `uwebsockets` | 19,012 | 2026-10-28T16:25:29.829794+00:00 | [`838754e2b2e1cc5b580d737843c15e8eeae426a4`](https://github.com/uNetworking/uWebSockets/tree/838754e2b2e1cc5b580d737843c15e8eeae426a4) | Tested project |
| [eidheim/Simple-Web-Server](https://github.com/eidheim/Simple-Web-Server) | `simple_web_server` | 2,690 | 2026-10-28T16:25:29.711105+00:00 | [`35ebb10782507f887802df64a2b6bfc8b427d81f`](https://github.com/eidheim/Simple-Web-Server/tree/35ebb10782507f887802df64a2b6bfc8b427d81f) | Tested project |
| [eidheim/Simple-WebSocket-Server](https://github.com/eidheim/Simple-WebSocket-Server) | `simple_websocket_server` | 810 | 2026-10-28T16:25:29.626552+00:00 | [`1c4b98e7f22875c7e0280bc8c852c1a1be250a14`](https://github.com/eidheim/Simple-WebSocket-Server/tree/1c4b98e7f22875c7e0280bc8c852c1a1be250a14) | Tested project |
| [boostorg/context](https://github.com/boostorg/context) | `boost_context_upstream` | 371 | 2026-10-28T16:23:30.714722+00:00 | [`dbe0b27303c2a834b87ef67ac07e6a8e22f7ad8e`](https://github.com/boostorg/context/tree/dbe0b27303c2a834b87ef67ac07e6a8e22f7ad8e) | Tested project |
| [chronoxor/CppCommon](https://github.com/chronoxor/CppCommon) | `cppcommon` | 309 | 2026-10-28T16:23:34.729512+00:00 | [`9eba9ba6034a2b408a50fb84593adb8730e5e954`](https://github.com/chronoxor/CppCommon/tree/9eba9ba6034a2b408a50fb84593adb8730e5e954) | Tested project |
| [ReactiveX/RxCpp](https://github.com/ReactiveX/RxCpp) | `rxcpp` | 3,212 | 2026-10-28T16:23:29.184282+00:00 | [`90758767f7299ff94ba7f359944fde479a7aeb92`](https://github.com/ReactiveX/RxCpp/tree/90758767f7299ff94ba7f359944fde479a7aeb92) | Tested project |
| [zaphoyd/websocketpp](https://github.com/zaphoyd/websocketpp) | `websocketpp` | 7,716 | 2026-10-28T16:23:51.150103+00:00 | [`4dfe1be74e684acca19ac1cf96cce0df9eac2a2d`](https://github.com/zaphoyd/websocketpp/tree/4dfe1be74e684acca19ac1cf96cce0df9eac2a2d) | Tested project |
| [boostorg/coroutine2](https://github.com/boostorg/coroutine2) | `boost_coroutine2` | 139 | 2026-10-28T16:23:31.805033+00:00 | [`d7e1c1c4abcf8c1e90097279e485edea0b253a80`](https://github.com/boostorg/coroutine2/tree/d7e1c1c4abcf8c1e90097279e485edea0b253a80) | Tested project |
| [boostorg/log](https://github.com/boostorg/log) | `boost_log` | 212 | 2026-10-28T16:23:32.468537+00:00 | [`3f22dbe131908e6d72c47c9d17b221ddae873bfc`](https://github.com/boostorg/log/tree/3f22dbe131908e6d72c47c9d17b221ddae873bfc) | Tested project |
| [DiligentGraphics/DiligentCore](https://github.com/DiligentGraphics/DiligentCore) | `diligent_core` | 767 | 2026-10-28T16:23:50.824041+00:00 | [`c555e4d26de3f414eaf792fa16c0c24827619b17`](https://github.com/DiligentGraphics/DiligentCore/tree/c555e4d26de3f414eaf792fa16c0c24827619b17) | Tested project |
| [nemequ/portable-snippets](https://github.com/nemequ/portable-snippets) | `portable_snippets` | 776 | 2026-10-28T16:23:42.747638+00:00 | [`84abba93ff3d52c87e08ba81de1cc6615a42b72e`](https://github.com/nemequ/portable-snippets/tree/84abba93ff3d52c87e08ba81de1cc6615a42b72e) | Tested project |
| [sustrik/libdill](https://github.com/sustrik/libdill) | `libdill` | 1,937 | 2026-10-28T16:23:30.679587+00:00 | [`32d0e8b733416208e0412a56490332772bc5c6e1`](https://github.com/sustrik/libdill/tree/32d0e8b733416208e0412a56490332772bc5c6e1) | Tested project |
| [hnes/libaco](https://github.com/hnes/libaco) | `libaco` | 3,702 | 2026-10-28T16:23:30.298054+00:00 | [`d00631a9e143a8711c0a6e7b603a72b1e379b661`](https://github.com/hnes/libaco/tree/d00631a9e143a8711c0a6e7b603a72b1e379b661) | Tested project |
| [tidwall/neco](https://github.com/tidwall/neco) | `neco` | 1,382 | 2026-10-28T16:23:29.233805+00:00 | [`84ed4c4f8bc7d5ea471327e63a0e37272cc9b7cb`](https://github.com/tidwall/neco/tree/84ed4c4f8bc7d5ea471327e63a0e37272cc9b7cb) | Tested project |
| [cginternals/cppfs](https://github.com/cginternals/cppfs) | `cppfs` | 512 | 2026-10-28T16:23:47.388730+00:00 | [`948774623fc39f9380d44728a7e0e92bf5e17863`](https://github.com/cginternals/cppfs/tree/948774623fc39f9380d44728a7e0e92bf5e17863) | Tested project |
| [Naios/idle](https://github.com/Naios/idle) | `idle` | 213 | 2026-10-28T16:23:50.674805+00:00 | [`0948673577001ad729e3111fe476e038e4c342c8`](https://github.com/Naios/idle/tree/0948673577001ad729e3111fe476e038e4c342c8) | Tested project |
| [google/benchmark](https://github.com/google/benchmark) | `google_benchmark` | 10,487 | 2026-10-28T16:23:36.741122+00:00 | [`fbd453799701cdf0fcbdff56dbbb8ab7e6d78534`](https://github.com/google/benchmark/tree/fbd453799701cdf0fcbdff56dbbb8ab7e6d78534) | Tested project |
| [chaiscript/ChaiScript](https://github.com/chaiscript/ChaiScript) | `chaiscript` | 3,133 | 2026-10-28T16:25:30.177533+00:00 | [`f635b51e3f8e95868210edfc66fdbd8e475710f5`](https://github.com/chaiscript/ChaiScript/tree/f635b51e3f8e95868210edfc66fdbd8e475710f5) | Tested project |
| [ninja-build/ninja](https://github.com/ninja-build/ninja) | `ninja_upstream` | 13,325 | 2026-10-28T16:25:31.750416+00:00 | [`3ccb2270e8ef5a84bb31c4651c0df84440f30362`](https://github.com/ninja-build/ninja/tree/3ccb2270e8ef5a84bb31c4651c0df84440f30362) | Tested project |
| [sogou/workflow](https://github.com/sogou/workflow) | `workflow` | 14,424 | 2026-10-28T16:25:40.657846+00:00 | [`0a19fb5a8905d02cf99b1d6c766c0bbf35fda373`](https://github.com/sogou/workflow/tree/0a19fb5a8905d02cf99b1d6c766c0bbf35fda373) | Tested project |
| [emilk/loguru](https://github.com/emilk/loguru) | `loguru` | 1,914 | 2026-10-28T16:23:37.785625+00:00 | [`ba2240d19baedc5a6727383040ff309810f0f825`](https://github.com/emilk/loguru/tree/ba2240d19baedc5a6727383040ff309810f0f825) | Tested project |
| [DNedic/lfbb](https://github.com/DNedic/lfbb) | `lfbb` | 122 | 2026-10-28T17:01:54.066507+00:00 | [`4a703deec55d40da026ce3517742fe69788537b5`](https://github.com/DNedic/lfbb/tree/4a703deec55d40da026ce3517742fe69788537b5) | Tested project |
| [Tastyep/TaskManager](https://github.com/Tastyep/TaskManager) | `taskmanager` | 108 | 2026-10-28T17:01:52.805169+00:00 | [`df7e9b089b87f102f19b7530d71f59b987c68431`](https://github.com/Tastyep/TaskManager/tree/df7e9b089b87f102f19b7530d71f59b987c68431) | Tested project |
| [ConorWilliams/ConcurrentDeque](https://github.com/ConorWilliams/ConcurrentDeque) | `riften_deque` | 167 | 2026-10-28T17:01:55.041682+00:00 | [`1552c895c60b2ca8986abd3f3e4fd38847687d25`](https://github.com/ConorWilliams/ConcurrentDeque/tree/1552c895c60b2ca8986abd3f3e4fd38847687d25) | Tested project |
| [hosseinmoein/Leopard](https://github.com/hosseinmoein/Leopard) | `leopard` | 104 | 2026-10-28T17:01:53.347635+00:00 | [`c7b42a4431e9cae7314e0512b1f64cd537e338d0`](https://github.com/hosseinmoein/Leopard/tree/c7b42a4431e9cae7314e0512b1f64cd537e338d0) | Tested project |
| [attractivechaos/klib](https://github.com/attractivechaos/klib) | `klib` | 4,738 | 2026-10-28T16:23:57.195692+00:00 | [`97a0fcb790b43b9e5da8994f4671021fec036f19`](https://github.com/attractivechaos/klib/tree/97a0fcb790b43b9e5da8994f4671021fec036f19) | Tested project |
| [skypjack/uvw](https://github.com/skypjack/uvw) | `uvw` | 2,057 | 2026-10-28T16:23:34.242611+00:00 | [`bf9c298ea6598e78913c6cd186211412ddac04d6`](https://github.com/skypjack/uvw/tree/bf9c298ea6598e78913c6cd186211412ddac04d6) | Tested project |
| [bloomberg/quantum](https://github.com/bloomberg/quantum) | `quantum` | 642 | 2026-10-28T17:01:57.053844+00:00 | [`378705317553aeeeb7839d48f81fc83e9c6f3bf4`](https://github.com/bloomberg/quantum/tree/378705317553aeeeb7839d48f81fc83e9c6f3bf4) | Tested project |
| [apache/brpc](https://github.com/apache/brpc) | `brpc` | 17,637 | 2026-10-28T17:00:11.439216+00:00 | [`07bcdad23a358a1370d9e6d3b28033e110c30bbe`](https://github.com/apache/brpc/tree/07bcdad23a358a1370d9e6d3b28033e110c30bbe) | Tested project |
| [SFML/SFML](https://github.com/SFML/SFML) | `sfml` | 12,088 | 2026-10-28T16:23:44.040810+00:00 | [`20692a5c5de9a320ff12f81068ee35ee26af6e49`](https://github.com/SFML/SFML/tree/20692a5c5de9a320ff12f81068ee35ee26af6e49) | Tested project |
| [CrowCpp/Crow](https://github.com/CrowCpp/Crow) | `crow` | 5,018 | 2026-10-28T16:25:30.068492+00:00 | [`618a37246de8348d6a27c9645d13ae416f5cef2a`](https://github.com/CrowCpp/Crow/tree/618a37246de8348d6a27c9645d13ae416f5cef2a) | Tested project |
| [jlblancoc/nanoflann](https://github.com/jlblancoc/nanoflann) | `nanoflann` | 2,700 | 2026-10-28T17:00:07.322941+00:00 | [`745848938673254ac6494582c63ee43de4d1d22b`](https://github.com/jlblancoc/nanoflann/tree/745848938673254ac6494582c63ee43de4d1d22b) | Tested project |
| [agency-library/agency](https://github.com/agency-library/agency) | `agency` | 155 | 2026-10-28T17:01:59.538569+00:00 | [`d4814704501f377d0cda2f4cf92982c85311d461`](https://github.com/agency-library/agency/tree/d4814704501f377d0cda2f4cf92982c85311d461) | Tested project |
| [sustrik/libmill](https://github.com/sustrik/libmill) | `libmill` | 3,179 | 2026-10-28T16:23:30.308776+00:00 | [`e8937e624757663f5379018cae3f2b3e916afb6c`](https://github.com/sustrik/libmill/tree/e8937e624757663f5379018cae3f2b3e916afb6c) | Tested project |
| [apache/thrift](https://github.com/apache/thrift) | `apache_thrift` | 10,963 | 2026-10-28T17:00:07.251724+00:00 | [`e69f8c08fa1581c41f7543a87938a98c2aca2206`](https://github.com/apache/thrift/tree/e69f8c08fa1581c41f7543a87938a98c2aca2206) | Tested project |
| [bdwgc/libatomic_ops](https://github.com/bdwgc/libatomic_ops) | `libatomic_ops` | 455 | 2026-10-28T16:23:28.890393+00:00 | [`c7901207f871e80c973bfeae71f04f7b59c69636`](https://github.com/bdwgc/libatomic_ops/tree/c7901207f871e80c973bfeae71f04f7b59c69636) | Tested project |
| [greensky00/skiplist](https://github.com/greensky00/skiplist) | `greensky_skiplist` | 152 | 2026-10-28T17:01:59.177012+00:00 | [`7f44208038857002b83223aeda0321f0f464da6e`](https://github.com/greensky00/skiplist/tree/7f44208038857002b83223aeda0321f0f464da6e) | Tested project |
| [nemequ/munit](https://github.com/nemequ/munit) | `munit` | 742 | 2026-10-28T16:37:25.193129+00:00 | [`fbbdf1467eb0d04a6ee465def2e529e4c87f2118`](https://github.com/nemequ/munit/tree/fbbdf1467eb0d04a6ee465def2e529e4c87f2118) | Native engine dependency |

## Twenty-five more repositories (2026-10-29)

All 25 tested projects meet the requested cutoff of at least 100 GitHub stars;
the minimum is 118. These exact public API/page observations were collected on
2026-10-28 UTC. They are selection observations, not build-time dependencies.
No Boost exemption is used for this batch. Product source witnesses are in
[concurrency policy](concurrency-policy.md). All pins and SHA-256 values are in MODULE.bazel.

| Repository | Archive | Stars | Observed UTC | Pinned commit | Role |
| --- | --- | ---: | --- | --- | --- |
| [gperftools/gperftools](https://github.com/gperftools/gperftools) | `gperftools` | 8,986 | 2026-10-28T18:04:11.343390+00:00 | [`87bb04e13d35c622328e6c36d27f46bdab06f705`](https://github.com/gperftools/gperftools/tree/87bb04e13d35c622328e6c36d27f46bdab06f705) | Tested project |
| [rttrorg/rttr](https://github.com/rttrorg/rttr) | `rttr` | 3,487 | 2026-10-28T18:04:27.164421+00:00 | [`7edbd580cfad509a3253c733e70144e36f02ecd4`](https://github.com/rttrorg/rttr/tree/7edbd580cfad509a3253c733e70144e36f02ecd4) | Tested project |
| [redboltz/mqtt_cpp](https://github.com/redboltz/mqtt_cpp) | `mqtt_cpp` | 485 | 2026-10-28T18:04:16.220491+00:00 | [`282b0aac345793f785cfc37abced6ec019cebe1c`](https://github.com/redboltz/mqtt_cpp/tree/282b0aac345793f785cfc37abced6ec019cebe1c) | Tested project |
| [QBDI/QBDI](https://github.com/QBDI/QBDI) | `qbdi` | 1,832 | 2026-10-28T18:04:27.558339+00:00 | [`3318580550215a0c7a64e9c2476e02eb5fc55f14`](https://github.com/QBDI/QBDI/tree/3318580550215a0c7a64e9c2476e02eb5fc55f14) | Tested project |
| [facil-io/cstl](https://github.com/facil-io/cstl) | `cstl` | 134 | 2026-10-28T18:04:15.187088+00:00 | [`f1ac61b2f1697030736cca5ec65fedd8b1068620`](https://github.com/facil-io/cstl/tree/f1ac61b2f1697030736cca5ec65fedd8b1068620) | Tested project |
| [bloomberg/bde](https://github.com/bloomberg/bde) | `bde` | 1,852 | 2026-10-28T18:04:10.180456+00:00 | [`a4465cdbe7417a3edb4d036542e8622b68a12b05`](https://github.com/bloomberg/bde/tree/a4465cdbe7417a3edb4d036542e8622b68a12b05) | Tested project |
| [ned14/quickcpplib](https://github.com/ned14/quickcpplib) | `quickcpplib` | 204 | 2026-10-28T18:04:07.891388+00:00 | [`15063607c24a5a6cb3bf4fa2770b57bb64e0a840`](https://github.com/ned14/quickcpplib/tree/15063607c24a5a6cb3bf4fa2770b57bb64e0a840) | Tested project |
| [ned14/outcome](https://github.com/ned14/outcome) | `outcome` | 803 | 2026-10-28T18:04:08.533327+00:00 | [`32f203695dea0073722699890d8f3faca58ff9bb`](https://github.com/ned14/outcome/tree/32f203695dea0073722699890d8f3faca58ff9bb) | Tested project |
| [microsoft/snmalloc](https://github.com/microsoft/snmalloc) | `snmalloc` | 1,982 | 2026-10-28T18:12:16.632844+00:00 | [`429346094239a08cc08e8ae1306fcab052fa8cf7`](https://github.com/microsoft/snmalloc/tree/429346094239a08cc08e8ae1306fcab052fa8cf7) | Tested project |
| [pistacheio/pistache](https://github.com/pistacheio/pistache) | `pistache` | 3,467 | 2026-10-28T18:04:12.456189+00:00 | [`a7b0dc9ec01b96b95bde55331d83e27a9bf800b9`](https://github.com/pistacheio/pistache/tree/a7b0dc9ec01b96b95bde55331d83e27a9bf800b9) | Tested project |
| [boostorg/process](https://github.com/boostorg/process) | `boost_process` | 146 | 2026-10-28T18:04:07.438408+00:00 | [`3db86ac69f509e2735d4c3fa9f687a3686d7a373`](https://github.com/boostorg/process/tree/3db86ac69f509e2735d4c3fa9f687a3686d7a373) | Tested project |
| [xiph/flac](https://github.com/xiph/flac) | `flac` | 2,460 | 2026-10-28T18:04:15.079424+00:00 | [`e94ff9f68b8e7dbd3e9f8b1ac18a8eca1914f181`](https://github.com/xiph/flac/tree/e94ff9f68b8e7dbd3e9f8b1ac18a8eca1914f181) | Tested project |
| [scylladb/seastar](https://github.com/scylladb/seastar) | `seastar` | 9,406 | 2026-10-28T18:12:16.176901+00:00 | [`0f51d560d97ebceba7084ae28e94c9fb4ba4fb81`](https://github.com/scylladb/seastar/tree/0f51d560d97ebceba7084ae28e94c9fb4ba4fb81) | Tested project |
| [zeromq/libzmq](https://github.com/zeromq/libzmq) | `libzmq` | 11,034 | 2026-10-28T18:04:15.392215+00:00 | [`46493370217ac135246617fa2f6ac819d8b61bfc`](https://github.com/zeromq/libzmq/tree/46493370217ac135246617fa2f6ac819d8b61bfc) | Tested project |
| [ithewei/libhv](https://github.com/ithewei/libhv) | `libhv` | 7,569 | 2026-10-28T18:04:20.641759+00:00 | [`060a4b6c0cf8ae252741d0a58976376eac02e8c5`](https://github.com/ithewei/libhv/tree/060a4b6c0cf8ae252741d0a58976376eac02e8c5) | Tested project |
| [romange/helio](https://github.com/romange/helio) | `helio` | 556 | 2026-10-28T18:12:15.842346+00:00 | [`961a34da652ef91ec5ced9c43b70af24473d5478`](https://github.com/romange/helio/tree/961a34da652ef91ec5ced9c43b70af24473d5478) | Tested project |
| [h2o/h2o](https://github.com/h2o/h2o) | `h2o` | 11,559 | 2026-10-28T18:04:17.926850+00:00 | [`8c137fa1da5bb335335483a51cf17efd8af6ac5a`](https://github.com/h2o/h2o/tree/8c137fa1da5bb335335483a51cf17efd8af6ac5a) | Tested project |
| [ConorWilliams/Threadpool](https://github.com/ConorWilliams/Threadpool) | `thiefpool` | 118 | 2026-10-28T18:04:21.420524+00:00 | [`a757265d75c189ad0fd0e429c166efb6281f2770`](https://github.com/ConorWilliams/Threadpool/tree/a757265d75c189ad0fd0e429c166efb6281f2770) | Tested project |
| [google/tcmalloc](https://github.com/google/tcmalloc) | `tcmalloc` | 5,395 | 2026-10-28T18:04:12.869181+00:00 | [`56203b7187253d11075d04fdeaacf1c18e157f42`](https://github.com/google/tcmalloc/tree/56203b7187253d11075d04fdeaacf1c18e157f42) | Tested project |
| [facebook/rocksdb](https://github.com/facebook/rocksdb) | `rocksdb` | 32,233 | 2026-10-28T18:12:19.192578+00:00 | [`4c38c45ac10a73ff933b20610925da828e52c8ae`](https://github.com/facebook/rocksdb/tree/4c38c45ac10a73ff933b20610925da828e52c8ae) | Tested project |
| [drogonframework/drogon](https://github.com/drogonframework/drogon) | `drogon` | 14,376 | 2026-10-28T18:04:13.027724+00:00 | [`360980c9cd7205b94a0728a10eaa8cff19656977`](https://github.com/drogonframework/drogon/tree/360980c9cd7205b94a0728a10eaa8cff19656977) | Tested project |
| [owent/libcopp](https://github.com/owent/libcopp) | `libcopp` | 865 | 2026-10-28T18:04:20.623477+00:00 | [`5415988b5be0c13369d05c0ad2d8cf5e6ce66255`](https://github.com/owent/libcopp/tree/5415988b5be0c13369d05c0ad2d8cf5e6ce66255) | Tested project |
| [protocolbuffers/protobuf](https://github.com/protocolbuffers/protobuf) | `protobuf` | 72,137 | 2026-10-28T18:12:19.395386+00:00 | [`f0dc78d7e6e331b8c6bb2d5283e06aa26883ca7c`](https://github.com/protocolbuffers/protobuf/tree/f0dc78d7e6e331b8c6bb2d5283e06aa26883ca7c) | Tested project |
| [libevent/libevent](https://github.com/libevent/libevent) | `libevent` | 11,983 | 2026-10-28T18:04:14.556004+00:00 | [`d82464a277d0f42703702c4dfd9af6af38595a83`](https://github.com/libevent/libevent/tree/d82464a277d0f42703702c4dfd9af6af38595a83) | Tested project |
| [oatpp/oatpp](https://github.com/oatpp/oatpp) | `oatpp` | 8,661 | 2026-10-28T18:04:12.709686+00:00 | [`f83d648fd82dc222ef88aabbafb68efbd7d7bf50`](https://github.com/oatpp/oatpp/tree/f83d648fd82dc222ef88aabbafb68efbd7d7bf50) | Tested project |
| [ConorWilliams/ConcurrentDeque](https://github.com/ConorWilliams/ConcurrentDeque) | `thiefpool_deque` | Already observed for retained `riften_deque`; not counted again | Required release pin resolved 2026-10-28 UTC | [`41884b536a53166775fd20918aba4fa066983815`](https://github.com/ConorWilliams/ConcurrentDeque/tree/41884b536a53166775fd20918aba4fa066983815) | Thiefpool requires v1.1.0 |

## Twenty-five additional repositories (third expansion, 2026-10-29)

All 25 projects meet the requested minimum of 100 GitHub stars (minimum 116).
Exact public API/page observations were collected on 2026-10-28 UTC. No Boost
exemption is used. Required native helpers are separate from tested projects,
including Nadir and the nghttp2 Munit fork below the project cutoff.

| Repository | Archive | Stars | Observed UTC | Full pinned commit | Role |
| --- | --- | ---: | --- | --- | --- |
| [eclipse-paho/paho.mqtt.cpp](https://github.com/eclipse-paho/paho.mqtt.cpp) | `paho_cpp` | 1336 | 2026-10-28T23:10:04.522889+00:00 | `561db58ddc4b2f9fdf652cd072a87bba0e274923` | tested project |
| [eclipse-paho/paho.mqtt.c](https://github.com/eclipse-paho/paho.mqtt.c) | `paho_c` | 2384 | 2026-10-28T23:10:04.983878+00:00 | `4a939ddb01eea581a32fd6f0adcfee51b91d2601` | tested project |
| [cesanta/mongoose](https://github.com/cesanta/mongoose) | `mongoose` | 13117 | 2026-10-28T23:10:01.361692+00:00 | `b766c656158aded41bc16fae43c45d513fca0a3d` | tested project |
| [google/glog](https://github.com/google/glog) | `glog` | 7378 | 2026-10-28T23:09:52.571960+00:00 | `53d58e4531c7c90f71ddab503d915e027432447a` | tested project |
| [gflags/gflags](https://github.com/gflags/gflags) | `gflags` | 3033 | 2026-10-28T23:09:52.554661+00:00 | `bdda022e7c34ab865c96fc933604b4b3e617d74d` | tested project |
| [cisco/openh264](https://github.com/cisco/openh264) | `openh264` | 6163 | 2026-10-28T23:10:18.391177+00:00 | `1bca62311e447fd9c39fc93de2c4b96cd5ce971c` | tested project |
| [FFmpeg/FFmpeg](https://github.com/FFmpeg/FFmpeg) | `ffmpeg` | 65979 | 2026-10-28T23:10:19.511049+00:00 | `0ea6606418c4602a9de5d43657b7b2f56b0f9681` | tested project |
| [google/highwayhash](https://github.com/google/highwayhash) | `highwayhash` | 1603 | 2026-10-28T23:10:24.978443+00:00 | `f8381f3331d9c56a9792f9b4a35f61c41108c39e` | tested project |
| [urcu/userspace-rcu](https://github.com/urcu/userspace-rcu) | `urcu` | 745 | 2026-10-28T23:14:26.103734+00:00 | `645fdc9b720606440a3b1ed74ad394e8eaad796b` | tested project |
| [mjansson/rpmalloc](https://github.com/mjansson/rpmalloc) | `rpmalloc` | 2530 | 2026-10-28T23:10:19.832418+00:00 | `b8455bb84368ea58cc163c62e12b8fa8c4112e8b` | tested project |
| [KDAB/KDBindings](https://github.com/KDAB/KDBindings) | `kdbindings` | 336 | 2026-10-28T23:14:27.811085+00:00 | `4b76386c2f5f3a3e288e4a78157ad0180117643c` | tested project |
| [Cylix/cpp_redis](https://github.com/Cylix/cpp_redis) | `cpp_redis` | 1257 | 2026-10-28T23:10:40.140608+00:00 | `de0e2665ab2fb058f8dd378aac2462ddc053e119` | tested project |
| [pocoproject/poco](https://github.com/pocoproject/poco) | `poco` | 9489 | 2026-10-28T23:14:31.593225+00:00 | `b6147eed0e69c92fdf8764eab2c197afa5296c53` | tested project |
| [Mbed-TLS/mbedtls](https://github.com/Mbed-TLS/mbedtls) | `mbedtls` | 7035 | 2026-10-28T23:10:02.969926+00:00 | `22098d41c6620ce07cf8a0134d37302355e1e5ef` | tested project |
| [Alairion/not-enough-standards](https://github.com/Alairion/not-enough-standards) | `not_enough_standards` | 233 | 2026-10-28T23:09:54.507425+00:00 | `9013a68ab88ded4b2ad07b594b5e5cb4d40c685c` | tested project |
| [DanEngelbrecht/bikeshed](https://github.com/DanEngelbrecht/bikeshed) | `bikeshed` | 116 | 2026-10-28T23:09:53.990705+00:00 | `99237939acb93f71c0c02cfcb39ef88883659e39` | tested project |
| [PlatformLab/NanoLog](https://github.com/PlatformLab/NanoLog) | `nanolog_stanford` | 3399 | 2026-10-28T23:26:24.003117+00:00 | `2a94d70f9d1db4da416053b1b926387fa068a59b` | tested project |
| [davisking/dlib](https://github.com/davisking/dlib) | `dlib` | 14466 | 2026-10-28T23:14:30.539130+00:00 | `9dfc591c950a45f7cdc399b961473927da4e892f` | tested project |
| [libplctag/libplctag](https://github.com/libplctag/libplctag) | `libplctag` | 904 | 2026-10-28T23:10:01.293427+00:00 | `7712ed7f1ee05ba0ebfca641b3f5c43da52a66ed` | tested project |
| [redis/hiredis](https://github.com/redis/hiredis) | `hiredis` | 6689 | 2026-10-28T23:30:24.631295+00:00 | `5bb7f030f6631b243438cf0fdd3be84352b905bb` | tested project |
| [grpc/grpc](https://github.com/grpc/grpc) | `grpc` | 45402 | 2026-10-28T23:30:27.860740+00:00 | `32a21d399e1351de5ea34059233ef8f5cb3e7261` | tested project |
| [nghttp2/nghttp2](https://github.com/nghttp2/nghttp2) | `nghttp2` | 5071 | 2026-10-28T23:10:03.029964+00:00 | `d76b8331d16200df3d969d94438a96495ffbe42b` | tested project |
| [redis/redis](https://github.com/redis/redis) | `redis` | 77152 | 2026-10-28T23:30:26.009649+00:00 | `a76a3689a0706dcec7955051e09bdba8dc7cefd8` | tested project |
| [log4cplus/log4cplus](https://github.com/log4cplus/log4cplus) | `log4cplus` | 1724 | 2026-10-28T23:09:52.851383+00:00 | `1747e1617bfc57c47ffb684e8b0598f54eb949bc` | tested project |
| [civetweb/civetweb](https://github.com/civetweb/civetweb) | `civetweb` | 3475 | 2026-10-28T23:09:54.771090+00:00 | `d7ba35bbb649209c66e582d5a0244ba988a15159` | tested project |
| [DanEngelbrecht/nadir](https://github.com/DanEngelbrecht/nadir) | `nadir` | 1 | 2026-10-28T23:24:32.495826+00:00 | `ba2231f86580f50d6ca797efbf5caef46c62b51b` | required native helper only |
| [ngtcp2/munit](https://github.com/ngtcp2/munit) | `ng_munit` | 6 | 2026-10-28T23:24:31.394901+00:00 | `ad886b646ec31de46566c3748f3ac301d9776e15` | required native helper only |
| [libcheck/check](https://github.com/libcheck/check) | `check_engine` | 1173 | 2026-10-28T23:34:20.403282+00:00 | `35d9cc011faa0545bf56d5062ae90bbc2688eba7` | required native helper only |

These counts are selection observations; builds use pinned archives and hashes.
[Product witnesses](concurrency-policy.md#twenty-five-additional-repositories-third-expansion-2026-10-29) and
[validation boundaries](catalog.md) separate eligibility from
threaded coverage. 25/25 Docker native controls and 25/25 PCT profiles pass at seeds 1729/1730: 76 freshly executed seeded shard actions, 290 JUnit invocations and 290 exploration rounds. All 228 artifact digests/lengths, 107 compiled-source hashes and 25 adapter checks pass. All 265 prior test labels preserve their execution attributes.


## Threaded FFmpeg and Redis audit (2026-10-29)

Pinned revisions, archive hashes, popularity observations and catalog eligibility
are unchanged. Four FFmpeg workloads have source and native worker-creation
proofs. Single-threaded FATE cases and Redis's 26 internal C groups are excluded
from default execution; the earlier UUID/CRC64 smoke profiles are now manual.
[The coverage audit](ffmpeg-redis.md) records the exact selection,
original workload bounds, instrumentation contract and remaining server/fixture
integration boundaries. No full-catalog run is claimed.
