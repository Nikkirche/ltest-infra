"""Read the example blocks in the pinned Linux man-pages tarball."""
import re
import sys
import tarfile
from pathlib import Path


MAIN = re.compile(r"^(?:int +)?main *\([^\n]*\)\n\{\n.*?^\}", re.M | re.S)


def examples(archive):
    with tarfile.open(archive, "r|xz") as tar:
        for member in tar:
            path = Path(member.name)
            if not member.isfile() or path.parent.parent.name != "man":
                continue
            page = tar.extractfile(member).read().decode()
            marked = re.findall(r'SRC BEGIN \(([^)]+)\)(.*?)SRC END', page, re.S)
            for name, body in marked:
                yield f"{path.name}/{name}", body.split(".EX\n")[1].split("\n.EE")[0]
            if not marked:
                blocks = re.findall(r"^\.EX\n(.*?)^\.EE$", page, re.M | re.S)
                programs = [b for b in blocks if MAIN.search(b)]
                for i, body in enumerate(programs, 1):
                    yield f"{path.name}/unmarked{i}.c", body


def source(body):
    # The pinned pages use only these roff escapes inside C displays.
    body = "\n".join(line for line in body.splitlines() if not line.startswith('.\\"'))
    escapes = {"&": "", "-": "-", "[aq]": "'", "[rs]": "\\", "[ti]": "~", "[ha]": "^"}
    return re.sub(r"\\(\[\w+\]|.)", lambda m: escapes[m[1]], body) + "\n"


if __name__ == "__main__":
    if sys.argv[1] == "--return-main":
        text = Path(sys.argv[2]).read_text()
        main = MAIN.search(text)
        end = "    exit(EXIT_SUCCESS);\n}"
        if not main or not main[0].endswith(end):
            sys.exit("Expected a final successful exit in main")
        Path(sys.argv[3]).write_text(text[:main.end() - len(end)] +
                                     "    return EXIT_SUCCESS;\n}" + text[main.end():])
        sys.exit(0)

    root = Path(sys.argv[2])
    expected = set(sys.argv[3:])
    for name, body in examples(sys.argv[1]):
        expected.remove(name)
        path = root / name
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(source(body))
    if expected:
        sys.exit(f"Missing upstream examples: {sorted(expected)}")
