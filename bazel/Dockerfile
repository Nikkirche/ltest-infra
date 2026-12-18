ARG BUILDFARM_VERSION=2.17.1
ARG LTEST_BASE_IMAGE=ltest:latest
ARG RUST_VERSION=1.85.1
FROM bazelbuild/buildfarm-server:${BUILDFARM_VERSION} AS java
RUN cp -aL "$JAVA_HOME" /java-runtime
FROM bazelbuild/buildfarm-worker:${BUILDFARM_VERSION} AS buildfarm

FROM ${LTEST_BASE_IMAGE} AS sdk
ARG RUST_VERSION
ENV RUSTUP_HOME=/opt/rustup CARGO_HOME=/opt/cargo
ENV PATH=/opt/cargo/bin:${PATH}
RUN curl --fail --location --retry 2 https://sh.rustup.rs -o /tmp/rustup.sh && \
    sh /tmp/rustup.sh -y --profile minimal --no-modify-path \
      --default-toolchain "${RUST_VERSION}" && rm /tmp/rustup.sh
COPY --from=ltest-source CMakeLists.txt /src/ltest/
COPY --from=ltest-source cmake /src/ltest/cmake
RUN --mount=from=ltest-source,target=/ltest-source \
    if [ -d /ltest-source/clangpass ]; then cp -a /ltest-source/clangpass /src/ltest/; fi
RUN --mount=from=ltest-source,target=/ltest-source \
    if [ -f /ltest-source/cmake/BuildSyscallIntercept.cmake ]; then \
      mkdir -p /src/ltest/third_party && \
      cp -a /ltest-source/third_party/syscall_intercept /src/ltest/third_party/; \
    fi
COPY --from=ltest-source runtime /src/ltest/runtime
COPY --from=ltest-source codegen /src/ltest/codegen
COPY --from=ltest-source syscall_intercept /src/ltest/syscall_intercept
COPY --from=ltest-source scripts /src/ltest/scripts
COPY --from=ltest-source third_party/boost_context /src/ltest/third_party/boost_context
RUN cmake -S /src/ltest -B /tmp/ltest-build -G Ninja \
      -DCMAKE_C_COMPILER=clang-19 -DCMAKE_CXX_COMPILER=clang++-19 \
      -DCMAKE_BUILD_TYPE=RelWithAssert \
      -DLTEST_BUILD_TESTS=OFF && \
    cmake --build /tmp/ltest-build -j 2 --target preload_with_main YieldPassExternal && \
    cmake --install /tmp/ltest-build --component LTest --prefix /opt/ltest
# Comparison-only builds do not run the Rust LTO pipeline.
ARG REQUIRE_RUST_SDK=1
RUN if [ "$REQUIRE_RUST_SDK" = 1 ]; then \
      opt-19 -load-pass-plugin=/opt/ltest/lib/ltest/libYieldPassExternal.so \
        -passes=ltest-yield,mainreplacer -disable-output </dev/null || \
      { echo "Rust requires an SDK with ltest-yield and mainreplacer passes" >&2; exit 1; }; \
    fi
COPY tests/rust/crossbeam /tmp/rust-vendor
RUN cargo vendor --locked --manifest-path /tmp/rust-vendor/Cargo.toml \
      --versioned-dirs /opt/ltest/rust/vendor && rm -rf /tmp/rust-vendor
COPY tests/rust/config.toml /opt/ltest/rust/config.toml

FROM ${LTEST_BASE_IMAGE}
COPY --from=sdk /opt/ltest /opt/ltest
COPY --from=sdk /opt/rustup /opt/rustup
ARG RUST_VERSION
RUN ln -s "/opt/rustup/toolchains/${RUST_VERSION}-x86_64-unknown-linux-gnu/bin/cargo" /usr/local/bin/cargo && \
    ln -s "/opt/rustup/toolchains/${RUST_VERSION}-x86_64-unknown-linux-gnu/bin/rustc" /usr/local/bin/rustc
COPY --from=java /java-runtime /opt/java
COPY --from=buildfarm /app/build_buildfarm /app/build_buildfarm
ARG BAZEL_VERSION=7.6.1
RUN curl --fail --location --retry 3 \
      "https://releases.bazel.build/${BAZEL_VERSION}/release/bazel-${BAZEL_VERSION}-linux-x86_64" \
      -o /usr/local/bin/bazel-real && \
    echo 'ac6249d1192aea9feaf49dfee2ab50c38cee2454b00cf29bbec985a11795c025  /usr/local/bin/bazel-real' | sha256sum -c - && \
    chmod +x /usr/local/bin/bazel-real
COPY bazel.sh /usr/local/bin/bazel
RUN apt-get update && apt-get install -y --no-install-recommends \
      zip libcurl4-openssl-dev libbz2-dev liblzma-dev nasm python3-psutil && \
    rm -rf /var/lib/apt/lists/*
# Preinstalled compiler/sysroot inputs also affect remote action cache keys.
RUN (dpkg-query -W; clang++-19 --version; rustc -vV; cargo --version) | sha256sum | cut -d ' ' -f 1 \
      > /opt/ltest/toolchain-id && chmod +x /usr/local/bin/bazel
ENV JAVA_HOME=/opt/java PATH="/opt/java/bin:${PATH}" \
    CC=clang-19 CXX=clang++-19 GLIBC_TUNABLES=glibc.pthread.rseq=0
WORKDIR /workspace
ENTRYPOINT ["bazel"]
