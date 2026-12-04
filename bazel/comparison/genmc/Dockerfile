ARG LTEST_FARM_IMAGE=ltest-buildfarm:local
ARG GENMC_STDLIB_IMAGE=gcc:14-bookworm@sha256:5e927c284bf55a7dc796262e311a0703344f62f41f5621eb56843111b1d37e15
FROM ${GENMC_STDLIB_IMAGE} AS genmc-stdlib

FROM ${LTEST_FARM_IMAGE}
ARG GENMC_STDLIB_IMAGE

# GenMC's build selects these C++23 headers and libraries explicitly.
COPY --from=genmc-stdlib /usr/local/include/c++/14.3.0/ /opt/genmc-gcc/include/
COPY --from=genmc-stdlib /usr/local/lib64/libstdc++.so /usr/local/lib64/libstdc++.so.6 /usr/local/lib64/libstdc++.so.6.0.33 /opt/genmc-gcc/lib/

RUN apt-get update && apt-get install -y --no-install-recommends bc && \
    rm -rf /var/lib/apt/lists/* && \
    base_id=$(cat /opt/ltest/toolchain-id) && \
    printf '%s\n' "$base_id" "$GENMC_STDLIB_IMAGE" "$(dpkg-query -W bc)" \
      | sha256sum | cut -d ' ' -f 1 > /opt/ltest/toolchain-id
