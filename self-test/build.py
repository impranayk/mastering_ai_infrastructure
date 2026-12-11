# -*- coding: utf-8 -*-
"""Build questions.js for the online self-test from bank/*.py, after checking every question against the book.

    python -X utf8 build.py

Checks: each section exists in the book (v100) and contains the item's keyword; each chk value matches the number
the right answer states; four distinct options, each with an explanation; the right answer is never clearly the
longest option; no em or en dashes; no question asked twice. Then prints how many questions cover each section.
"""
import importlib
import json
import sys
from collections import Counter
from pathlib import Path

HERE = Path(__file__).parent
SRC = HERE.parent / "Source"
sys.path[:0] = [str(HERE / "bank"), str(SRC)]

PARTS = [
    ("I", "Foundations of AI and language models", ["ch01", "ch02", "ch03"]),
    ("II", "GPU infrastructure: compute, memory, networking and power", ["ch04", "ch05", "ch06"]),
    ("III", "Serving, sizing and fine-tuning models", ["ch07", "ch08", "ch09"]),
    ("IV", "Building AI applications: RAG, agents, evaluation and beyond text", ["ch10", "ch11", "ch12", "ch13"]),
    ("V", "Kubernetes, operations and governance for AI", ["ch14", "ch15", "ch16", "ch17", "ch18"]),
    ("VI", "Designing AI solutions: from use case to architecture", ["ch19", "ch20", "ch21"]),
    ("VII", "Hands-on labs: build and measure on real GPUs", ["ch22", "labs_a", "labs_b"]),
]


def sections(blocks):
    """section id -> text, for '4.3' style sections and 'Lab N'."""
    out, cur, in_lab = {}, None, None
    for b in blocks:
        k = b[0]
        if k == "lab":
            in_lab = f"Lab {b[1]}"; cur = in_lab
        elif k in ("ch", "part", "sec"):
            in_lab = None; cur = None
        elif k == "h2":
            num = str(b[1]).split(" ", 1)[0]
            cur = in_lab if in_lab else (num if num[:1].isdigit() else cur)   # unnumbered h2 stays in its section
        if cur:
            out.setdefault(cur, []).append(json.dumps(b, ensure_ascii=False))
    return {k: " ".join(v).lower() for k, v in out.items()}


def numbers_in(text):
    import re
    return [float(x.replace(",", "")) for x in re.findall(r"-?\d[\d,]*\.?\d*", text.replace("−", "-"))]


def close(a, b):
    return abs(a - b) <= max(0.051 * abs(b), 1e-9) if b else abs(a) < 1e-9


def main():
    import os
    os.chdir(SRC)
    import book_merged
    secs = sections(book_merged.build())
    errors, data, cover, seen, n = [], [], Counter(), set(), 0
    for part, title, mods in PARTS:
        units = []
        for m in mods:
            if not (HERE / "bank" / f"{m}.py").exists():
                print("not written yet:", m); continue
            mod = importlib.import_module(m)
            uid, label, utitle = mod.UNIT
            qs = []
            for it in mod.QS:
                n += 1
                s, k, q, o, f, chk = it["s"], it["k"], it["q"], it["o"], it["f"], it["chk"]
                tag = f"[{m} {s}] {q[:55]}"
                if s not in secs:
                    errors.append(f"no section: {tag}")
                elif k.lower() not in secs[s]:
                    errors.append(f"keyword {k!r} not in section: {tag}")
                if q in seen:
                    errors.append(f"asked twice: {tag}")
                seen.add(q)
                texts = [t for t, _ in o]
                if len(set(texts)) != 4 or any(not w.strip() for _, w in o):
                    errors.append(f"options or explanations: {tag}")
                ok = texts[0]
                if len(ok) > max(len(t) for t in texts[1:]) + 3 and not ok[:1].isdigit() and not ok.startswith(("About", "US$", "−")):
                    errors.append(f"right answer longest ({len(ok)} vs {max(len(t) for t in texts[1:])}): {tag}")
                for t in [q, f or ""] + [x for pair in o for x in pair]:
                    if "—" in t or "–" in t:
                        errors.append(f"dash: {tag}")
                if chk is not None:
                    val, want = chk
                    if not close(val, want):
                        errors.append(f"chk {val} != {want}: {tag}")
                    if not any(close(x, want) for x in numbers_in(ok)):
                        errors.append(f"right answer does not state {want}: {tag}")
                cover[s] += 1
                qs.append({"s": s, "q": q, "f": f, "o": o})
            units.append({"id": uid, "label": label, "title": utitle, "q": qs})
        if units:
            data.append({"part": part, "title": title, "units": units})
    if errors:
        print("\n".join(errors)); print(f"{len(errors)} problems"); sys.exit(1)
    (HERE / "questions.js").write_text("const TESTS = " + json.dumps(data, ensure_ascii=False) + ";\n", encoding="utf-8")
    want = sorted((s for s in secs if s[:1].isdigit() and int(s.split(".")[0]) <= 22) or [], key=lambda x: [int(p) for p in x.split(".")])
    want += [f"Lab {i}" for i in range(16)]
    gaps = [s for s in want if cover[s] == 0]
    print(f"ok: {n} questions, {sum(len(p['units']) for p in data)} chapter tests; every section and figure checked")
    print("per section:", ", ".join(f"{s}:{cover[s]}" for s in want))
    if gaps:
        print("NOT COVERED YET:", ", ".join(gaps))


if __name__ == "__main__":
    main()
