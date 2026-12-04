#!/usr/bin/env python3
"""Aggregate benchmark runs: per-task table, fault rates, paired stats.

Infra-failed cells (nonzero exit code with no real result — API rate limits,
timeouts) are excluded and reported, never silently counted as faults.
"""
import json
import math
import pathlib
import sys


def load(resdir):
    runs, infra = [], []
    for f in sorted(pathlib.Path(resdir).glob("*_[AB]_[0-9].json")):
        try:
            j = json.loads(f.read_text())
            if not isinstance(j, dict) or "task" not in j:
                continue
        except Exception:
            continue
        if j.get("exit_code") not in (0, None):
            try:
                cj = json.loads((f.parent / (f.stem + ".claude.json")).read_text())
                res = cj.get("result") or ""
            except Exception:
                res = ""
            if not res or res.startswith("API Error"):
                infra.append((j["task"], j["arm"], j["repeat"]))
                continue
        runs.append(j)
    return runs, infra


def sign_test_p(deltas):
    pos = sum(1 for d in deltas if d > 0)
    neg = sum(1 for d in deltas if d < 0)
    n = pos + neg
    if n == 0:
        return pos, neg, None
    p = min(1.0, 2 * sum(math.comb(n, k) for k in range(min(pos, neg) + 1)) / 2 ** n)
    return pos, neg, p


def main(resdir):
    runs, infra = load(resdir)
    if not runs:
        print(f"no run JSONs in {resdir}")
        sys.exit(1)

    tasks = sorted({r["task"] for r in runs})
    lines = [
        "# Benchmark summary",
        "",
        f"- run dir: `{resdir}`",
        f"- valid runs: {len(runs)} (A {sum(1 for r in runs if r['arm'] == 'A')}, "
        f"B {sum(1 for r in runs if r['arm'] == 'B')})",
        f"- infra-failed cells excluded (rate-limit/timeout): {len(infra)}"
        + (f" → {infra}" if infra else ""),
        "",
        "| task | arm A | arm B | Δ(B−A) | A faults | B faults | A time | B time |",
        "|---|---|---|---|---|---|---|---|",
    ]

    def faults(rs):
        return sum(1 for r in rs for v in (r.get("checks") or {}).values() if not v)

    deltas, fa, fb, na, nb = [], 0, 0, 0, 0
    for t in tasks:
        row = {}
        for arm in ("A", "B"):
            rs = [r for r in runs if r["task"] == t and r["arm"] == arm]
            if not rs:
                continue
            prs = [r["pass_rate"] for r in rs if r["pass_rate"] is not None]
            row[arm] = {
                "pr": sum(prs) / len(prs) if prs else None,
                "fl": faults(rs),
                "n": len(rs),
                "t": sum(r["duration_s"] for r in rs) / len(rs),
            }
        a, b = row.get("A"), row.get("B")
        if a and b and a["pr"] is not None and b["pr"] is not None:
            d = b["pr"] - a["pr"]
            if d != 0:
                deltas.append(d)
            fa += a["fl"]; na += a["n"]
            fb += b["fl"]; nb += b["n"]
            lines.append(
                f"| {t} | {a['pr']:.1%} | {b['pr']:.1%} | {d:+.1%} | "
                f"{a['fl']}/{a['n']} | {b['fl']}/{b['n']} | "
                f"{a['t']:.0f}s | {b['t']:.0f}s |"
            )
        else:
            lines.append(f"| {t} | incomplete |")

    lines += ["", "## Fault rates (the primary statistic)", ""]
    if na and nb:
        ra, rb = fa / na, fb / nb
        lines.append(f"- **arm A: {fa} faults / {na} runs ({ra:.1%}) · "
                     f"arm B: {fb} faults / {nb} runs ({rb:.1%})**")
        pp = (fa + fb) / (na + nb)
        if pp > 0:
            se = math.sqrt(pp * (1 - pp) * (1 / na + 1 / nb))
            z = (ra - rb) / se if se else 0.0
            verdict = "p < 0.05" if abs(z) > 1.96 else "not significant"
            lines.append(f"- two-proportion z = {z:.2f} → {verdict}")

    pos, neg, p = sign_test_p(deltas)
    lines += ["", "## Paired per-task deltas (B − A)", ""]
    if p is not None:
        lines.append(f"- B better on {pos} tasks, A better on {neg} tasks")
        lines.append(f"- sign test p ≈ {p:.3f}"
                     + (" → **significant at 0.05**" if p < 0.05 else " → not significant"))
    else:
        lines.append("- no nonzero deltas (ceiling or floor effect — recalibrate difficulty)")

    lines += ["", "## Failed checks by arm", ""]
    for arm in ("A", "B"):
        fails = {}
        for r in runs:
            if r["arm"] == arm:
                for k, v in (r.get("checks") or {}).items():
                    if v is False:
                        fails[k] = fails.get(k, 0) + 1
        lines.append(f"- **arm {arm}**: "
                     + (", ".join(f"`{k}`×{n}" for k, n in sorted(fails.items())) or "none"))

    out = pathlib.Path(resdir) / "summary.md"
    out.write_text("\n".join(lines) + "\n")
    print("\n".join(lines))
    print(f"\nwritten: {out}")


if __name__ == "__main__":
    main(sys.argv[1] if len(sys.argv) > 1 else "results/latest")
