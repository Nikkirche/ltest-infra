"""Pin Twist and the inputs to its upstream CMake build."""

load("@bazel_tools//tools/build_defs/repo:git.bzl", "new_git_repository")
load("@bazel_tools//tools/build_defs/repo:http.bzl", "http_archive")

_BUILD = "//comparison/twist:upstream.BUILD.bazel"

def _twist_inputs(_):
    revision = "407b44e51a9d53c9fd5cbada08ada7a4a1cf029d"
    http_archive(
        name = "twist_source",
        build_file = _BUILD,
        patch_args = ["-p1"],
        patches = ["//comparison/twist:pct-seed.patch"],
        sha256 = "286f81687a73d7ba33cf689bf1912b80aec4dd40adbe2c63e6de199a967fa93a",
        strip_prefix = "twist-" + revision,
        urls = ["https://gitlab.com/Lipovsky/twist/-/archive/{0}/twist-{0}.tar.gz".format(revision)],
    )

    for name, project, commit in [
        ("futex_like", "futex_like", "d617dcb44f820476d73d1ea3ca4f987d8971a0e3"),
        ("spin_wait", "spin_wait", "1c558bec396264c031213c37a48bca0e9dca16c5"),
        ("sure", "sure", "c60cbd9ce2c1dc4bb2e848f35d9e14e42d8c4956"),
        ("sure_stack", "sure-stack", "0c1fd3bbe12ad51ff8b55fffd0727aecb8e01271"),
        ("wheels", "wheels", "b1c0f3dd2f5e342b3be2e56f08294c4a21c7a6b8"),
    ]:
        new_git_repository(
            name = "twist_" + name,
            build_file = _BUILD,
            commit = commit,
            remote = "https://gitlab.com/Lipovsky/%s.git" % project,
        )

    for name, project, ref, prefix, sha256 in [
        ("function2", "Naios/function2", "496c20fede5378190fff471fcd7ee3d8705e5096", "function2-496c20fede5378190fff471fcd7ee3d8705e5096", "18d6f465b6d17f145318835b8f95f705119fac16388bd65ba9bc88e42826b79a"),
        ("fmt", "fmtlib/fmt", "b7ce15c2de9bc444e2ce75c9bb41220e1d74fc4f", "fmt-b7ce15c2de9bc444e2ce75c9bb41220e1d74fc4f", "2544894e2a3fb7e871db4e180c210b94cc761ff191aba1d47d39ff72a3a54512"),
        ("json", "nlohmann/json", "refs/tags/v3.11.3", "json-3.11.3", "0d8ef5af7f9794e3263480193c491549b2ba6cc74bb018906202ada498a79406"),
        ("backward", "bombela/backward-cpp", "78b2541c9d3c44bc81e2c5f4f34aa3503ac985de", "backward-cpp-78b2541c9d3c44bc81e2c5f4f34aa3503ac985de", "68b41bad9bd00b2a13a0ea125225728ed7c51751d4b96d976534aa17b77aa901"),
        ("catch2", "catchorg/Catch2", "refs/tags/v3.5.3", "Catch2-3.5.3", "8d723b0535c94860ef8cf6231580fa47d67a3416757ecb10639e40d748ab6c71"),
        ("gflags", "gflags/gflags", "bdda022e7c34ab865c96fc933604b4b3e617d74d", "gflags-bdda022e7c34ab865c96fc933604b4b3e617d74d", "77a424a780d06cc209ff1fa02f74afbc87ba57eee6dc8e838fa3bcd83dae9ecd"),
    ]:
        http_archive(
            name = "twist_" + name,
            build_file = _BUILD,
            sha256 = sha256,
            strip_prefix = prefix,
            type = "tar.gz",
            urls = ["https://codeload.github.com/%s/tar.gz/%s" % (project, ref)],
        )

twist_inputs = module_extension(implementation = _twist_inputs)
