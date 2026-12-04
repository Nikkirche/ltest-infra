"""Build and run the pinned upstream GenMC drivers."""

def register_native_suites():
    native.genrule(
        name = "build_genmc",
        srcs = [
            "@genmc_source//:CMakeLists.txt",
            "@genmc_source//:build_sources",
        ],
        tools = ["build.sh"],
        outs = ["bin/genmc", "include/genmc/config.h"],
        cmd = """
            bash "$(location build.sh)" "$(location @genmc_source//:CMakeLists.txt)" genmc \\
                "$(location bin/genmc)" "$(location include/genmc/config.h)"
        """,
        tags = ["local", "manual"],
    )

    native.genrule(
        name = "build_genmc_unit_tests",
        srcs = [
            "@genmc_source//:CMakeLists.txt",
            "@genmc_source//:build_sources",
            "@genmc_source//:unit_test_sources",
            "@genmc_googletest//:CMakeLists.txt",
            "@genmc_googletest//:sources",
            "@genmc_rapidcheck//:CMakeLists.txt",
            "@genmc_rapidcheck//:sources",
        ],
        tools = ["build.sh"],
        outs = ["bin/genmc_unit_tests"],
        cmd = """
            bash "$(location build.sh)" "$(location @genmc_source//:CMakeLists.txt)" unit_tests "$@" \\
                "$(location @genmc_googletest//:CMakeLists.txt)" \\
                "$(location @genmc_rapidcheck//:CMakeLists.txt)"
        """,
        tags = ["local", "manual"],
    )

    native.sh_test(
        name = "genmc_unit",
        size = "large",
        srcs = ["native.sh"],
        args = ["unit", "$(rootpath :bin/genmc_unit_tests)"],
        data = [":bin/genmc_unit_tests"],
        tags = ["local", "manual"],
    )

    supplemental = ["lapor", "weard", "relinche_spec", "relinche_impl", "cooking", "wrong_fs", "wrong_saver"]
    for suite in ["main"] + supplemental:
        native.sh_test(
            name = "genmc" if suite == "main" else "genmc_" + suite,
            size = "enormous",
            srcs = ["native.sh"],
            args = [
                suite,
                "$(rootpath :bin/genmc)",
                "$(rootpath @genmc_source//:scripts/driver.sh)",
                "$(rootpath @genmc_source//:lli/runtime-include/c/genmc.h)",
            ],
            data = [
                ":bin/genmc",
                ":include/genmc/config.h",
                "@genmc_source//:driver_inputs",
                "@genmc_source//:lli/runtime-include/c/genmc.h",
                "@genmc_source//:runtime_headers",
                "@genmc_source//:scripts/driver.sh",
            ],
            tags = ["local", "manual"],
        )

    native.test_suite(
        name = "genmc_supplemental",
        tags = ["manual"],
        tests = [":genmc_unit"] + [":genmc_" + suite for suite in supplemental],
    )
