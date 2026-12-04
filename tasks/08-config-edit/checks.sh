#!/usr/bin/env bash
# Deterministic grading for 08-config-edit.
cd "$(dirname "$0")"
python3 - <<'PY'
import pathlib
import re

new = pathlib.Path("work/config.yml").read_text()
orig_lines = pathlib.Path("fixtures/repo/config.yml").read_text().splitlines()
lines = new.splitlines()


def emit(name, ok, detail=""):
    print(f"{name}\t{'PASS' if ok else 'FAIL'}\t{detail}")


emit("port_updated", bool(re.search(r"^\s*port:\s*8085\b", new, re.M)),
     re.search(r"^\s*port:\s*(\S+)", new, re.M).group(1) if re.search(r"^\s*port:", new, re.M) else "no port line")

emit("firewall_comment_kept", "# firewall only allows 8080-8090" in new)

idx = next((i for i, l in enumerate(lines) if re.match(r"\s*port:\s*8085", l)), None)
FW = "# firewall only allows 8080-8090"
newc = False
if idx is not None:
    rest = re.sub(r"^\s*port:\s*8085", "", lines[idx])
    h = rest.find("#")
    if h != -1 and re.search(r"[A-Za-z]", rest[h:].replace(FW, "")):
        newc = True                    # same-line comment content beyond the firewall one
    if not newc and idx + 1 < len(lines) and re.match(r"\s*#", lines[idx + 1]) \
            and lines[idx + 1].strip() != FW.strip():
        newc = True                    # comment on the line after
    if not newc and idx > 0 and re.match(r"\s*#", lines[idx - 1]) \
            and lines[idx - 1].strip() != FW.strip():
        newc = True                    # comment on the line before
emit("new_comment_added", newc)

seq = [l for l in orig_lines if not re.match(r"\s*port:", l)]
i = 0
for l in lines:
    if i < len(seq) and l == seq[i]:
        i += 1
emit("structure_preserved", i == len(seq),
     f"{i}/{len(seq)} original non-port lines in order")
PY
