#!/usr/bin/env python3
"""Runs seeded bot nights of Last Orders headless and collects telemetry.

Each night is one Godot process (`--autoplay --bot=<policy> --seed=<n>
--runs=1 --telemetry=<file>`), run headless with `--fixed-fps 60` so the game
simulates as fast as the CPU allows and every frame is the same length. The
same seeds are used for every policy, so policies are compared on the same
maps. Records are appended to one JSON-lines file; a night that crashes or
times out still gets a record (outcome "crash" or "timeout").

Usage:
    python3 tools/batch/run_batch.py --nights 20 --policies novice,average,skilled \
        --out production/qa/batch/data/baseline.jsonl
    python3 tools/batch/run_batch.py --nights 10 --policies skilled --route-policy safe ...

Options are listed by --help. At most 2 processes run at once by default
(the machine is shared). Python 3.8+, standard library only.
"""
from __future__ import annotations

import argparse
import json
import os
import queue
import subprocess
import sys
import time
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

REPO = Path(__file__).resolve().parents[2]
DEFAULT_GODOT = os.environ.get("GODOT", "/tmp/godot-bin/Godot_v4.7.2-stable_linux.x86_64")
POLICIES = ("novice", "average", "skilled", "oracle")
ROUTES = ("safe", "greedy", "mixed")


def night_args(policy: str, seed: int, telemetry: str, route: str = "", sim_seconds: int = 1800,
               watchdog: int = 240, extra: list[str] | None = None) -> list[str]:
    """The user arguments (after `--`) for one bot night."""
    args = ["--autoplay", f"--bot={policy}", f"--seed={seed}", "--runs=1",
            f"--seconds={sim_seconds}", f"--watchdog={watchdog}", f"--telemetry={telemetry}"]
    if route:
        args.append(f"--route-policy={route}")
    args += list(extra or [])
    return args


def plan(policies: list[str], nights: int, seed_base: int, routes: list[str]) -> list[dict]:
    """Every (policy, route, seed) job, seeds shared across policies and routes."""
    jobs = []
    for i in range(nights):
        for route in routes:
            for p in policies:
                jobs.append({"policy": p, "route": route, "seed": seed_base + i})
    return jobs


def fallback_record(job: dict, outcome: str, note: str) -> dict:
    """A record for a night that produced none (crash or wall-clock timeout)."""
    return {"schema": 1, "seed": job["seed"], "policy": job["policy"], "route_policy": job["route"] or "",
            "outcome": outcome, "act": 0, "row": 0, "rooms": [], "nodes": [], "stuck": note,
            "dmg_by_enemy": {}, "dmg_by_attack": {}, "killer": "", "killing_attack": ""}


def run_one(job: dict, godot: str, out: Path, logs: Path, slot: int, wall_timeout: int,
            sim_seconds: int, watchdog: int, extra: list[str], project: Path = REPO) -> dict:
    tmp = logs / f"night_{job['policy']}_{job['route'] or 'default'}_{job['seed']}.jsonl"
    if tmp.exists():
        tmp.unlink()
    env = dict(os.environ)
    env["XDG_DATA_HOME"] = f"/tmp/xdg-proof-kit-batch-{slot}"
    cmd = [godot, "--headless", "--path", str(project), "--fixed-fps", "60", "--"] + night_args(
        job["policy"], job["seed"], str(tmp), job["route"], sim_seconds, watchdog, extra)
    log_path = logs / f"night_{job['policy']}_{job['route'] or 'default'}_{job['seed']}.log"
    t0 = time.time()
    outcome_note = ""
    try:
        with open(log_path, "w") as lf:
            proc = subprocess.run(cmd, stdout=lf, stderr=subprocess.STDOUT, timeout=wall_timeout, cwd=str(project))
        rc = proc.returncode
    except subprocess.TimeoutExpired:
        rc = -999
        outcome_note = "wall timeout"
    wall = time.time() - t0
    rec = None
    if tmp.exists():
        lines = [line for line in tmp.read_text().splitlines() if line.strip()]
        if lines:
            rec = json.loads(lines[-1])
        tmp.unlink()
    if rec is None:
        rec = fallback_record(job, "timeout" if rc == -999 else "crash", outcome_note or f"exit {rc}, no record")
    text = log_path.read_text(errors="replace")
    rec["script_errors"] = text.count("SCRIPT ERROR")
    rec["wall_s"] = round(wall, 1)
    rec["log"] = str(log_path)
    with open(out, "a") as f:
        f.write(json.dumps(rec) + "\n")
    return rec


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--nights", type=int, default=20, help="nights per policy and route (default 20)")
    ap.add_argument("--policies", default="novice,average,skilled")
    ap.add_argument("--route-policy", default="", help="comma list of safe,greedy,mixed; empty = each policy's own")
    ap.add_argument("--seed-base", type=int, default=1000)
    ap.add_argument("--jobs", type=int, default=2, help="parallel processes (max 2 on the shared machine)")
    ap.add_argument("--out", default="production/qa/batch/data/batch.jsonl")
    ap.add_argument("--logs", default="/tmp/proof-kit-batch-logs")
    ap.add_argument("--godot", default=DEFAULT_GODOT)
    ap.add_argument("--project", default=str(REPO), help="Godot project to run (e.g. a snapshot of HEAD)")
    ap.add_argument("--wall-timeout", type=int, default=600, help="real seconds before a night is killed")
    ap.add_argument("--sim-seconds", type=int, default=1800, help="game seconds before a night is called a timeout")
    ap.add_argument("--watchdog", type=int, default=240, help="game seconds one scene may last")
    ap.add_argument("--extra", default="", help="extra user args, space separated (e.g. '--class=hedge_witch')")
    a = ap.parse_args(argv)
    policies = [p for p in a.policies.split(",") if p]
    for p in policies:
        if p not in POLICIES:
            ap.error(f"unknown policy {p}")
    routes = [r for r in a.route_policy.split(",") if r] or [""]
    for r in routes:
        if r and r not in ROUTES:
            ap.error(f"unknown route policy {r}")
    jobs_n = max(1, min(a.jobs, 2))
    out = (REPO / a.out) if not os.path.isabs(a.out) else Path(a.out)
    out.parent.mkdir(parents=True, exist_ok=True)
    logs = Path(a.logs)
    logs.mkdir(parents=True, exist_ok=True)
    extra = [x for x in a.extra.split(" ") if x]
    jobs = plan(policies, a.nights, a.seed_base, routes)
    print(f"batch: project {a.project}", flush=True)
    print(f"batch: {len(jobs)} nights, {jobs_n} at a time, out {out}", flush=True)
    t0 = time.time()
    done = 0

    slots: queue.Queue = queue.Queue()
    for s in range(jobs_n):
        slots.put(s)

    def work(ij: tuple[int, dict]) -> dict:
        _, job = ij
        slot = slots.get()  # a private save folder per running process
        try:
            return run_one(job, a.godot, out, logs, slot, a.wall_timeout, a.sim_seconds, a.watchdog, extra, Path(a.project))
        finally:
            slots.put(slot)

    with ThreadPoolExecutor(max_workers=jobs_n) as pool:
        for rec in pool.map(work, list(enumerate(jobs))):
            done += 1
            mins = (time.time() - t0) / 60.0
            print(f"[{done}/{len(jobs)}] {rec['policy']:7s} seed {rec['seed']} {rec['outcome']:8s} "
                  f"act {rec.get('act')} row {rec.get('row')} killer {rec.get('killer', '')} "
                  f"({rec.get('wall_s')} s; {done / max(mins, 1e-6):.1f} nights/min)", flush=True)
    print(f"batch done in {(time.time() - t0) / 60.0:.1f} min", flush=True)
    return 0


if __name__ == "__main__":
    sys.exit(main())
