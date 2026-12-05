cmake_minimum_required(VERSION 3.25)
project(twist_comparison LANGUAGES C CXX)

enable_testing()
add_subdirectory("${TWIST_SOURCE}" upstream)

if(TWIST_SIM)
    foreach(test IN LISTS UPSTREAM_TESTS)
        # Simulator tests observe allocations and frees that Clang can elide.
        target_compile_options(${test} PRIVATE -O0)
    endforeach()
endif()

set(CMAKE_CXX_STANDARD 23)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

foreach(group IN LISTS PAIRED_FIXTURES)
    set(upstream twist_tests_cross_unit_${group})
    set(pair pair_${group})
    get_target_property(sources ${upstream} SOURCES)
    get_target_property(directory ${upstream} SOURCE_DIR)
    get_target_property(libraries ${upstream} LINK_LIBRARIES)

    if(group STREQUAL "static" OR group STREQUAL "thread_local")
        add_executable(${pair})
    else()
        list(REMOVE_ITEM sources main.cpp)
        add_executable(${pair} fixture_main.cpp)
    endif()
    list(TRANSFORM sources PREPEND "${directory}/")
    target_sources(${pair} PRIVATE ${sources} rounds.cpp)
    target_link_libraries(${pair} PRIVATE ${libraries})

    if(NOT TWIST_SIM)
        target_compile_options(${pair} PRIVATE "-fpass-plugin=${LTEST_PLUGIN}")
        target_link_options(${pair} PRIVATE "-Wl,--export-dynamic")
        # Use the installed SDK at run time, after Bazel's build sandbox is gone.
        set_target_properties(${pair} PROPERTIES SKIP_BUILD_RPATH TRUE)
        target_link_libraries(${pair} PRIVATE "${LTEST_RUNTIME}" pthread)
    endif()
endforeach()
