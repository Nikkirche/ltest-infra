#!/usr/bin/env python3
"""Compare an upstream native binary with independent one-round LTest launches."""
import json
import os
from pathlib import Path
import re
import resource
import signal
import subprocess
import sys
import tempfile

# These displays describe the process, host, timing, or randomized state.
STATUS_ONLY = {
    "aio", "backtrace", "clock_getcpuclockid", "clock_getres", "dl_iterate_phdr",
    "dlinfo", "get_phys_pages", "getdents", "mallinfo", "malloc_info",
    "newlocale", "pthread_attr_init", "pthread_getattr_np", "pthread_getcpuclockid",
    "sock_diag", "t_name_to_handle_at", "timer_create", "timerfd_create", "tsearch",
    "userfaultfd",
}


def normalize(name, data):
    if name == "getifaddrs":
        return re.sub(rb"(packets|bytes)\s*=\s+\d+", rb"\1: COUNT", data)
    if name == "myecho":
        return re.sub(rb"^argv\[0\]: .*", b"argv[0]", data)
    if name == "poll_input":
        return re.sub(rb"\bfd[= ]\d+", b"fd", data)
    if name == "_Generic":
        # Preserve equality between addresses (imaxabs may alias labs).
        addresses = {}
        return re.sub(rb"0x[0-9a-f]+", lambda m: addresses.setdefault(
            m[0], str(len(addresses)).encode()), data)
    if name == "pthread_create":
        data = re.sub(rb"near 0x[0-9a-f]+", b"near ADDRESS", data)
        return sorted(data.splitlines())
    if name in {"fork", "posix_spawn", "wait"}:
        return sorted(re.sub(rb"PID( is| of child:)? \d+", b"PID", data).splitlines())
    if name == "pthread_setname_np":
        return re.sub(rb"Default name is: .*", b"Default name", data)
    if name == "pthread_cleanup_push":
        return re.sub(rb"^cnt = \d+\n", b"", data, flags=re.M)
    if name == "end":
        return re.sub(rb"0x[0-9a-f]+", b"ADDRESS", data)
    if name in {"eventfd", "pthread_cancel"}:
        return sorted(data.splitlines())
    return data


def run(binary, args, name, output, preload=None, seed=None):
    label = "native" if seed is None else f"pct-{seed}"
    with tempfile.TemporaryDirectory(dir=os.environ["TEST_TMPDIR"]) as tmp:
        cwd = Path(tmp)
        (cwd / "input").write_text("hello world\n")
        if name == "listxattr":
            os.setxattr(cwd / "input", "user.example", b"hello")
        (cwd / "link").symlink_to("input")
        (cwd / "a.c").touch()
        (cwd / "dates").write_text("%Y-%m-%dT%H:%M:%S\n")
        env = dict(os.environ, LC_ALL="C", TZ="UTC", DATEMSK=str(cwd / "dates"))
        command = [binary]
        if seed is not None:
            env["LD_BIND_NOW"] = "1"
            env["LD_PRELOAD"] = preload
            command += ["--strategy", "pct", "--seed", str(seed), "--rounds", "1", "--"]
        stdin = b"a 127.0.0.1\nw 0\nl\n" if name == "async" else b"hello world\n"
        proc = subprocess.Popen(command + args, cwd=cwd, env=env, start_new_session=True,
                                stdin=subprocess.PIPE, stdout=subprocess.PIPE, stderr=subprocess.PIPE)
        timed_out = False
        try:
            stdout, stderr = proc.communicate(stdin, timeout=10)
        except subprocess.TimeoutExpired:
            timed_out = True
            os.killpg(proc.pid, signal.SIGKILL)
            stdout, stderr = proc.communicate()
        (output / (label + ".stdout")).write_bytes(stdout)
        (output / (label + ".stderr")).write_bytes(stderr)
        record = dict(exit=proc.returncode, timeout=timed_out, seed=seed)
        if (cwd / "out").exists():
            record["file"] = (cwd / "out").read_bytes().hex()
        return record, stdout, stderr


def verdict(record, stdout, stderr, name, native, reference):
    log = stdout + stderr
    if b"boost::context::detail::forced_unwind" in log:
        return "FORCED_UNWIND"
    if b"LTest infrastructure failure:" in log or record["exit"] == 2:
        return "INFRA"
    if record["timeout"]:
        return "TIMEOUT"
    if record["exit"] < 0 or b"child signal=" in log:
        return "CRASH"
    if b"deadlock detected" in log.lower():
        return "DEADLOCK"
    if native["exit"] or native["timeout"]:
        return "NO_BASELINE"
    if record["exit"]:
        return "LTEST_FAILURE"
    prefix = f"strategy = pct\nseed = {record['seed']}\n".encode()
    if not stdout.startswith(prefix) or not stdout.endswith(b"success!\n"):
        return "INCOMPLETE"
    actual = stdout[len(prefix):-len(b"success!\n")]
    if record.get("file") != native.get("file"):
        return "MISMATCH"
    if name in STATUS_ONLY:
        return "STATUS_ONLY"
    return "PASS" if normalize(name, actual) == normalize(name, reference) else "MISMATCH"


def main():
    native_bin, instrumented, preload = map(os.path.abspath, sys.argv[1:4])
    path, *args = sys.argv[4:]
    name = Path(native_bin).name.removesuffix("_native")
    output = Path(os.environ["TEST_UNDECLARED_OUTPUTS_DIR"])
    output.mkdir(parents=True, exist_ok=True)
    if name == "mq_getattr":
        args = ["/ltest-" + os.urandom(8).hex()]
    if name == "sched_setaffinity":
        cpus = sorted(os.sched_getaffinity(0))
        args = [str(cpus[0]), str(cpus[-1]), "1000"]
    if name == "mallinfo":
        # The example declares two million pointers on the stack.
        soft, hard = resource.getrlimit(resource.RLIMIT_STACK)
        if 0 < soft < 32 << 20 and (hard == -1 or hard >= 32 << 20):
            resource.setrlimit(resource.RLIMIT_STACK, (32 << 20, hard))
    native, reference, native_stderr = run(native_bin, args, name, output)
    runs = []
    for seed in [1729, 1730]:
        record, stdout, stderr = run(instrumented, args, name, output, preload, seed)
        record["verdict"] = verdict(record, stdout, stderr, name, native, reference)
        if name == "fmtmsg" and record["verdict"] == "PASS" and stderr != native_stderr:
            record["verdict"] = "MISMATCH"
        runs.append(record)
    target = Path(instrumented).name.removesuffix("_instrumented")
    result = dict(path=path, target=target, args=args, native=native, runs=runs)
    (output / "result.json").write_text(json.dumps(result, indent=2) + "\n")
    print(json.dumps(result))
    return int(any(r["verdict"] not in {"PASS", "STATUS_ONLY"} for r in runs))


if __name__ == "__main__":
    sys.exit(main())
