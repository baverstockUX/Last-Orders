"""Unit tests for tools/batch/report.py and run_batch.py helpers.

Run from the repo root:  python3 -m unittest discover -s tools/batch/tests -v
"""
import json
import os
import sys
import tempfile
import unittest

sys.path.insert(0, os.path.join(os.path.dirname(__file__), ".."))

import report  # noqa: E402
import run_batch  # noqa: E402


def rec(policy="average", outcome="death", act=1, row=4, killer="cellar_grunt", attack="cellar_grunt:club_lunge",
        route="mixed", rooms=None, **kw):
    r = {"policy": policy, "outcome": outcome, "act": act, "row": row, "killer": killer if outcome == "death" else "",
         "killing_attack": attack if outcome == "death" else "", "route_policy": route, "rooms": rooms or [],
         "relic_ids": [], "relics_by_act": {}, "gold_earned": 0, "elites_fought": 0, "elites_beaten": 0,
         "swings": 0, "crits": 0, "fumbles": 0, "checks": 0, "check_crits": 0, "check_fumbles": 0, "luck_spent": 0}
    r.update(kw)
    return r


def room(act=1, row=1, lost=10, hp_in=100, cleared=True, rid="a1_x", kind="fight", seconds=12.0, by=None):
    return {"act": act, "row": row, "hp_lost": lost, "hp_in": hp_in, "cleared": cleared, "room_id": rid,
            "kind": kind, "seconds": seconds, "dmg_by_enemy": by or {}}


class DepthTests(unittest.TestCase):
    def test_act1_boss_is_depth_8(self):
        self.assertEqual(report.depth({"act": 1, "row": 8}), 8)

    def test_act3_boss_is_depth_24(self):
        self.assertEqual(report.depth({"act": 3, "row": 8}), 24)

    def test_missing_fields_are_zero(self):
        self.assertEqual(report.depth({}), 0)


class PolicySummaryTests(unittest.TestCase):
    def test_win_rate_and_median_depth(self):
        recs = [rec(row=2), rec(row=6), rec(outcome="victory", act=3, row=8), rec(policy="novice", row=1)]
        s = report.policy_summary(recs)
        self.assertEqual(s["average"]["nights"], 3)
        self.assertAlmostEqual(s["average"]["win_rate"], 1 / 3)
        self.assertEqual(s["average"]["median_depth"], 6)
        self.assertEqual(s["novice"]["wins"], 0)

    def test_act1_boss_win_rate(self):
        recs = [rec(rooms=[room(row=8, kind="boss", cleared=False)]), rec(act=2, row=1, rooms=[room(row=8, kind="boss")])]
        s = report.policy_summary(recs)["average"]
        self.assertEqual((s["boss1_wins"], s["boss1_fights"]), (1, 2))
        self.assertEqual(s["boss1_win_rate"], 0.5)

    def test_failed_nights_excluded_from_rates(self):
        s = report.policy_summary([rec(outcome="stuck"), rec(outcome="victory", act=3, row=8)])
        self.assertEqual(s["average"]["win_rate"], 1.0)
        self.assertEqual(s["average"]["failed"], 1)

    def test_act1_death_share(self):
        s = report.policy_summary([rec(act=1), rec(act=1), rec(act=2, row=3), rec(outcome="victory", act=3, row=8)])
        self.assertAlmostEqual(s["average"]["act1_death_share"], 2 / 3)


class DeathTests(unittest.TestCase):
    def test_causes_ranked(self):
        recs = [rec(killer="a"), rec(killer="b"), rec(killer="b"), rec(outcome="victory")]
        self.assertEqual(report.death_causes(recs), [("b", 2), ("a", 1)])

    def test_missing_killer_is_unknown(self):
        self.assertEqual(report.death_causes([rec(killer="")]), [("unknown", 1)])

    def test_death_rows(self):
        self.assertEqual(report.death_rows([rec(act=1, row=6), rec(act=1, row=6)]), [("A1 R6", 2)])


class RoomTests(unittest.TestCase):
    def test_hp_by_act1_row(self):
        recs = [rec(rooms=[room(row=1, lost=10), room(row=1, lost=30, hp_in=60, cleared=False), room(act=2, row=1, lost=99)])]
        s = report.hp_by_act1_row(recs)
        self.assertEqual(list(s), [1])
        self.assertEqual(s[1]["rooms"], 2)
        self.assertEqual(s[1]["mean"], 20)
        self.assertEqual(s[1]["max"], 30)
        self.assertEqual(s[1]["deaths"], 1)
        self.assertAlmostEqual(s[1]["mean_share"], (0.1 + 0.5) / 2)

    def test_worst_rooms_needs_min_visits(self):
        recs = [rec(rooms=[room(rid="a", lost=50)]), rec(rooms=[room(rid="b", lost=5)] * 3)]
        self.assertEqual([r[0] for r in report.worst_rooms(recs)], ["b"])

    def test_damage_sources_by_act(self):
        recs = [rec(rooms=[room(by={"grunt": 5}), room(act=2, by={"grunt": 50})], dmg_by_attack={"grunt:x": 55})]
        self.assertEqual(report.damage_sources(recs, act=1), [("grunt", 5)])
        self.assertEqual(report.damage_sources(recs), [("grunt:x", 55)])

    def test_clear_times_skip_uncleared(self):
        recs = [rec(rooms=[room(seconds=10), room(seconds=20), room(seconds=99, cleared=False)])]
        self.assertEqual(report.clear_times(recs)["fight"]["median"], 15)
        self.assertEqual(report.clear_times(recs)["fight"]["n"], 2)


class RouteAndRollTests(unittest.TestCase):
    def test_route_summary(self):
        recs = [rec(route="greedy", gold_earned=100, relic_ids=["a", "b"], elites_fought=2),
                rec(route="safe", gold_earned=40), rec(route="greedy", outcome="victory", act=3, row=8, gold_earned=200)]
        s = report.route_summary(recs)
        self.assertEqual(s["greedy"]["nights"], 2)
        self.assertEqual(s["greedy"]["gold"], 150)
        self.assertEqual(s["greedy"]["relics"], 1)
        self.assertEqual(s["greedy"]["win_rate"], 0.5)
        self.assertEqual(s["safe"]["elites"], 0)

    def test_relics_per_act(self):
        recs = [rec(relics_by_act={"1": {"count": 1}, "2": {"count": 3}}), rec(relics_by_act={"1": {"count": 0}})]
        self.assertEqual(report.relics_per_act(recs), {1: (2, 0.5), 2: (1, 3.0)})

    def test_roll_rates(self):
        r = report.roll_rates([rec(swings=20, crits=1, fumbles=2, checks=10, check_crits=1)])
        self.assertAlmostEqual(r["crit_rate"], 0.05)
        self.assertAlmostEqual(r["fumble_rate"], 0.1)
        self.assertAlmostEqual(r["check_crit_rate"], 0.1)

    def test_roll_rates_empty_is_zero(self):
        self.assertEqual(report.roll_rates([])["crit_rate"], 0.0)


class TellTests(unittest.TestCase):
    def test_tell_breakdown_shares(self):
        recs = [rec(dmg_by_tell={"read": 30, "no_tell": 10}), rec(policy="novice", dmg_by_tell={"missed": 60})]
        rows = report.tell_breakdown(recs)
        self.assertEqual(rows[0], ("missed", 60, 0.6))
        self.assertEqual(dict((k, v) for k, v, _ in rows), {"missed": 60, "read": 30, "no_tell": 10})

    def test_tell_breakdown_by_policy(self):
        recs = [rec(dmg_by_tell={"read": 30}), rec(policy="novice", dmg_by_tell={"missed": 60})]
        self.assertEqual(report.tell_breakdown(recs, "average"), [("read", 30, 1.0)])

    def test_attack_tells_split(self):
        recs = [rec(dmg_by_attack_tell={"w:sweep|read": 30, "w:sweep|missed": 10, "g:lunge|read": 5})]
        rows = report.attack_tells(recs)
        self.assertEqual(rows[0], ("w:sweep", 40, {"read": 30, "missed": 10}))
        self.assertEqual(len(rows), 2)

    def test_tell_breakdown_without_data_is_empty(self):
        self.assertEqual(report.tell_breakdown([rec()]), [])


class RenderTests(unittest.TestCase):
    def test_render_has_sections_and_no_em_dash(self):
        md = report.render([rec(rooms=[room()]), rec(policy="skilled", outcome="stuck", stuck="map locked")], "T")
        for h in ("## Outcomes by policy", "## Death causes", "## Act 1 HP lost per row", "## Routes", "## Rolls",
                  "map locked"):
            self.assertIn(h, md)
        self.assertNotIn("—", md)
        self.assertNotIn("--", md.replace("|---", ""))

    def test_compare_lists_both_values(self):
        md = report.compare([rec(row=2)], [rec(row=6)])
        self.assertIn("2.0 to 6.0", md)

    def test_load_reads_jsonl(self):
        with tempfile.NamedTemporaryFile("w", suffix=".jsonl", delete=False) as f:
            f.write(json.dumps(rec()) + "\n\n" + json.dumps(rec(policy="novice")) + "\n")
        try:
            self.assertEqual(len(report.load([f.name])), 2)
        finally:
            os.unlink(f.name)


class RunBatchTests(unittest.TestCase):
    def test_plan_shares_seeds_across_policies(self):
        jobs = run_batch.plan(["novice", "skilled"], 2, 100, [""])
        self.assertEqual(len(jobs), 4)
        self.assertEqual(sorted({j["seed"] for j in jobs}), [100, 101])
        self.assertEqual([j["policy"] for j in jobs if j["seed"] == 100], ["novice", "skilled"])

    def test_plan_crosses_routes(self):
        self.assertEqual(len(run_batch.plan(["average"], 3, 1, ["safe", "greedy"])), 6)

    def test_night_args(self):
        a = run_batch.night_args("skilled", 7, "/tmp/x.jsonl", "greedy", 900, 120, ["--class=hedge_witch"])
        self.assertIn("--autoplay", a)
        self.assertIn("--bot=skilled", a)
        self.assertIn("--seed=7", a)
        self.assertIn("--runs=1", a)
        self.assertIn("--route-policy=greedy", a)
        self.assertIn("--watchdog=120", a)
        self.assertEqual(a[-1], "--class=hedge_witch")

    def test_night_args_without_route(self):
        self.assertFalse(any(x.startswith("--route-policy") for x in run_batch.night_args("novice", 1, "t")))

    def test_fallback_record_is_reportable(self):
        r = run_batch.fallback_record({"policy": "novice", "route": "", "seed": 3}, "crash", "exit 1")
        self.assertEqual(r["outcome"], "crash")
        self.assertEqual(report.policy_summary([r])["novice"]["failed"], 1)


if __name__ == "__main__":
    unittest.main()
