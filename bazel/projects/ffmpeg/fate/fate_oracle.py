"""Apply FFmpeg's original native FATE comparator to captured child stdout."""

import argparse
import os
from pathlib import Path
import shlex
import re
import subprocess
import sys
import tempfile


def runfile(pattern):
    roots = [os.environ.get("RUNFILES_DIR"), os.environ.get("TEST_SRCDIR"),
             sys.argv[0] + ".runfiles"]
    for root in roots:
        if root:
            matches = list(Path(root).glob(pattern))
            if len(matches) == 1:
                return matches[0].resolve()
    raise RuntimeError("missing or ambiguous FATE runfile: " + pattern)


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--input", type=Path, required=True)
    parser.add_argument("--reference", type=Path, required=True)
    parser.add_argument("--name", required=True)
    parser.add_argument("--comparison", default="diff")
    parser.add_argument("--fuzz", default="1")
    parser.add_argument("--shift", default="0")
    parser.add_argument("--target", default="0")
    parser.add_argument("--size-tolerance", default="0")
    parser.add_argument("--unit", default="2")
    parser.add_argument("--command-tail", default="")
    parser.add_argument("--stderr", type=Path)
    parser.add_argument("--checkasm", action="store_true")
    args = parser.parse_args()
    if args.checkasm:
        if not args.stderr:
            raise RuntimeError("Checkasm diagnostics are unavailable")
        diagnostics = args.stderr.read_text(errors="backslashreplace")
        if "checkasm: no tests to perform" in diagnostics:
            print("Checkasm has no implementation comparisons on this CPU")
            return 77
        if not re.search(r"checkasm: all [1-9][0-9]* tests passed", diagnostics):
            raise RuntimeError("Checkasm did not report completed comparisons")
    source = args.input.resolve()
    reference = args.reference.resolve()
    if not source.is_file() or not reference.is_file():
        # /dev/null is the intentional reference for CMP=null.
        if not source.is_file() or str(reference) != "/dev/null":
            raise RuntimeError("FATE input/reference is unavailable")
    script = runfile("*ffmpeg*/tests/fate-run.sh")
    with tempfile.TemporaryDirectory(prefix="ltest-fate-") as directory:
        work = Path(directory)
        (work / "tests/data/fate").mkdir(parents=True)
        for executable in ["fate_base64", "fate_tiny_psnr"]:
            tool = runfile("*/" + executable)
            name = "base64" if executable == "fate_base64" else "tiny_psnr"
            (work / "tests" / name).symlink_to(tool)
        command = ["sh", str(script), args.name, "", "", str(work),
                   "cat " + shlex.quote(str(source)) + args.command_tail, args.comparison,
                   str(reference), args.fuzz, "1", "frame+slice", "all",
                   args.shift, args.target, args.size_tolerance, args.unit]
        result = subprocess.run(command, cwd=work)
        if result.returncode:
            # FATE emits its comparison diagnostic on stdout. Retain stderr
            # too, since it distinguishes a comparator error from a mismatch.
            for path in (work / "tests/data/fate").glob("*.err"):
                sys.stderr.buffer.write(path.read_bytes())
        return result.returncode if result.returncode in (0, 1) else 2


if __name__ == "__main__":
    try:
        sys.exit(main())
    except (OSError, RuntimeError) as error:
        print("FATE infrastructure error:", error, file=sys.stderr)
        sys.exit(2)
