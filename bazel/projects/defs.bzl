"""Generated project index; edit integrations in projects/<name>/."""

load("//projects/abseil:defs.bzl", abseil_targets = "project_targets")
load("//projects/agency:defs.bzl", agency_targets = "project_targets")
load("//projects/apache_thrift:defs.bzl", apache_thrift_targets = "project_targets")
load("//projects/asio:defs.bzl", asio_targets = "project_targets")
load("//projects/async_simple:defs.bzl", async_simple_targets = "project_targets")
load("//projects/asyncpp:defs.bzl", asyncpp_targets = "project_targets")
load("//projects/asynqro:defs.bzl", asynqro_targets = "project_targets")
load("//projects/atomic_queue:defs.bzl", atomic_queue_targets = "project_targets")
load("//projects/bde:defs.bzl", bde_targets = "project_targets")
load("//projects/bikeshed:defs.bzl", bikeshed_targets = "project_targets")
load("//projects/binlog:defs.bzl", binlog_targets = "project_targets")
load("//projects/boost_asio:defs.bzl", boost_asio_targets = "project_targets")
load("//projects/boost_atomic:defs.bzl", boost_atomic_targets = "project_targets")
load("//projects/boost_beast:defs.bzl", boost_beast_targets = "project_targets")
load("//projects/boost_container:defs.bzl", boost_container_targets = "project_targets")
load("//projects/boost_context_upstream:defs.bzl", boost_context_upstream_targets = "project_targets")
load("//projects/boost_coroutine2:defs.bzl", boost_coroutine2_targets = "project_targets")
load("//projects/boost_fiber:defs.bzl", boost_fiber_targets = "project_targets")
load("//projects/boost_filesystem:defs.bzl", boost_filesystem_targets = "project_targets")
load("//projects/boost_flyweight:defs.bzl", boost_flyweight_targets = "project_targets")
load("//projects/boost_geometry:defs.bzl", boost_geometry_targets = "project_targets")
load("//projects/boost_interprocess:defs.bzl", boost_interprocess_targets = "project_targets")
load("//projects/boost_json:defs.bzl", boost_json_targets = "project_targets")
load("//projects/boost_leaf:defs.bzl", boost_leaf_targets = "project_targets")
load("//projects/boost_lockfree:defs.bzl", boost_lockfree_targets = "project_targets")
load("//projects/boost_log:defs.bzl", boost_log_targets = "project_targets")
load("//projects/boost_math:defs.bzl", boost_math_targets = "project_targets")
load("//projects/boost_multiprecision:defs.bzl", boost_multiprecision_targets = "project_targets")
load("//projects/boost_pool:defs.bzl", boost_pool_targets = "project_targets")
load("//projects/boost_process:defs.bzl", boost_process_targets = "project_targets")
load("//projects/boost_regex:defs.bzl", boost_regex_targets = "project_targets")
load("//projects/boost_serialization:defs.bzl", boost_serialization_targets = "project_targets")
load("//projects/boost_signals2:defs.bzl", boost_signals2_targets = "project_targets")
load("//projects/boost_smart_ptr:defs.bzl", boost_smart_ptr_targets = "project_targets")
load("//projects/boost_sml:defs.bzl", boost_sml_targets = "project_targets")
load("//projects/boost_spirit:defs.bzl", boost_spirit_targets = "project_targets")
load("//projects/boost_stacktrace:defs.bzl", boost_stacktrace_targets = "project_targets")
load("//projects/boost_sync:defs.bzl", boost_sync_targets = "project_targets")
load("//projects/boost_thread:defs.bzl", boost_thread_targets = "project_targets")
load("//projects/boost_unordered:defs.bzl", boost_unordered_targets = "project_targets")
load("//projects/boost_url:defs.bzl", boost_url_targets = "project_targets")
load("//projects/boost_uuid:defs.bzl", boost_uuid_targets = "project_targets")
load("//projects/brpc:defs.bzl", brpc_targets = "project_targets")
load("//projects/caches:defs.bzl", caches_targets = "project_targets")
load("//projects/cereal:defs.bzl", cereal_targets = "project_targets")
load("//projects/chaiscript:defs.bzl", chaiscript_targets = "project_targets")
load("//projects/civetweb:defs.bzl", civetweb_targets = "project_targets")
load("//projects/concurrencpp:defs.bzl", concurrencpp_targets = "project_targets")
load("//projects/concurrency_kit:defs.bzl", concurrency_kit_targets = "project_targets")
load("//projects/concurrentqueue:defs.bzl", concurrentqueue_targets = "project_targets")
load("//projects/continuable:defs.bzl", continuable_targets = "project_targets")
load("//projects/corral:defs.bzl", corral_targets = "project_targets")
load("//projects/cpp_httplib:defs.bzl", cpp_httplib_targets = "project_targets")
load("//projects/cpp_peglib:defs.bzl", cpp_peglib_targets = "project_targets")
load("//projects/cpp_redis:defs.bzl", cpp_redis_targets = "project_targets")
load("//projects/cppcommon:defs.bzl", cppcommon_targets = "project_targets")
load("//projects/cppcoro:defs.bzl", cppcoro_targets = "project_targets")
load("//projects/cppfs:defs.bzl", cppfs_targets = "project_targets")
load("//projects/cpptrace:defs.bzl", cpptrace_targets = "project_targets")
load("//projects/cpr:defs.bzl", cpr_targets = "project_targets")
load("//projects/crow:defs.bzl", crow_targets = "project_targets")
load("//projects/cstl:defs.bzl", cstl_targets = "project_targets")
load("//projects/csv_parser:defs.bzl", csv_parser_targets = "project_targets")
load("//projects/diligent_core:defs.bzl", diligent_core_targets = "project_targets")
load("//projects/dispenso:defs.bzl", dispenso_targets = "project_targets")
load("//projects/dlib:defs.bzl", dlib_targets = "project_targets")
load("//projects/dmlc_core:defs.bzl", dmlc_core_targets = "project_targets")
load("//projects/dnedic_lockfree:defs.bzl", dnedic_lockfree_targets = "project_targets")
load("//projects/dp_thread_pool:defs.bzl", dp_thread_pool_targets = "project_targets")
load("//projects/drogon:defs.bzl", drogon_targets = "project_targets")
load("//projects/easyloggingpp:defs.bzl", easyloggingpp_targets = "project_targets")
load("//projects/entt:defs.bzl", entt_targets = "project_targets")
load("//projects/es_mpmc_queue:defs.bzl", es_mpmc_queue_targets = "project_targets")
load("//projects/eventpp:defs.bzl", eventpp_targets = "project_targets")
load("//projects/ffmpeg:defs.bzl", ffmpeg_targets = "project_targets")
load("//projects/flac:defs.bzl", flac_targets = "project_targets")
load("//projects/fmt:defs.bzl", fmt_targets = "project_targets")
load("//projects/folly:defs.bzl", folly_targets = "project_targets")
load("//projects/foonathan_memory:defs.bzl", foonathan_memory_targets = "project_targets")
load("//projects/g3log:defs.bzl", g3log_targets = "project_targets")
load("//projects/gflags:defs.bzl", gflags_targets = "project_targets")
load("//projects/glog:defs.bzl", glog_targets = "project_targets")
load("//projects/google_benchmark:defs.bzl", google_benchmark_targets = "project_targets")
load("//projects/googletest:defs.bzl", googletest_targets = "project_targets")
load("//projects/gperftools:defs.bzl", gperftools_targets = "project_targets")
load("//projects/greensky_skiplist:defs.bzl", greensky_skiplist_targets = "project_targets")
load("//projects/grpc:defs.bzl", grpc_targets = "project_targets")
load("//projects/gtl:defs.bzl", gtl_targets = "project_targets")
load("//projects/h2o:defs.bzl", h2o_targets = "project_targets")
load("//projects/helio:defs.bzl", helio_targets = "project_targets")
load("//projects/highway:defs.bzl", highway_targets = "project_targets")
load("//projects/highwayhash:defs.bzl", highwayhash_targets = "project_targets")
load("//projects/hiredis:defs.bzl", hiredis_targets = "project_targets")
load("//projects/idle:defs.bzl", idle_targets = "project_targets")
load("//projects/inkooboo_thread_pool:defs.bzl", inkooboo_thread_pool_targets = "project_targets")
load("//projects/jthread:defs.bzl", jthread_targets = "project_targets")
load("//projects/kdbindings:defs.bzl", kdbindings_targets = "project_targets")
load("//projects/klib:defs.bzl", klib_targets = "project_targets")
load("//projects/l4:defs.bzl", l4_targets = "project_targets")
load("//projects/leopard:defs.bzl", leopard_targets = "project_targets")
load("//projects/leveldb:defs.bzl", leveldb_targets = "project_targets")
load("//projects/lfbb:defs.bzl", lfbb_targets = "project_targets")
load("//projects/libaco:defs.bzl", libaco_targets = "project_targets")
load("//projects/libatomic_ops:defs.bzl", libatomic_ops_targets = "project_targets")
load("//projects/libcds:defs.bzl", libcds_targets = "project_targets")
load("//projects/libcopp:defs.bzl", libcopp_targets = "project_targets")
load("//projects/libcoro:defs.bzl", libcoro_targets = "project_targets")
load("//projects/libcuckoo:defs.bzl", libcuckoo_targets = "project_targets")
load("//projects/libdill:defs.bzl", libdill_targets = "project_targets")
load("//projects/libevent:defs.bzl", libevent_targets = "project_targets")
load("//projects/libfork:defs.bzl", libfork_targets = "project_targets")
load("//projects/libguarded:defs.bzl", libguarded_targets = "project_targets")
load("//projects/libhv:defs.bzl", libhv_targets = "project_targets")
load("//projects/libmill:defs.bzl", libmill_targets = "project_targets")
load("//projects/libplctag:defs.bzl", libplctag_targets = "project_targets")
load("//projects/libunifex:defs.bzl", libunifex_targets = "project_targets")
load("//projects/libuv:defs.bzl", libuv_targets = "project_targets")
load("//projects/libzmq:defs.bzl", libzmq_targets = "project_targets")
load("//projects/log4cplus:defs.bzl", log4cplus_targets = "project_targets")
load("//projects/loguru:defs.bzl", loguru_targets = "project_targets")
load("//projects/lz4:defs.bzl", lz4_targets = "project_targets")
load("//projects/marl:defs.bzl", marl_targets = "project_targets")
load("//projects/mbedtls:defs.bzl", mbedtls_targets = "project_targets")
load("//projects/mbrossard_threadpool:defs.bzl", mbrossard_threadpool_targets = "project_targets")
load("//projects/mimalloc:defs.bzl", mimalloc_targets = "project_targets")
load("//projects/mongoose:defs.bzl", mongoose_targets = "project_targets")
load("//projects/mpmcqueue:defs.bzl", mpmcqueue_targets = "project_targets")
load("//projects/mqtt_cpp:defs.bzl", mqtt_cpp_targets = "project_targets")
load("//projects/muduo:defs.bzl", muduo_targets = "project_targets")
load("//projects/nanoflann:defs.bzl", nanoflann_targets = "project_targets")
load("//projects/nanolog_stanford:defs.bzl", nanolog_stanford_targets = "project_targets")
load("//projects/neco:defs.bzl", neco_targets = "project_targets")
load("//projects/nghttp2:defs.bzl", nghttp2_targets = "project_targets")
load("//projects/ninja_upstream:defs.bzl", ninja_upstream_targets = "project_targets")
load("//projects/nlohmann_json:defs.bzl", nlohmann_json_targets = "project_targets")
load("//projects/not_enough_standards:defs.bzl", not_enough_standards_targets = "project_targets")
load("//projects/oatpp:defs.bzl", oatpp_targets = "project_targets")
load("//projects/onetbb:defs.bzl", onetbb_targets = "project_targets")
load("//projects/openh264:defs.bzl", openh264_targets = "project_targets")
load("//projects/outcome:defs.bzl", outcome_targets = "project_targets")
load("//projects/paho_c:defs.bzl", paho_c_targets = "project_targets")
load("//projects/paho_cpp:defs.bzl", paho_cpp_targets = "project_targets")
load("//projects/parallel_hashmap:defs.bzl", parallel_hashmap_targets = "project_targets")
load("//projects/pistache:defs.bzl", pistache_targets = "project_targets")
load("//projects/plog:defs.bzl", plog_targets = "project_targets")
load("//projects/poco:defs.bzl", poco_targets = "project_targets")
load("//projects/portable_snippets:defs.bzl", portable_snippets_targets = "project_targets")
load("//projects/protobuf:defs.bzl", protobuf_targets = "project_targets")
load("//projects/pthreadpool:defs.bzl", pthreadpool_targets = "project_targets")
load("//projects/qbdi:defs.bzl", qbdi_targets = "project_targets")
load("//projects/quantum:defs.bzl", quantum_targets = "project_targets")
load("//projects/quickcpplib:defs.bzl", quickcpplib_targets = "project_targets")
load("//projects/quill:defs.bzl", quill_targets = "project_targets")
load("//projects/range_v3:defs.bzl", range_v3_targets = "project_targets")
load("//projects/rapidcheck:defs.bzl", rapidcheck_targets = "project_targets")
load("//projects/rapidjson:defs.bzl", rapidjson_targets = "project_targets")
load("//projects/re2:defs.bzl", re2_targets = "project_targets")
load("//projects/readerwriterqueue:defs.bzl", readerwriterqueue_targets = "project_targets")
load("//projects/redis:defs.bzl", redis_targets = "project_targets")
load("//projects/riften_deque:defs.bzl", riften_deque_targets = "project_targets")
load("//projects/rocksdb:defs.bzl", rocksdb_targets = "project_targets")
load("//projects/rpclib:defs.bzl", rpclib_targets = "project_targets")
load("//projects/rpmalloc:defs.bzl", rpmalloc_targets = "project_targets")
load("//projects/rttr:defs.bzl", rttr_targets = "project_targets")
load("//projects/rxcpp:defs.bzl", rxcpp_targets = "project_targets")
load("//projects/seastar:defs.bzl", seastar_targets = "project_targets")
load("//projects/sfml:defs.bzl", sfml_targets = "project_targets")
load("//projects/sigslot:defs.bzl", sigslot_targets = "project_targets")
load("//projects/simdjson:defs.bzl", simdjson_targets = "project_targets")
load("//projects/simple_web_server:defs.bzl", simple_web_server_targets = "project_targets")
load("//projects/simple_websocket_server:defs.bzl", simple_websocket_server_targets = "project_targets")
load("//projects/snmalloc:defs.bzl", snmalloc_targets = "project_targets")
load("//projects/sobjectizer:defs.bzl", sobjectizer_targets = "project_targets")
load("//projects/soundio:defs.bzl", soundio_targets = "project_targets")
load("//projects/spdlog:defs.bzl", spdlog_targets = "project_targets")
load("//projects/spscqueue:defs.bzl", spscqueue_targets = "project_targets")
load("//projects/stb:defs.bzl", stb_targets = "project_targets")
load("//projects/stdexec:defs.bzl", stdexec_targets = "project_targets")
load("//projects/stlab:defs.bzl", stlab_targets = "project_targets")
load("//projects/taskflow:defs.bzl", taskflow_targets = "project_targets")
load("//projects/taskflow_wsq:defs.bzl", taskflow_wsq_targets = "project_targets")
load("//projects/taskmanager:defs.bzl", taskmanager_targets = "project_targets")
load("//projects/tcmalloc:defs.bzl", tcmalloc_targets = "project_targets")
load("//projects/thiefpool:defs.bzl", thiefpool_targets = "project_targets")
load("//projects/tidwall_btree:defs.bzl", tidwall_btree_targets = "project_targets")
load("//projects/tinycthread:defs.bzl", tinycthread_targets = "project_targets")
load("//projects/tlx:defs.bzl", tlx_targets = "project_targets")
load("//projects/transwarp:defs.bzl", transwarp_targets = "project_targets")
load("//projects/trantor:defs.bzl", trantor_targets = "project_targets")
load("//projects/trompeloeil:defs.bzl", trompeloeil_targets = "project_targets")
load("//projects/turf:defs.bzl", turf_targets = "project_targets")
load("//projects/urcu:defs.bzl", urcu_targets = "project_targets")
load("//projects/uvw:defs.bzl", uvw_targets = "project_targets")
load("//projects/uwebsockets:defs.bzl", uwebsockets_targets = "project_targets")
load("//projects/websocketpp:defs.bzl", websocketpp_targets = "project_targets")
load("//projects/workflow:defs.bzl", workflow_targets = "project_targets")
load("//projects/xenium:defs.bzl", xenium_targets = "project_targets")
load("//projects/yaclib:defs.bzl", yaclib_targets = "project_targets")
load("//projects/yamc:defs.bzl", yamc_targets = "project_targets")
load("//projects/yaml_cpp:defs.bzl", yaml_cpp_targets = "project_targets")
load("//projects/zlib:defs.bzl", zlib_targets = "project_targets")
load("//projects/zstd:defs.bzl", zstd_targets = "project_targets")

EXPANDED_TESTS = [
    ":concurrency_abseil_notification_pct",
    ":concurrency_asio_strand_pct",
    ":concurrency_asio_io_context_strand_pct",
    ":concurrency_asio_io_context_pct",
    ":concurrency_asio_system_timer_pct",
    ":concurrency_asio_any_completion_executor_pct",
    ":concurrency_asio_any_io_executor_pct",
    ":concurrency_asio_any_completion_handler_pct",
    ":concurrency_asio_trampoline_pct",
    ":concurrency_asio_eager_pct",
    ":concurrency_asio_deadline_timer_pct",
    ":concurrency_async_simple_mutex_pct",
    ":concurrency_async_simple_sharedmutex_pct",
    ":concurrency_async_simple_semaphore_pct",
    ":concurrency_async_simple_conditionvariable_pct",
    ":concurrency_asyncpp_pool_pct",
    ":concurrency_atomic_queue_stress_pct",
    ":concurrency_boost_asio_strand_pct",
    ":concurrency_boost_asio_io_context_pct",
    ":concurrency_boost_asio_io_context_strand_pct",
    ":concurrency_boost_atomic_wait_api_pct",
    ":concurrency_boost_atomic_wait_ref_api_pct",
    ":concurrency_boost_atomic_atomicity_pct",
    ":concurrency_boost_atomic_atomicity_ref_pct",
    ":concurrency_boost_atomic_ordering_pct",
    ":concurrency_boost_atomic_ordering_ref_pct",
    ":concurrency_boost_atomic_wait_fuzz_pct",
    ":concurrency_boost_interprocess_semaphore_pct",
    ":concurrency_boost_lockfree_queue_bounded_pct",
    ":concurrency_boost_lockfree_queue_unbounded_pct",
    ":concurrency_boost_lockfree_queue_fixedsize_pct",
    ":concurrency_boost_lockfree_stack_bounded_pct",
    ":concurrency_boost_lockfree_stack_unbounded_pct",
    ":concurrency_boost_lockfree_stack_fixedsize_pct",
    ":concurrency_boost_lockfree_spsc_queue_pct",
    ":concurrency_boost_lockfree_freelist_pct",
    ":concurrency_boost_signals2_mutex_pct",
    ":concurrency_boost_smart_ptr_shared_ptr_mt_pct",
    ":concurrency_boost_smart_ptr_weak_ptr_mt_pct",
    ":concurrency_boost_smart_ptr_spinlock_mt_pct",
    ":concurrency_boost_smart_ptr_spinlock_pool_mt_pct",
    ":concurrency_boost_smart_ptr_sp_atomic_mt_pct",
    ":concurrency_boost_sml_multiple_threads_pct",
    ":concurrency_boost_sync_mutex_test_pct",
    ":concurrency_boost_sync_event_test_pct",
    ":concurrency_boost_sync_semaphore_test_pct",
    ":concurrency_boost_sync_condition_variable_pct",
    ":concurrency_boost_sync_condition_variable_notify_one_pct",
    ":concurrency_boost_sync_condition_variable_notify_all_pct",
    ":concurrency_boost_sync_timed_wait_pct",
    ":concurrency_boost_sync_thread_specific_ptr_pct",
    ":concurrency_boost_thread_latch_pct",
    ":concurrency_boost_thread_thread_exit_pct",
    ":concurrency_boost_thread_thread_id_pct",
    ":concurrency_boost_thread_thread_launching_pct",
    ":concurrency_boost_thread_move_function_pct",
    ":concurrency_cereal_versioning_pct",
    ":concurrency_concurrencpp_async_lock_pct",
    ":concurrency_concurrencpp_coroutine_promise_pct",
    ":concurrency_concurrencpp_coroutine_pct",
    ":concurrency_concurrencpp_manual_executor_pct",
    ":concurrency_concurrencpp_thread_executor_pct",
    ":concurrency_concurrencpp_thread_pool_executor_pct",
    ":concurrency_concurrencpp_worker_thread_executor_pct",
    ":concurrency_concurrencpp_lazy_result_pct",
    ":concurrency_concurrencpp_result_promise_pct",
    ":concurrency_concurrencpp_result_resolve_await_pct",
    ":concurrency_concurrencpp_result_pct",
    ":concurrency_concurrencpp_resume_on_pct",
    ":concurrency_concurrencpp_shared_result_await_pct",
    ":concurrency_concurrencpp_shared_result_resolve_pct",
    ":concurrency_concurrencpp_shared_result_pct",
    ":concurrency_concurrencpp_when_all_pct",
    ":concurrency_concurrencpp_when_any_pct",
    ":concurrency_concurrencpp_runtime_pct",
    ":concurrency_concurrencpp_timer_pct",
    ":concurrency_concurrencpp_timer_queue_pct",
    ":concurrency_concurrencpp_timer_constructor_pct",
    ":concurrency_concurrency_kit_ring_spsc_pct",
    ":concurrency_concurrentqueue_pct",
    ":concurrency_concurrentqueue_fuzz_multithread_produce_pct",
    ":concurrency_concurrentqueue_fuzz_multithread_consume_pct",
    ":concurrency_concurrentqueue_fuzz_multithread_produce_and_consume_pct",
    ":concurrency_concurrentqueue_fuzz_completely_random_pct",
    ":concurrency_concurrentqueue_fuzz_core_add_only_list_pct",
    ":concurrency_concurrentqueue_fuzz_core_thread_local_pct",
    ":concurrency_cpp_httplib_pool_remaining_pct",
    ":concurrency_cppcommon_unnamed_pct",
    ":concurrency_dispenso_rwlock_pct",
    ":concurrency_dp_thread_pool_remaining_pct",
    ":concurrency_es_mpmc_queue_stress_pct",
    ":concurrency_eventpp_producers_pct",
    ":concurrency_eventpp_one_waiter_pct",
    ":concurrency_eventpp_many_waiters_pct",
    ":concurrency_fmt_os_pct",
    ":concurrency_fmt_scan_pct",
    ":concurrency_folly_atomic_list_stress_pct",
    ":concurrency_g3log_sinks_remaining_pct",
    ":concurrency_googletest_thread_count_pct",
    ":concurrency_highway_pool_remaining_pct",
    ":concurrency_jthread_jthread1_pct",
    ":concurrency_jthread_jthread2_pct",
    ":concurrency_jthread_cvcb_pct",
    ":concurrency_libcoro_pool_remaining_pct",
    ":concurrency_libcoro_sync_remaining_pct",
    ":concurrency_libfork_deque_remaining_pct",
    ":concurrency_libguarded_cow_pct",
    ":concurrency_libguarded_deferred_pct",
    ":concurrency_libguarded_lock_pct",
    ":concurrency_libguarded_lr_pct",
    ":concurrency_libguarded_ordered_pct",
    ":concurrency_libguarded_rcu_pct",
    ":concurrency_libguarded_read_lock_pct",
    ":concurrency_libguarded_shared_pct",
    ":concurrency_libunifex_static_thread_pool_pct",
    ":concurrency_libunifex_async_mutex_v1_pct",
    ":concurrency_libunifex_task_scheduler_affinity_pct",
    ":concurrency_libunifex_scheduler_hop_stop_pct",
    ":concurrency_libunifex_bulk_schedule_pct",
    ":concurrency_libunifex_stop_when_pct",
    ":concurrency_libunifex_when_any_pct",
    ":concurrency_libunifex_scope_threads_pct",
    ":concurrency_libunifex_mutex_v2_threads_pct",
    ":concurrency_libuv_threads_remaining_pct",
    ":concurrency_marl_more_pct",
    ":concurrency_marl_sync_remaining_pct",
    ":concurrency_nanoflann_build_pct",
    ":concurrency_pthreadpool_remaining_pct",
    ":concurrency_re2_dfa_search_pct",
    ":concurrency_readerwriterqueue_pct",
    ":concurrency_sigslot_remaining_pct",
    ":concurrency_soundio_threaded_ring_pct",
    ":concurrency_spdlog_async_remaining_pct",
    ":concurrency_spdlog_backtrace_pct",
    ":concurrency_spdlog_errors_pct",
    ":concurrency_spdlog_misc_pct",
    ":concurrency_spdlog_dup_filter_pct",
    ":concurrency_spdlog_registry_pct",
    ":concurrency_spdlog_pattern_formatter_pct",
    ":concurrency_rigtorp_spscqueue_pct",
    ":concurrency_stlab_serial_queue_pct",
    ":concurrency_taskflow_worker_identifier_pct",
    ":concurrency_taskflow_spsc_pct",
    ":concurrency_taskflow_wsq_pct",
    ":concurrency_taskflow_object_pool_pct",
    ":concurrency_taskflow_notifiers_pct",
    ":concurrency_taskflow_basics_pct",
    ":concurrency_taskflow_work_stealing_pct",
    ":concurrency_taskflow_asyncs_pct",
    ":concurrency_taskflow_dependent_asyncs_pct",
    ":concurrency_taskflow_subflows_pct",
    ":concurrency_taskflow_control_flow_pct",
    ":concurrency_taskflow_semaphores_pct",
    ":concurrency_taskflow_movable_pct",
    ":concurrency_taskflow_cancellation_pct",
    ":concurrency_taskflow_partitioners_pct",
    ":concurrency_taskflow_for_each_pct",
    ":concurrency_taskflow_reduce_pct",
    ":concurrency_taskflow_transform_pct",
    ":concurrency_taskflow_sort_pct",
    ":concurrency_taskflow_scan_pct",
    ":concurrency_taskflow_find_pct",
    ":concurrency_taskflow_modules_pct",
    ":concurrency_taskflow_merge_pct",
    ":concurrency_taskflow_traversals_pct",
    ":concurrency_taskflow_runtimes_pct",
    ":concurrency_taskflow_task_group_pct",
    ":concurrency_taskflow_pipelines_pct",
    ":concurrency_taskflow_scalable_pipelines_pct",
    ":concurrency_taskflow_data_pipelines_pct",
    ":concurrency_taskflow_fill_pct",
    ":concurrency_taskflow_generate_pct",
    ":concurrency_taskflow_exceptions_pct",
    ":concurrency_taskflow_graph_priorities_pct",
    ":concurrency_taskmanager_scheduler_pct",
    ":concurrency_taskmanager_scheduler_unordered_pct",
    ":concurrency_taskmanager_manager_pct",
    ":concurrency_taskmanager_threadpool_pct",
    ":concurrency_tinycthread_mutex_locking_pct",
    ":concurrency_tinycthread_mutex_recursive_pct",
    ":concurrency_tinycthread_mutex_timed_pct",
    ":concurrency_tinycthread_once_pct",
    ":concurrency_tinycthread_thread_exit_pct",
    ":concurrency_tlx_thread_pool_pct",
    ":concurrency_tlx_sort_parallel_mergesort_pct",
    ":concurrency_tlx_sort_strings_parallel_pct",
    ":concurrency_transwarp_remaining_pct",
    ":concurrency_transwarp_consume_any_pct",
    ":concurrency_transwarp_examples_pct",
    ":concurrency_trompeloeil_thread_terror_pct",
    ":concurrency_uvw_thread_pct",
    ":concurrency_xenium_vyukov_parallel_pct",
    ":concurrency_xenium_structures_parallel_pct",
    ":concurrency_xenium_reclamation_parallel_pct",
    ":concurrency_xenium_harris_michael_hash_map_pct",
    ":concurrency_xenium_harris_michael_list_based_set_pct",
    ":concurrency_xenium_kirsch_bounded_kfifo_queue_pct",
    ":concurrency_xenium_kirsch_kfifo_queue_pct",
    ":concurrency_xenium_nikolaev_bounded_queue_pct",
    ":concurrency_xenium_nikolaev_queue_pct",
    ":concurrency_xenium_ramalhete_queue_pct",
    ":concurrency_xenium_vyukov_hash_map_pct",
    ":concurrency_yaclib_executors_remaining_pct",
    ":concurrency_yamc_barrier_remaining_pct",
    ":concurrency_yamc_spinlock_stress_pct",
    ":concurrency_yamc_basic_pct",
    ":concurrency_yamc_checked0_pct",
    ":concurrency_yamc_deadlock0_pct",
    ":concurrency_yamc_fairness_pct",
    ":concurrency_yamc_rwlock_pct",
    ":concurrency_yamc_lock_pct",
    ":concurrency_yamc_semaphore_pct",
]

def project_targets():
    """Register projects at //: to preserve existing campaign labels."""
    abseil_targets()
    agency_targets()
    apache_thrift_targets()
    asio_targets()
    async_simple_targets()
    asyncpp_targets()
    asynqro_targets()
    atomic_queue_targets()
    bde_targets()
    bikeshed_targets()
    binlog_targets()
    boost_asio_targets()
    boost_atomic_targets()
    boost_beast_targets()
    boost_container_targets()
    boost_context_upstream_targets()
    boost_coroutine2_targets()
    boost_fiber_targets()
    boost_filesystem_targets()
    boost_flyweight_targets()
    boost_geometry_targets()
    boost_interprocess_targets()
    boost_json_targets()
    boost_leaf_targets()
    boost_lockfree_targets()
    boost_log_targets()
    boost_math_targets()
    boost_multiprecision_targets()
    boost_pool_targets()
    boost_process_targets()
    boost_regex_targets()
    boost_serialization_targets()
    boost_signals2_targets()
    boost_smart_ptr_targets()
    boost_sml_targets()
    boost_spirit_targets()
    boost_stacktrace_targets()
    boost_sync_targets()
    boost_thread_targets()
    boost_unordered_targets()
    boost_url_targets()
    boost_uuid_targets()
    brpc_targets()
    caches_targets()
    cereal_targets()
    chaiscript_targets()
    civetweb_targets()
    concurrencpp_targets()
    concurrency_kit_targets()
    concurrentqueue_targets()
    continuable_targets()
    corral_targets()
    cpp_httplib_targets()
    cpp_peglib_targets()
    cpp_redis_targets()
    cppcommon_targets()
    cppcoro_targets()
    cppfs_targets()
    cpptrace_targets()
    cpr_targets()
    crow_targets()
    cstl_targets()
    csv_parser_targets()
    diligent_core_targets()
    dispenso_targets()
    dlib_targets()
    dmlc_core_targets()
    dnedic_lockfree_targets()
    dp_thread_pool_targets()
    drogon_targets()
    easyloggingpp_targets()
    entt_targets()
    es_mpmc_queue_targets()
    eventpp_targets()
    ffmpeg_targets()
    flac_targets()
    fmt_targets()
    folly_targets()
    foonathan_memory_targets()
    g3log_targets()
    gflags_targets()
    glog_targets()
    google_benchmark_targets()
    googletest_targets()
    gperftools_targets()
    greensky_skiplist_targets()
    grpc_targets()
    gtl_targets()
    h2o_targets()
    helio_targets()
    highway_targets()
    highwayhash_targets()
    hiredis_targets()
    idle_targets()
    inkooboo_thread_pool_targets()
    jthread_targets()
    kdbindings_targets()
    klib_targets()
    l4_targets()
    leopard_targets()
    leveldb_targets()
    lfbb_targets()
    libaco_targets()
    libatomic_ops_targets()
    libcds_targets()
    libcopp_targets()
    libcoro_targets()
    libcuckoo_targets()
    libdill_targets()
    libevent_targets()
    libfork_targets()
    libguarded_targets()
    libhv_targets()
    libmill_targets()
    libplctag_targets()
    libunifex_targets()
    libuv_targets()
    libzmq_targets()
    log4cplus_targets()
    loguru_targets()
    lz4_targets()
    marl_targets()
    mbedtls_targets()
    mbrossard_threadpool_targets()
    mimalloc_targets()
    mongoose_targets()
    mpmcqueue_targets()
    mqtt_cpp_targets()
    muduo_targets()
    nanoflann_targets()
    nanolog_stanford_targets()
    neco_targets()
    nghttp2_targets()
    ninja_upstream_targets()
    nlohmann_json_targets()
    not_enough_standards_targets()
    oatpp_targets()
    onetbb_targets()
    openh264_targets()
    outcome_targets()
    paho_c_targets()
    paho_cpp_targets()
    parallel_hashmap_targets()
    pistache_targets()
    plog_targets()
    poco_targets()
    portable_snippets_targets()
    protobuf_targets()
    pthreadpool_targets()
    qbdi_targets()
    quantum_targets()
    quickcpplib_targets()
    quill_targets()
    range_v3_targets()
    rapidcheck_targets()
    rapidjson_targets()
    re2_targets()
    readerwriterqueue_targets()
    redis_targets()
    riften_deque_targets()
    rocksdb_targets()
    rpclib_targets()
    rpmalloc_targets()
    rttr_targets()
    rxcpp_targets()
    seastar_targets()
    sfml_targets()
    sigslot_targets()
    simdjson_targets()
    simple_web_server_targets()
    simple_websocket_server_targets()
    snmalloc_targets()
    sobjectizer_targets()
    soundio_targets()
    spdlog_targets()
    spscqueue_targets()
    stb_targets()
    stdexec_targets()
    stlab_targets()
    taskflow_targets()
    taskflow_wsq_targets()
    taskmanager_targets()
    tcmalloc_targets()
    thiefpool_targets()
    tidwall_btree_targets()
    tinycthread_targets()
    tlx_targets()
    transwarp_targets()
    trantor_targets()
    trompeloeil_targets()
    turf_targets()
    urcu_targets()
    uvw_targets()
    uwebsockets_targets()
    websocketpp_targets()
    workflow_targets()
    xenium_targets()
    yaclib_targets()
    yamc_targets()
    yaml_cpp_targets()
    zlib_targets()
    zstd_targets()
