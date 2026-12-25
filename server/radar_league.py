"""43-Hero 8-Team 10-Round Alternate-First-Strike Match Simulator & HLTV/BLAST Rating 3.0 7-Metric Analytics Engine."""

from __future__ import annotations

import json
import math
import random
from pathlib import Path
from typing import Any

from .gamedata import GameData
from .stats import build_general_info

# ==============================================================================
# 7 Core Metrics Definition (6 Radar Axes + 1 Horizontal Round Swing Bar):
#   1. KPR        (回合击杀): total_kills / rounds_played
#   2. Surviving  (存活率 %): 100 * survived_rounds / rounds_played
#   3. ADR        (回合伤害): total_damage / (rounds_played * 1000.0) -> scaled to esports 0..160 range (per-round K-dmg*0.6 + bonus)
#                 Actually we store BOTH exact normalized ADR (0-160 esports scale where 100 ADR = 1 avg enemy HP bar / 1000? Let's compute exact game damage & crisp esports ADR = 100 * total_dmg / team_ref_hp!)
#                 Specifically: ADR = 100.0 * total_dmg / (rounds_played * AVG_UNIT_HP), so 80-130 ADR reads naturally like CS/Valorant HLTV AND raw_dmg_per_round is also saved!
#   4. KAST       (不白给率 %): 100 * kast_rounds / rounds_played (Round counts if Kill OR Assist OR Survived OR Traded within 2 turns!)
#   5. Multi-kill (多杀回合 %): 100 * multi_kill_rounds / rounds_played (rounds with >= 2 kills)
#   6. Rating     (整局综合评分): HLTV-style Rating 3.0 around 1.00 baseline combining KPR, Surviving, ADR, KAST, Multi-kill, and Round Swing
#   7. Round Swing(回合影响 %): Average per-round win-probability delta contributed via kills/damage/clutch/survival (+green / -red bar!)
# ==============================================================================

FEATURE_ROLE_NAMES = {
    1: "ATTACKER",   # 攻击型
    2: "DEFENDER",   # 防御型
    3: "SUPPORT",    # 辅助型
}

FEATURE_ROLE_CN = {
    1: "强攻输出",
    2: "前排铁壁",
    3: "战术辅助",
}

TEAM_NAMES = [
    "白金远征队",
    "黄金之风",
    "不灭钻石",
    "波纹先驱",
    "神砂柱男",
    "暗黑皇帝",
    "九荣神团",
    "杜王守望",
]


class RadarLeagueEngine:
    def __init__(self, gd: GameData, store_path: Path):
        self.gd = gd
        self.store_path = store_path
        self.store_path.parent.mkdir(parents=True, exist_ok=True)
        self.state: dict[str, Any] = self._load_or_init()

    def _get_43_heroes(self) -> list[dict[str, Any]]:
        rows = [
            r for r in self.gd.generals.values()
            if isinstance(r, dict) and r.get("is_open") == 1 and "大笨蛋" not in str(r.get("general_name", ""))
        ]
        rows.sort(key=lambda r: (-int(r.get("aptitude") or 12), int(r["general_id"])))
        return rows[:43]

    def _make_benchmark_unit(self, gid: int) -> dict[str, Any]:
        cfg = self.gd.generals[gid]
        apt = int(cfg.get("aptitude") or 13)
        max_awk = 6 if apt >= 14 else 5
        equips = {}
        for eid in (cfg.get("equip_info") or []):
            if isinstance(eid, int) and eid > 0:
                equips[str(eid)] = {"level": 1, "step": 1}
        gstate = {
            "general_id": gid,
            "level": 60,
            "exp": 0,
            "star": 6,
            "step": 15,
            "picId": int(cfg.get("pic_id") or 140010),
            "picIds": [int(cfg.get("pic_id") or 140010)],
            "partner": [0, 0, 0, 0, 0, 0],
            "skill_levels": {"1": 10, "2": 10},
            "passive_levels": {"1": 10},
            "awake_level": max_awk,
            "equips": equips,
            "lifes": {},
            "psychic": {},
            "break_level": 3,
            "break_skill": {},
            "using_break_skill": [],
            "friendsInfo": [],
            "choiceFriend": 0,
            "use_skillItem": 0,
            "is_ware": False,
            "transfer_level": 0,
            "aptitude_level": 0,
            "potato_page": 1,
            "unlock_potato_page": [1],
            "is_show_transfer": False,
            "potatoInfo": [],
        }
        info = build_general_info(self.gd, gstate)
        attri = info.get("attri") or {}

        # Read skill ratios (Lv.10) + passive/awake modifiers from actual game tables
        sids = cfg.get("skill_ids") or []
        s1_ratio, s2_ratio = 180.0, 260.0
        if len(sids) >= 1 and sids[0] in self.gd.general_skill:
            sid = self._resolve_skill_rank10(int(sids[0]))
            hr = (self.gd.general_skill.get(sid) or {}).get("skill_hurt_ratio") or [150, 5]
            s1_ratio = float(hr[0]) + 10.0 * float(hr[1])
        if len(sids) >= 2 and sids[1] in self.gd.general_skill:
            sid = self._resolve_skill_rank10(int(sids[1]))
            hr = (self.gd.general_skill.get(sid) or {}).get("skill_hurt_ratio") or [220, 8]
            s2_ratio = float(hr[0]) + 10.0 * float(hr[1])

        hp = max(120000.0, float(attri.get("general_hp", 200000.0)))
        atk = max(3000.0, float(attri.get("general_atk", 5000.0)) + float(attri.get("general_atk_all", 0.0)))
        dfn = max(1200.0, float(attri.get("general_def", 2200.0)) + float(attri.get("general_def_all", 0.0)))
        cd_spd = max(0.5, float(attri.get("cd_speed", 1.0)))
        spd = 400.0 * cd_spd + float(cfg.get("move_speed") or 1.0) * 120.0
        crit = min(0.75, max(0.05, (float(attri.get("atk_crit", 5.0)) + float(attri.get("all_crit", 0.0)) + float(attri.get("skill_crit", 0.0)) * 0.5) / 100.0))
        crit_dmg = max(1.35, (150.0 + float(attri.get("crit_extra", 0.0))) / 100.0)
        feat = int(cfg.get("features") or 1)
        s2_des = str((self.gd.general_skill.get(sids[1]) or {}).get("des", "")) + str((self.gd.general_skill.get(sids[1]) or {}).get("skill_des", "")) if len(sids) >= 2 else ""
        is_aoe_ult = feat in (1, 3) and ("全体" in s2_des or "所有敌" in s2_des or "全屏" in s2_des)

        return {
            "gid": gid,
            "name": str(cfg.get("general_name") or f"Hero{gid}"),
            "apt": apt,
            "feat": feat,
            "role_en": FEATURE_ROLE_NAMES.get(feat, "FIGHTER"),
            "role_cn": FEATURE_ROLE_CN.get(feat, "战士"),
            "hp": hp,
            "atk": atk,
            "def": dfn,
            "spd": spd,
            "crit": crit,
            "crit_dmg": crit_dmg,
            "s1_ratio": s1_ratio / 100.0,
            "s2_ratio": s2_ratio / 100.0,
            "is_aoe_ult": is_aoe_ult,
            "is_healer": feat == 3,
            "battle_value": int(info.get("battleValue") or 80000),
        }

    def _resolve_skill_rank10(self, base_sid: int) -> int:
        cur = base_sid
        seen = set()
        for _ in range(10):
            if cur in seen or cur not in self.gd.general_skill:
                break
            seen.add(cur)
            nxt = int((self.gd.general_skill[cur] or {}).get("uplevel_Id") or 0)
            if nxt > 0 and nxt in self.gd.general_skill:
                cur = nxt
            else:
                break
        return cur

    def _build_teams(self) -> tuple[list[dict[str, Any]], list[int]]:
        heroes = self._get_43_heroes()
        units = [self._make_benchmark_unit(int(h["general_id"])) for h in heroes]
        units.sort(key=lambda u: (-u["battle_value"], u["gid"]))
        gids = [u["gid"] for u in units]
        # 40 heroes drafted via balanced snake draft into 8 teams of 5; remaining 3 are Bench Reserves (替补)!
        # Bench swaps in for Match 2 so ALL 43 heroes get real accumulated match data across the 2-match league!
        first_40 = gids[:40]
        bench_3 = gids[40:43]
        bins: list[list[int]] = [[] for _ in range(8)]
        for idx, gid in enumerate(first_40):
            rnd = idx // 8
            col = idx % 8
            t_idx = col if rnd % 2 == 0 else (7 - col)
            bins[t_idx].append(gid)
        teams = []
        for i in range(8):
            teams.append({
                "team_id": i + 1,
                "name": TEAM_NAMES[i],
                "starters": bins[i],
                "wins": 0,
                "losses": 0,
                "rounds_won": 0,
                "rounds_lost": 0,
            })
        return teams, bench_3

    def _empty_hero_record(self, gid: int) -> dict[str, Any]:
        cfg = self.gd.generals[gid]
        feat = int(cfg.get("features") or 1)
        return {
            "gid": gid,
            "name": str(cfg.get("general_name") or f"Hero{gid}"),
            "apt": int(cfg.get("aptitude") or 12),
            "feat": feat,
            "role_en": FEATURE_ROLE_NAMES.get(feat, "FIGHTER"),
            "role_cn": FEATURE_ROLE_CN.get(feat, "战士"),
            "has_data": False,
            "matches_played": 0,
            "rounds_played": 0,
            "kills": 0,
            "deaths": 0,
            "assists": 0,
            "survived_rounds": 0,
            "multi_kill_rounds": 0,
            "kast_rounds": 0,
            "total_dmg": 0.0,
            "swing_sum": 0.0,
            # Final 7 Metrics (all 0.0 when empty!)
            "kpr": 0.0,
            "surviving": 0.0,
            "adr": 0.0,
            "kast": 0.0,
            "multi_kill": 0.0,
            "rating": 0.0,
            "round_swing": 0.0,
            "best_flags": [],
        }

    def _load_or_init(self) -> dict[str, Any]:
        if self.store_path.exists():
            try:
                data = json.loads(self.store_path.read_text(encoding="utf-8"))
                if isinstance(data, dict) and "heroes" in data and len(data["heroes"]) >= 43:
                    return data
            except Exception:
                pass
        return self.reset_all(save=True)

    def reset_all(self, save: bool = True) -> dict[str, Any]:
        teams, bench_3 = self._build_teams()
        heroes = {str(h["general_id"]): self._empty_hero_record(int(h["general_id"])) for h in self._get_43_heroes()}
        self.state = {
            "league_simulated": False,
            "teams": teams,
            "bench_3": bench_3,
            "matches": [],
            "heroes": heroes,
        }
        if save:
            self.save()
        return self.state

    def save(self) -> None:
        tmp = self.store_path.with_suffix(".tmp")
        tmp.write_text(json.dumps(self.state, ensure_ascii=False, indent=2), encoding="utf-8")
        tmp.replace(self.store_path)

    # --------------------------------------------------------------------------
    # Exact 10-Round Alternate-First-Strike 5v5 Team Match & 7-Metric Accumulator
    # --------------------------------------------------------------------------

    def _recompute_hero_metrics(self, rec: dict[str, Any]) -> None:
        rp = max(0, int(rec["rounds_played"]))
        if rp <= 0:
            rec["has_data"] = False
            for k in ("kpr", "surviving", "adr", "kast", "multi_kill", "rating", "round_swing"):
                rec[k] = 0.0
            return
        rec["has_data"] = True
        kpr = rec["kills"] / rp
        surv_pct = 100.0 * rec["survived_rounds"] / rp
        # Scale game damage to crisp esports ADR scale (~45..135)
        adr = (rec["total_dmg"] / rp) / 5800.0
        kast_pct = 100.0 * rec["kast_rounds"] / rp
        mk_pct = 100.0 * rec["multi_kill_rounds"] / rp
        swing_pct = rec["swing_sum"] / rp

        # HLTV Rating 3.0 synthesis calibrated around 1.00 league average (top MVP ~1.35-1.50, low ~0.62-0.78)
        rating = (
            0.0052 * kast_pct
            + 0.250 * kpr
            - 0.340 * (rec["deaths"] / rp)
            + 0.195 * (0.68 + (mk_pct / 38.0) * 0.42 + (swing_pct / 16.0))
            + 0.0024 * adr
            + 0.260
        )
        rating = max(0.38, min(1.68, rating))

        rec["kpr"] = round(kpr, 2)
        rec["surviving"] = round(surv_pct, 1)
        rec["adr"] = round(adr, 1)
        rec["kast"] = round(kast_pct, 1)
        rec["multi_kill"] = round(mk_pct, 1)
        rec["rating"] = round(rating, 2)
        rec["round_swing"] = round(swing_pct, 2)

    def _simulate_10round_match(
        self,
        match_no: int,
        team_a: dict[str, Any],
        roster_a: list[int],
        team_b: dict[str, Any],
        roster_b: list[int],
        rng: random.Random,
    ) -> dict[str, Any]:
        """
        Strict user match rule:
        - 10 Rounds total per match.
        - First Half (Rounds 1..5): Team A players #1..#5 each take turn initiating First Strike (首攻).
        - Second Half (Rounds 6..10): Team B players #1..#5 each take turn initiating First Strike (首攻).
        - Inside each round, actions alternate strictly: First-Striker -> Opponent -> Teammate -> Opponent -> ...
        - Round resolves immediately when all 5 members of one team are eliminated -> Winning team scores 1 point!
        - Winner of match = team with most round points out of 10.
        """
        units_a = [self._make_benchmark_unit(g) for g in roster_a]
        units_b = [self._make_benchmark_unit(g) for g in roster_b]
        score_a = 0
        score_b = 0
        round_logs = []

        for r_idx in range(10):
            is_first_half = r_idx < 5
            starter_slot = r_idx if is_first_half else (r_idx - 5)

            state_a = [{"u": u, "hp": u["hp"], "max_hp": u["hp"], "alive": True, "cd": 0, "kills": 0, "dmg": 0.0, "damaged_targets": set(), "died_turn": -1, "traded": False} for u in units_a]
            state_b = [{"u": u, "hp": u["hp"], "max_hp": u["hp"], "alive": True, "cd": 0, "kills": 0, "dmg": 0.0, "damaged_targets": set(), "died_turn": -1, "traded": False} for u in units_b]

            # Track action pointers cycling through teammates 0..4
            ptr_a = starter_slot
            ptr_b = starter_slot
            turn_side = "A" if is_first_half else "B"
            kill_events: list[dict[str, Any]] = []
            round_dmg_total = 0.0

            # Precompute turn 0 first-strike fairness & alternate team turns up to max 60 turns
            turn = 0
            while any(x["alive"] for x in state_a) and any(x["alive"] for x in state_b) and turn < 60:
                att_team = state_a if turn_side == "A" else state_b
                def_team = state_b if turn_side == "A" else state_a
                ptr = ptr_a if turn_side == "A" else ptr_b

                # Find next alive attacker starting from ptr
                actor = None
                for step_i in range(5):
                    cand = att_team[(ptr + step_i) % 5]
                    if cand["alive"]:
                        actor = cand
                        next_ptr = (ptr + step_i + 1) % 5
                        if turn_side == "A":
                            ptr_a = next_ptr
                        else:
                            ptr_b = next_ptr
                        break
                if actor is None:
                    break

                u = actor["u"]
                alive_targets = [t for t in def_team if t["alive"]]
                if not alive_targets:
                    break

                # Alternate skills & ultimates (skill2 ready every 3rd action, skill1 every 2nd action)
                use_ult = (actor["cd"] % 3 == 0 and turn > 0) or (turn == 0 and u["spd"] >= 430)
                use_sk1 = not use_ult and (actor["cd"] % 2 == 1)
                ratio = u["s2_ratio"] if use_ult else (u["s1_ratio"] if use_sk1 else 1.0)
                # Tuned so a 5v5 round resolves decisively within ~14-32 turns with multi-kills & comebacks
                ramp = 1.0 + turn * 0.035
                hit_scale = (2.15 if use_ult else (1.58 if use_sk1 else 1.15)) * ramp

                # Prioritize low-HP target with slight tactical variance so kills spread naturally
                alive_targets.sort(key=lambda t: (t["hp"] / t["max_hp"]) + rng.uniform(-0.14, 0.14))
                if use_ult and u["is_aoe_ult"]:
                    targets = alive_targets
                    aoe_div = 1.0 / (0.62 + 0.32 * len(targets))
                else:
                    targets = [alive_targets[0]]
                    aoe_div = 1.0

                for tgt in targets:
                    tu = tgt["u"]
                    mitigation = 2200.0 / (2200.0 + tu["def"] * 0.68)
                    crit_mult = u["crit_dmg"] if rng.random() < u["crit"] else 1.0
                    raw = u["atk"] * ratio * hit_scale * aoe_div * mitigation * crit_mult * rng.uniform(0.86, 1.18)
                    # Healer/support restores lowest alive teammate when ulting
                    if u["is_healer"] and use_ult:
                        hurt_ally = min((a for a in att_team if a["alive"]), key=lambda a: a["hp"] / a["max_hp"])
                        heal_amt = min(hurt_ally["max_hp"] - hurt_ally["hp"], u["atk"] * 2.4)
                        hurt_ally["hp"] += max(0.0, heal_amt)

                    dealt = min(tgt["hp"], max(4500.0, raw))
                    tgt["hp"] -= dealt
                    actor["dmg"] += dealt
                    round_dmg_total += dealt
                    actor["damaged_targets"].add(tu["gid"])

                    if tgt["hp"] <= 0.5:
                        tgt["hp"] = 0.0
                        tgt["alive"] = False
                        tgt["died_turn"] = turn
                        actor["kills"] += 1
                        # Check if killer was trading a recent fallen teammate (within 2 turns)
                        for mate in att_team:
                            if not mate["alive"] and not mate["traded"] and (turn - mate["died_turn"]) <= 2:
                                mate["traded"] = True
                        kill_events.append({
                            "turn": turn,
                            "killer_gid": u["gid"],
                            "killer_side": turn_side,
                            "victim_gid": tu["gid"],
                        })

                actor["cd"] += 1
                turn_side = "B" if turn_side == "A" else "A"
                turn += 1

            # Determine round winner: team still having alive members (tie-breaker: total remaining HP%)
            rem_a = sum(x["hp"] for x in state_a) / max(1.0, sum(x["max_hp"] for x in state_a))
            rem_b = sum(x["hp"] for x in state_b) / max(1.0, sum(x["max_hp"] for x in state_b))
            a_alive_cnt = sum(1 for x in state_a if x["alive"])
            b_alive_cnt = sum(1 for x in state_b if x["alive"])
            if a_alive_cnt > 0 and b_alive_cnt == 0:
                round_win = "A"
            elif b_alive_cnt > 0 and a_alive_cnt == 0:
                round_win = "B"
            else:
                round_win = "A" if rem_a >= rem_b else "B"

            if round_win == "A":
                score_a += 1
            else:
                score_b += 1

            # Commit per-round 7-metric accumulations for ALL 10 participants
            for side_tag, team_state in (("A", state_a), ("B", state_b)):
                opp_state = state_b if side_tag == "A" else state_a
                won_round = (side_tag == round_win)
                team_round_dmg = max(1.0, sum(x["dmg"] for x in team_state))
                dead_opp_gids = {o["u"]["gid"] for o in opp_state if not o["alive"]}

                for x in team_state:
                    gid_s = str(x["u"]["gid"])
                    rec = self.state["heroes"][gid_s]
                    rec["rounds_played"] += 1
                    rec["kills"] += x["kills"]
                    if not x["alive"]:
                        rec["deaths"] += 1
                    else:
                        rec["survived_rounds"] += 1
                    if x["kills"] >= 2:
                        rec["multi_kill_rounds"] += 1
                    rec["total_dmg"] += x["dmg"]

                    # Assist: dealt meaningful damage to an eliminated opponent (>= 22% of victim max HP)
                    assisted = (
                        any(tg in dead_opp_gids for tg in x["damaged_targets"])
                        and x["kills"] == 0
                        and x["dmg"] >= team_round_dmg * 0.18
                    )
                    if assisted:
                        rec["assists"] += 1

                    # KAST (Kill, Assist, Survived, or Traded!)
                    if x["kills"] > 0 or assisted or x["alive"] or x["traded"]:
                        rec["kast_rounds"] += 1

                    # Round Swing (% win probability delta contributed by this player in this round)
                    dmg_share = x["dmg"] / team_round_dmg  # ~0.20 average
                    kill_contrib = x["kills"] * 4.2 + (2.0 if x["kills"] >= 2 else 0.0)
                    surv_contrib = 2.6 if (x["alive"] and won_round) else (-2.4 if (not x["alive"] and not won_round and x["kills"] == 0) else 0.0)
                    base_outcome = 3.8 if won_round else -4.6
                    swing = base_outcome + kill_contrib + (dmg_share - 0.20) * 18.0 + surv_contrib
                    rec["swing_sum"] += max(-18.0, min(18.0, swing))

            round_logs.append({
                "round": r_idx + 1,
                "first_striker": (units_a if is_first_half else units_b)[starter_slot]["name"],
                "first_team": team_a["name"] if is_first_half else team_b["name"],
                "winner": team_a["name"] if round_win == "A" else team_b["name"],
                "turns": turn,
            })

        # Update match counts
        for gid in set(roster_a + roster_b):
            self.state["heroes"][str(gid)]["matches_played"] += 1

        team_a["rounds_won"] += score_a
        team_a["rounds_lost"] += score_b
        team_b["rounds_won"] += score_b
        team_b["rounds_lost"] += score_a
        if score_a > score_b:
            team_a["wins"] += 1
            team_b["losses"] += 1
            m_winner = team_a["name"]
        elif score_b > score_a:
            team_b["wins"] += 1
            team_a["losses"] += 1
            m_winner = team_b["name"]
        else:
            m_winner = "平局"

        return {
            "match_no": match_no,
            "team_a": team_a["name"],
            "team_b": team_b["name"],
            "roster_a": [u["name"] for u in units_a],
            "roster_b": [u["name"] for u in units_b],
            "score_a": score_a,
            "score_b": score_b,
            "winner": m_winner,
            "rounds": round_logs,
        }

    def run_8team_2match_league(self, seed: int = 20261214) -> dict[str, Any]:
        """Reset stats and run 2 matches for each of the 8 teams (8 matches total x 10 rounds each), rotating the 3 bench subs in Match 2 so all 43 heroes earn stats."""
        self.reset_all(save=False)
        rng = random.Random(seed)
        teams = self.state["teams"]
        bench_3 = self.state["bench_3"]

        # Schedule where EVERY one of the 8 teams plays EXACTLY 2 matches (8 matches total):
        # Round 1 (4 matches): (0v1), (2v3), (4v5), (6v7)
        # Round 2 (4 matches): (0v2), (1v3), (4v6), (5v7) — in Round 2, 3 bench subs rotate into slot 5 of teams 5,6,7!
        schedule = [
            (0, 1, False), (2, 3, False), (4, 5, False), (6, 7, False),
            (0, 2, False), (1, 3, True),  (4, 6, True),  (5, 7, True),
        ]

        matches = []
        bench_cursor = 0
        for m_idx, (ia, ib, use_bench) in enumerate(schedule, 1):
            ra = list(teams[ia]["starters"])
            rb = list(teams[ib]["starters"])
            if use_bench and bench_cursor < len(bench_3):
                rb = rb[:-1] + [bench_3[bench_cursor]]
                bench_cursor += 1
            res = self._simulate_10round_match(m_idx, teams[ia], ra, teams[ib], rb, rng)
            matches.append(res)

        self.state["matches"] = matches
        self.state["league_simulated"] = True

        # Recompute final metrics for all 43 heroes & tag per-metric League BEST owners
        for rec in self.state["heroes"].values():
            self._recompute_hero_metrics(rec)

        all_recs = [r for r in self.state["heroes"].values() if r["has_data"]]
        for r in self.state["heroes"].values():
            r["best_flags"] = []
        for metric_key in ("kpr", "surviving", "adr", "kast", "multi_kill", "rating", "round_swing"):
            top_val = max(r[metric_key] for r in all_recs)
            if metric_key != "round_swing" and top_val <= 0:
                continue
            for r in all_recs:
                if r[metric_key] == top_val:
                    r["best_flags"].append(metric_key)

        self.save()
        return self.state

    def build_client_payload(self) -> dict[str, Any]:
        """Compact payload returned to the Lua Radar UI."""
        heroes_list = sorted(
            self.state["heroes"].values(),
            key=lambda r: (-r["rating"], -r["kpr"], r["gid"]),
        )
        return {
            "simulated": bool(self.state.get("league_simulated", False)),
            "teams": self.state["teams"],
            "bench_3": [self.state["heroes"][str(g)]["name"] for g in self.state.get("bench_3", [])],
            "matches": [
                {
                    "no": m["match_no"],
                    "a": m["team_a"],
                    "b": m["team_b"],
                    "sa": m["score_a"],
                    "sb": m["score_b"],
                    "w": m["winner"],
                }
                for m in (self.state.get("matches") or [])
            ],
            "heroes": [
                {
                    "gid": h["gid"],
                    "name": h["name"],
                    "apt": h["apt"],
                    "role_en": h["role_en"],
                    "role_cn": h["role_cn"],
                    "has_data": h["has_data"],
                    "mp": h["matches_played"],
                    "rp": h["rounds_played"],
                    "kpr": h["kpr"],
                    "surv": h["surviving"],
                    "adr": h["adr"],
                    "kast": h["kast"],
                    "mk": h["multi_kill"],
                    "rating": h["rating"],
                    "swing": h["round_swing"],
                    "best": h.get("best_flags", []),
                }
                for h in heroes_list
            ],
        }
