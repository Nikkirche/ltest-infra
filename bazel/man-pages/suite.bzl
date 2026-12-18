"""Opt-in native and external-mode comparisons for Linux manual examples."""

load("//rules:ltest.bzl", "ltest_executable")

def man_pages(cases):
    native.genrule(
        name = "extract",
        srcs = ["@linux_man_pages//file"],
        tools = ["extract.py"],
        outs = ["src/" + path for path in cases],
        cmd = "python3 $(location extract.py) $< $(RULEDIR)/src " + " ".join(cases),
        tags = ["manual"],
    )
    tests = []
    diagnostics = []
    for path, args in cases.items():
        if type(args) == "string":
            continue
        page, file = path.split("/")
        name = file[:-2] if file != "unmarked1.c" else page.split(".")[0]
        srcs = ["src/" + path]
        copts = ["-std=gnu23", "-pthread"]
        linkopts = ["-lm", "-lrt", "-ldl", "-lanl", "-lresolv"]
        if name in ["pthread_attr_init", "pthread_getattr_default_np", "pthread_getattr_np", "pthread_setaffinity_np", "pthread_setname_np", "userfaultfd"]:
            srcs.append("errc.h")
            copts.extend(["-include", "man-pages/errc.h"])
            linkopts.append("-l:libbsd.so.0")
        native.cc_binary(
            name = name + "_native",
            srcs = srcs,
            copts = copts,
            linkopts = linkopts + ["-pthread"],
            tags = ["manual"],
            testonly = True,
        )
        _comparison(name, name, path, args, srcs, copts, linkopts)
        tests.append(":" + name)

        # Only programs with an unconditional final exit(EXIT_SUCCESS) in main.
        if name in [
            "complex", "envz_add", "eventfd", "execve", "fork", "malloc_info",
            "pipe", "pthread_attr_init", "pthread_getattr_np", "pthread_getcpuclockid",
            "pthread_mutexattr_setrobust", "register_printf_specifier", "sem_wait",
            "sched_setaffinity", "sendmmsg", "sock_diag", "wait",
        ]:
            continue
        variant = "return_" + name
        native.genrule(
            name = variant + "_src",
            srcs = [srcs[0]],
            tools = ["extract.py"],
            outs = ["diagnostic/" + path],
            cmd = "python3 $(location extract.py) --return-main $< $@",
            tags = ["manual"],
        )
        _comparison(variant, name, path, args, [":" + variant + "_src"] + srcs[1:], copts, linkopts)
        diagnostics.append(":" + variant)
    native.test_suite(name = "all_examples", tests = tests, tags = ["manual"])
    native.test_suite(name = "return_diagnostics", tests = diagnostics, tags = ["manual"])

def _comparison(target, name, path, args, srcs, copts, linkopts):
    ltest_executable(
        name = target,
        srcs = srcs,
        deps = [],
        copts = copts,
        linkopts = linkopts,
        strategies = [],
        tags = ["manual"],
    )
    binaries = [":" + name + "_native", ":" + target + "_instrumented", "@ltest_sdk//:lib/ltest/libpreload_with_main.so"]
    native.sh_test(
        name = target,
        srcs = ["compare.py"],
        data = binaries + ["@ltest_sdk//:files"],
        args = ["$(rootpath %s)" % target for target in binaries] + [path] + ["'%s'" % arg for arg in args],
        tags = ["manual"],
        size = "small",
        timeout = "moderate",
    )
