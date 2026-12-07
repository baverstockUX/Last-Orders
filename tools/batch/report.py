#!/usr/bin/env python3
"""Aggregates batch bot telemetry (JSON lines from run_batch.py) into markdown.

Usage:
    python3 tools/batch/report.py production/qa/batch/data/a.jsonl [more.jsonl ...] \
        --title "Baseline" --out production/qa/batch/baseline.md
    python3 tools/batch/report.py after.jsonl --compare baseline.jsonl --out after.md

Depth is (act - 1) * ROWS_PER_ACT + row, so the Act 1 boss (row 8) is depth 8
and beating the Act 3 boss is depth 24. Standard library only.
"""
from __future__ import annotations

import argparse
import json
import statistics
import sys
from collections import Counter, defaultdict
from pathlib import Path

ROWS_PER_ACT = 8
POLICY_ORDER = ["novice", "average", "skilled"]
FAILED = ("stuck", "crash", "timeout")


def load(paths: list[str]) -> list[dict]:
    """Every record in the given JSON-lines files (blank lines skipped)."""
    out = []
    for p in paths:
        for line in Path(p).read_text().splitlines():
            if line.strip():
                out.append(json.loads(line))
    return out


def depth(rec: dict) -> int:
    """How far a night got: (act - 1) * ROWS_PER_ACT + row."""
    return max(0, (int(rec.get("act", 1) or 1) - 1) * ROWS_PER_ACT + int(rec.get("row", 0) or 0))


def finished(recs: list[dict]) -> list[dict]:
    """Records of nights that ended in death or victory (not stuck, crash, timeout)."""
    return [r for r in recs if r.get("outcome") in ("death", "victory")]


def rate(n: int, d: int) -> float:
    return (n / d) if d else 0.0


def pct(x: float) -> str:
    return f"{x * 100:.0f}%"


def median(xs: list[float]) -> float:
    return float(statistics.median(xs)) if xs else 0.0


def mean(xs: list[float]) -> float:
    return float(statistics.fmean(xs)) if xs else 0.0


def policy_summary(recs: list[dict]) -> dict:
    """Per policy: nights, finished, wins, win rate, median depth, Act 1 death share."""
    by = defaultdict(list)
    for r in recs:
        by[r.get("policy", "?")].append(r)
    out = {}
    for pol, rs in by.items():
        fin = finished(rs)
        wins = sum(1 for r in fin if r["outcome"] == "victory")
        deaths = [r for r in fin if r["outcome"] == "death"]
        a1 = sum(1 for r in deaths if int(r.get("act", 1)) == 1)
        bosses = [room for r in rs for room in r.get("rooms", []) if room.get("kind") == "boss" and int(room.get("act", 0)) == 1]
        out[pol] = {
            "nights": len(rs), "finished": len(fin), "wins": wins, "win_rate": rate(wins, len(fin)),
            "median_depth": median([depth(r) for r in fin]),
            "act1_death_share": rate(a1, len(deaths)), "deaths": len(deaths),
            "boss1_reached": rate(sum(1 for r in fin if depth(r) >= ROWS_PER_ACT), len(fin)),
            "act2_reached": rate(sum(1 for r in fin if int(r.get("act", 1)) >= 2), len(fin)),
            "failed": len(rs) - len(fin),
            "boss1_fights": len(bosses), "boss1_wins": sum(1 for b in bosses if b.get("cleared", True)),
            "boss1_win_rate": rate(sum(1 for b in bosses if b.get("cleared", True)), len(bosses)),
            "hp_lost_act1": mean([sum(int(x.get("hp_lost", 0)) for x in r.get("rooms", []) if int(x.get("act", 0)) == 1) for r in fin]),
        }
    return out


def death_causes(recs: list[dict], key: str = "killer") -> list[tuple[str, int]]:
    """Killers (or killing attacks with key='killing_attack') ranked by deaths."""
    c = Counter(str(r.get(key) or "unknown") for r in recs if r.get("outcome") == "death")
    return c.most_common()


def death_rows(recs: list[dict]) -> list[tuple[str, int]]:
    """Where nights ended in death, as 'A<act> R<row>', ranked."""
    c = Counter(f"A{r.get('act')} R{r.get('row')}" for r in recs if r.get("outcome") == "death")
    return c.most_common()


def rooms(recs: list[dict]) -> list[dict]:
    out = []
    for r in recs:
        for room in r.get("rooms", []):
            x = dict(room)
            x["policy"] = r.get("policy", "?")
            out.append(x)
    return out


def hp_by_act1_row(recs: list[dict]) -> dict:
    """Act 1 combat rooms grouped by row: count, mean and max HP lost, mean share of HP on entry."""
    by = defaultdict(list)
    for room in rooms(recs):
        if int(room.get("act", 0)) == 1:
            by[int(room.get("row", 0))].append(room)
    out = {}
    for row in sorted(by):
        rs = by[row]
        lost = [int(x.get("hp_lost", 0)) for x in rs]
        share = [int(x.get("hp_lost", 0)) / max(1, int(x.get("hp_in", 1))) for x in rs]
        out[row] = {"rooms": len(rs), "mean": mean(lost), "max": max(lost), "mean_share": mean(share),
                    "deaths": sum(1 for x in rs if not x.get("cleared", True))}
    return out


def worst_rooms(recs: list[dict], act: int = 1, top: int = 10, min_n: int = 3) -> list[tuple[str, int, float, int, int]]:
    """Room ids in an act by mean HP lost: (id, visits, mean lost, max lost, deaths)."""
    by = defaultdict(list)
    for room in rooms(recs):
        if int(room.get("act", 0)) == act:
            by[str(room.get("room_id", "?"))].append(room)
    rows = []
    for rid, rs in by.items():
        if len(rs) < min_n:
            continue
        lost = [int(x.get("hp_lost", 0)) for x in rs]
        rows.append((rid, len(rs), mean(lost), max(lost), sum(1 for x in rs if not x.get("cleared", True))))
    rows.sort(key=lambda t: -t[2])
    return rows[:top]


def damage_sources(recs: list[dict], field: str = "dmg_by_attack", act: int | None = None) -> list[tuple[str, int]]:
    """Total HP lost per enemy or attack, all nights (act filter uses room data)."""
    c = Counter()
    if act is None:
        for r in recs:
            for k, v in (r.get(field) or {}).items():
                c[k] += int(v)
    else:
        for room in rooms(recs):
            if int(room.get("act", 0)) == act:
                for k, v in (room.get("dmg_by_enemy") or {}).items():
                    c[k] += int(v)
    return c.most_common()


def biggest_hits(recs: list[dict], top: int = 8) -> list[tuple[str, int, str]]:
    """The single rooms with the largest HP loss: (room id, hp lost, policy and seed)."""
    rows = []
    for r in recs:
        for room in r.get("rooms", []):
            rows.append((f"A{room.get('act')} R{room.get('row')} {room.get('room_id')}", int(room.get("hp_lost", 0)),
                         f"{r.get('policy')} seed {r.get('batch_seed', r.get('seed'))}", room.get("hp_in", 0)))
    rows.sort(key=lambda t: -t[1])
    return rows[:top]


TELL_LABELS = {
    "read": "tell read, evasion tried, still hit",
    "missed": "tell on screen, not read (skill roll)",
    "offscreen": "tell shown out of view",
    "no_tell": "no tell seen (contact or tell-less source)",
    "hazard": "room hazard",
}


def tell_breakdown(recs: list[dict], policy: str | None = None) -> list[tuple[str, int, float]]:
    """HP lost by what the bot saw before the hit: (class, HP, share)."""
    c = Counter()
    for r in recs:
        if policy and r.get("policy") != policy:
            continue
        for k, v in (r.get("dmg_by_tell") or {}).items():
            c[k] += int(v)
    total = sum(c.values())
    return [(k, v, rate(v, total)) for k, v in c.most_common()]


def attack_tells(recs: list[dict], top: int = 12) -> list[tuple[str, int, dict]]:
    """Top attacks by HP lost, each split by tell class: (attack, HP, {class: HP})."""
    by = defaultdict(Counter)
    for r in recs:
        for k, v in (r.get("dmg_by_attack_tell") or {}).items():
            what, _, tell = k.rpartition("|")
            by[what][tell] += int(v)
    rows = [(w, sum(c.values()), dict(c)) for w, c in by.items()]
    rows.sort(key=lambda t: -t[1])
    return rows[:top]


def relics_per_act(recs: list[dict]) -> dict:
    """Mean relics held at each act's end (or at death inside it), per act."""
    by = defaultdict(list)
    for r in finished(recs):
        for act, v in (r.get("relics_by_act") or {}).items():
            by[int(act)].append(int(v.get("count", 0)))
    return {a: (len(v), mean(v)) for a, v in sorted(by.items())}


def route_summary(recs: list[dict]) -> dict:
    """Per route policy: nights, win rate, median depth, gold earned, relics, elites."""
    by = defaultdict(list)
    for r in finished(recs):
        by[str(r.get("route_policy") or "?")].append(r)
    out = {}
    for route, rs in by.items():
        out[route] = {
            "nights": len(rs), "win_rate": rate(sum(1 for r in rs if r["outcome"] == "victory"), len(rs)),
            "median_depth": median([depth(r) for r in rs]),
            "gold": mean([int(r.get("gold_earned", 0)) for r in rs]),
            "relics": mean([len(r.get("relic_ids") or []) for r in rs]),
            "elites": mean([int(r.get("elites_fought", 0)) for r in rs]),
            "elites_beaten": mean([int(r.get("elites_beaten", 0)) for r in rs]),
            "boss1_reached": rate(sum(1 for r in rs if depth(r) >= ROWS_PER_ACT), len(rs)),
        }
    return out


def clear_times(recs: list[dict]) -> dict:
    """Median and 90th percentile seconds per cleared room kind."""
    by = defaultdict(list)
    for room in rooms(recs):
        if room.get("cleared", True):
            by[str(room.get("kind", "?"))].append(float(room.get("seconds", 0.0)))
    out = {}
    for k, v in sorted(by.items()):
        v.sort()
        out[k] = {"n": len(v), "median": median(v), "p90": v[min(len(v) - 1, int(len(v) * 0.9))]}
    return out


def roll_rates(recs: list[dict]) -> dict:
    """Crit and fumble rates of landed swings, and of checks and saves."""
    s = sum(int(r.get("swings", 0)) for r in recs)
    c = sum(int(r.get("checks", 0)) for r in recs)
    return {
        "swings": s, "crit_rate": rate(sum(int(r.get("crits", 0)) for r in recs), s),
        "fumble_rate": rate(sum(int(r.get("fumbles", 0)) for r in recs), s),
        "checks": c, "check_crit_rate": rate(sum(int(r.get("check_crits", 0)) for r in recs), c),
        "check_fumble_rate": rate(sum(int(r.get("check_fumbles", 0)) for r in recs), c),
        "luck_spent": mean([int(r.get("luck_spent", 0)) for r in recs]),
    }


def failures(recs: list[dict]) -> list[tuple[str, str]]:
    return [(f"{r.get('policy')} seed {r.get('batch_seed', r.get('seed'))} {r.get('outcome')}", str(r.get("stuck", "")))
            for r in recs if r.get("outcome") in FAILED]


def _ordered(keys) -> list[str]:
    ks = list(keys)
    return [k for k in POLICY_ORDER if k in ks] + sorted(k for k in ks if k not in POLICY_ORDER)


def render(recs: list[dict], title: str, notes: str = "") -> str:
    """The full markdown report for one batch."""
    L = [f"# {title}", ""]
    if notes:
        L += [notes, ""]
    ps = policy_summary(recs)
    L += [f"Nights: {len(recs)} ({len(finished(recs))} finished). Depth = (act - 1) x {ROWS_PER_ACT} + row; "
          f"the Act 1 boss is depth 8, a full win is depth 24.", "",
          "## Outcomes by policy", "",
          "| Policy | Nights | Win rate | Median depth | Reached Act 1 boss | Act 1 boss won | Reached Act 2 | Deaths in Act 1 | Not finished |",
          "|---|---|---|---|---|---|---|---|---|"]
    for p in _ordered(ps):
        s = ps[p]
        L.append(f"| {p} | {s['nights']} | {pct(s['win_rate'])} ({s['wins']}) | {s['median_depth']:.1f} | "
                 f"{pct(s['boss1_reached'])} | {s['boss1_wins']}/{s['boss1_fights']} | {pct(s['act2_reached'])} | {pct(s['act1_death_share'])} | {s['failed']} |")
    L += ["", "## Death causes", "", "| Killer | Deaths |", "|---|---|"]
    L += [f"| {k} | {n} |" for k, n in death_causes(recs)[:12]]
    L += ["", "| Killing attack | Deaths |", "|---|---|"]
    L += [f"| {k} | {n} |" for k, n in death_causes(recs, "killing_attack")[:12]]
    L += ["", "| Where nights ended | Deaths |", "|---|---|"]
    L += [f"| {k} | {n} |" for k, n in death_rows(recs)[:12]]
    L += ["", "## Act 1 HP lost per row (combat rooms)", "",
          "| Row | Rooms | Mean HP lost | Max HP lost | Mean share of HP on entry | Deaths in room |", "|---|---|---|---|---|---|"]
    for row, s in hp_by_act1_row(recs).items():
        L.append(f"| {row} | {s['rooms']} | {s['mean']:.1f} | {s['max']} | {pct(s['mean_share'])} | {s['deaths']} |")
    L += ["", "Worst Act 1 rooms (3+ visits):", "", "| Room | Visits | Mean HP lost | Max | Deaths |", "|---|---|---|---|---|"]
    L += [f"| {a} | {b} | {c:.1f} | {d} | {e} |" for a, b, c, d, e in worst_rooms(recs)]
    L += ["", "Biggest single-room losses:", "", "| Room | HP lost | HP on entry | Night |", "|---|---|---|---|"]
    L += [f"| {a} | {b} | {d} | {c} |" for a, b, c, d in biggest_hits(recs)]
    L += ["", "Act 1 damage by source (all policies):", "", "| Source | HP lost |", "|---|---|"]
    L += [f"| {k} | {v} |" for k, v in damage_sources(recs, act=1)[:12]]
    L += ["", "All damage by attack:", "", "| Enemy:attack | HP lost |", "|---|---|"]
    L += [f"| {k} | {v} |" for k, v in damage_sources(recs)[:15]]
    L += ["", "## Was it readable? HP lost by what the bot saw before the hit", "",
          "| Before the hit | HP lost | Share | novice share | skilled share |", "|---|---|---|---|---|"]
    nov = {k: sh for k, _, sh in tell_breakdown(recs, "novice")}
    ski = {k: sh for k, _, sh in tell_breakdown(recs, "skilled")}
    for k, v, sh in tell_breakdown(recs):
        L.append(f"| {TELL_LABELS.get(k, k)} | {v} | {pct(sh)} | {pct(nov.get(k, 0.0))} | {pct(ski.get(k, 0.0))} |")
    at = attack_tells(recs)
    if at:
        L += ["", "By attack (HP lost: read and still hit / not read / out of view / no tell):", "",
              "| Enemy:attack | HP lost | Read, still hit | Not read | Out of view | No tell |", "|---|---|---|---|---|---|"]
        for w, tot, c in at:
            L.append(f"| {w} | {tot} | {c.get('read', 0)} | {c.get('missed', 0)} | {c.get('offscreen', 0)} | {c.get('no_tell', 0)} |")
    L += ["", "## Relics held per act end", "", "| Act | Nights | Mean relics |", "|---|---|---|"]
    L += [f"| {a} | {n} | {m:.2f} |" for a, (n, m) in relics_per_act(recs).items()]
    L += ["", "## Routes: does greed pay?", "",
          "| Route policy | Nights | Win rate | Median depth | Reached Act 1 boss | Gold earned | Relics | Elites fought | Elites beaten |",
          "|---|---|---|---|---|---|---|---|---|"]
    for k, s in sorted(route_summary(recs).items()):
        L.append(f"| {k} | {s['nights']} | {pct(s['win_rate'])} | {s['median_depth']:.1f} | {pct(s['boss1_reached'])} | "
                 f"{s['gold']:.0f} | {s['relics']:.2f} | {s['elites']:.2f} | {s['elites_beaten']:.2f} |")
    L += ["", "## Room clear times (game seconds, cleared rooms)", "", "| Kind | Rooms | Median | 90th pct |", "|---|---|---|---|"]
    L += [f"| {k} | {s['n']} | {s['median']:.1f} | {s['p90']:.1f} |" for k, s in clear_times(recs).items()]
    rr = roll_rates(recs)
    L += ["", "## Rolls", "",
          f"Landed swings {rr['swings']}: crit {pct(rr['crit_rate'])}, fumble {pct(rr['fumble_rate'])}. "
          f"Checks and saves {rr['checks']}: natural 20 {pct(rr['check_crit_rate'])}, natural 1 {pct(rr['check_fumble_rate'])}. "
          f"Mean Luck spent per night {rr['luck_spent']:.2f}.", ""]
    fl = failures(recs)
    L += ["## Nights that did not finish", ""]
    L += [f"- {a}: {b}" for a, b in fl] if fl else ["None."]
    return "\n".join(L) + "\n"


def compare(before: list[dict], after: list[dict]) -> str:
    """Markdown table of per-policy change between two batches."""
    b, a = policy_summary(before), policy_summary(after)
    L = ["## Before and after", "",
         "| Policy | Win rate | Median depth | Reached Act 1 boss | Act 1 boss won | Reached Act 2 | Deaths in Act 1 | Act 1 HP lost per night |",
         "|---|---|---|---|---|---|---|---|"]
    for p in _ordered(set(b) | set(a)):
        x, y = b.get(p), a.get(p)
        if not x or not y:
            continue
        L.append(f"| {p} | {pct(x['win_rate'])} to {pct(y['win_rate'])} | {x['median_depth']:.1f} to {y['median_depth']:.1f} | "
                 f"{pct(x['boss1_reached'])} to {pct(y['boss1_reached'])} | "
                 f"{x['boss1_wins']}/{x['boss1_fights']} to {y['boss1_wins']}/{y['boss1_fights']} | "
                 f"{pct(x['act2_reached'])} to {pct(y['act2_reached'])} | {pct(x['act1_death_share'])} to {pct(y['act1_death_share'])} | "
                 f"{x['hp_lost_act1']:.0f} to {y['hp_lost_act1']:.0f} |")
    return "\n".join(L) + "\n"


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("files", nargs="+")
    ap.add_argument("--title", default="Batch report")
    ap.add_argument("--notes", default="")
    ap.add_argument("--compare", nargs="*", default=[], help="baseline files to compare against")
    ap.add_argument("--out", default="")
    a = ap.parse_args(argv)
    recs = load(a.files)
    md = render(recs, a.title, a.notes)
    if a.compare:
        md += "\n" + compare(load(a.compare), recs)
    if a.out:
        Path(a.out).parent.mkdir(parents=True, exist_ok=True)
        Path(a.out).write_text(md)
    else:
        sys.stdout.write(md)
    return 0


if __name__ == "__main__":
    sys.exit(main())
