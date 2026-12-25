"""Complete modular protocol handler dispatcher for XCDS (星尘斗士) offline server."""

from __future__ import annotations

import json
import random
import time
from pathlib import Path
from typing import Any

from .gamedata import GameData
from .protocol import ProtocolRegistry, compress_blob
from .radar_league import RadarLeagueEngine
from .state import (
    PlayerState,
    RES_BEER,
    RES_CHAMPAGNE,
    RES_DOLL,
    RES_GOLD_PLATE,
    RES_HONOR,
    RES_LADDER,
    RES_LEAF,
    RES_LEAGUE,
    RES_LEAGUE_SCORE,
    RES_LOTTERY_SCORE,
    RES_MONEY,
    RES_POWER,
    RES_PSYCHIC,
    RES_REDWINE,
    RES_RELIC,
    RES_ROLE_EXP,
    RES_SODA,
    RES_TOKEN,
)
from .stats import build_army_stages, build_general_info


class GameSession:
    """Per-connection session holding bound PlayerState and protocol dispatcher."""

    def __init__(self, reg: ProtocolRegistry, gd: GameData, save_dir, player_store: dict[str, PlayerState] | None = None):
        self.reg = reg
        self.gd = gd
        self.save_dir = save_dir
        self.player_store = player_store if player_store is not None else {}
        self.player: PlayerState | None = None
        self.session_id: int = random.randint(10000, 999999)
        self.chat_history: list[dict[str, Any]] = []
        self.next_chat_id = 1
        self.radar = RadarLeagueEngine(self.gd, Path(self.save_dir) / "radar_league.json")

    def _ensure_player(self, account: str = "tester") -> PlayerState:
        if self.player is None:
            key = PlayerState._safe_name(account or "tester")
            player = self.player_store.get(key)
            if player is None:
                player = PlayerState(self.gd, key, self.save_dir)
                self.player_store[key] = player
            self.player = player
        return self.player

    def dispatch(self, cmd_id: int, cseq: int, req_body: bytes) -> tuple[int, int, bytes, list[tuple[int, bytes]]]:
        """Handle a client request.

        Returns (resp_id, result_code, resp_body_bytes, extra_notices).
        """
        req_name = self.reg.id_to_name.get(cmd_id)
        resp_id = cmd_id + 1
        resp_name = self.reg.id_to_name.get(resp_id)

        req_data: dict[str, Any] = {}
        if req_name and req_name in self.reg.defs and req_body:
            try:
                req_data, _ = self.reg.decode_struct(req_name, req_body, 0)
            except Exception as exc:
                print(f"[WARN] decode failed for {cmd_id} ({req_name}): {exc}")

        handler = getattr(self, f"on_{req_name}", None) if req_name else None
        extra_notices: list[tuple[int, bytes]] = []

        if handler is not None:
            res = handler(req_data, extra_notices)
            if isinstance(res, tuple):
                result_code, resp_dict = res
            else:
                result_code, resp_dict = 0, res
            if resp_name and resp_name in self.reg.defs:
                body = self.reg.encode_struct(resp_name, resp_dict)
            else:
                body = b"\x04\x00\x00\x00"
            if self.player and cmd_id not in (10000, 10100, 14002):
                self.player.save()
            return resp_id, result_code, body, extra_notices

        # Smart fallback: handle compressed fields cleanly and never hang the client
        print(f"[UNHANDLED] cmd={cmd_id} ({req_name}) req={req_data}")
        resp_dict = self._build_safe_fallback(resp_name)
        if resp_name and resp_name in self.reg.defs:
            body = self.reg.encode_struct(resp_name, resp_dict)
        else:
            body = b"\x04\x00\x00\x00"
        return resp_id, 0, body, extra_notices

    def _build_safe_fallback(self, resp_name: str | None) -> dict[str, Any]:
        if not resp_name or resp_name not in self.reg.defs:
            return {}
        d = self.reg.create_default(resp_name)
        # Ensure known zlib-compressed string fields in responses are valid empty compressed structs
        zip_map = {
            "RelationInfoRespBody": ("relationInfo", "RelationInfoZip"),
            "QueryActivitysRespBody": ("activities", "ActivityInfoZip"),
            "GetMailListRespBody": ("mails", "MailInfoZip"),
            "RankItemInfoRespBody": ("items", "RankRoleItemsZip"),
            "LeagueRankInfoRespBody": ("items", "RankLeagueItemsZip"),
            "ChatHistroyRespBody": ("chats", "ChatMessageChunk"),
            "GroupBattleQueryRespBody": ("formations", "SimpleRoleFormationZip"),
            "PostListRespBody": ("posts", "PostInfosChunk"),
            "CraftRankListRespBody": ("roles", "CraftRoleInfoChunk"),
            "CraftElitesRankListRespBody": ("items", "CraftElitesListChunk"),
            "ContendQueryListRespBody": ("battle_roles", "CraftRoleInfoChunk"),
            "ContendRankInfoRespBody": ("roles", "CraftRoleInfoChunk"),
            "SpringRankInfoRespBody": ("rank", "RankInfoChunk"),
            "LeagueMatchFortressRespBody": ("member_formations", "SimpleMemberFormationZip"),
            "LeagueWarInfoRespBody": ("lwInfo", "LWAllInfo"),
            "LeagueInstanceStageInfoRespBody": ("stageInfos", "LeagueInstanceStageInfo"),
        }
        if resp_name in zip_map:
            field, sub_struct = zip_map[resp_name]
            if sub_struct in self.reg.defs:
                d[field] = compress_blob(self.reg.encode_struct(sub_struct, {}))
        return d

    def _compress_game_info(self, gi: dict[str, Any]) -> bytes:
        return compress_blob(self.reg.encode_struct("GameInfo", gi))

    # =========================================================================
    # 1. LOGIN, RECONNECT, HEARTBEAT, ROLE PROFILE & RELATION
    # =========================================================================

    def on_LoginByNameReqBody(self, req: dict[str, Any], notices: list):
        role_name = str(req.get("roleName") or "tester").strip() or "tester"
        p = self._ensure_player(role_name)
        gi = p.build_full_game_info()
        print(f"[LOGIN] LoginByName account={role_name} role={p.data['name']} lv={p.data['level']} heroes={len(p.data['generals'])}")
        return {
            "sessionId": self.session_id,
            "close_vip": False,
            "close_func": False,
            "preload": False,
            "userid": int(p.data["role_id"]),
            "gameInfo": self._compress_game_info(gi),
            "local_web_pay": {},
            "web_pay_sea": "",
            "pay_types": [],
            "pay_rebate": False,
            "is_share": False,
            "is_bindphone": True,
            "share_roleId": 0,
        }

    def on_LoginGameserverReqBody(self, req: dict[str, Any], notices: list):
        p = self._ensure_player(f"role_{req.get('roleId', 10001)}")
        gi = p.build_full_game_info()
        print(f"[LOGIN] LoginGameserver roleId={req.get('roleId')} heroes={len(p.data['generals'])}")
        return {
            "sessionId": self.session_id,
            "close_vip": False,
            "close_func": False,
            "preload": False,
            "gameInfo": self._compress_game_info(gi),
            "local_web_pay": {},
            "web_pay_sea": "",
            "pay_types": [],
            "pay_rebate": False,
            "is_share": False,
            "is_bindphone": True,
            "share_roleId": 0,
        }

    def on_ReconnectReqBody(self, req: dict[str, Any], notices: list):
        p = self._ensure_player()
        now = int(time.time())
        gi = p.build_full_game_info()
        return {
            "messageSeq": 0,
            "lastResponse": b"",
            "is_monitor": False,
            "openTime": now - 86400 * 30,
            "serverTime": now,
            "week": int(time.strftime("%w")),
            "lastPower": now,
            "lastGoldPlate": now,
            "version": 1,
            "gameInfo": self._compress_game_info(gi),
            "local_web_pay": {},
            "web_pay_sea": "",
            "pay_types": [],
            "pay_rebate": False,
            "is_share": False,
            "is_bindphone": True,
            "share_roleId": 0,
        }

    def on_HeartBeatReqBody(self, req: dict[str, Any], notices: list):
        p = self._ensure_player()
        now = int(time.time())
        return {
            "is_monitor": False,
            "token": p.get_goods(RES_TOKEN),
            "money": p.get_goods(RES_MONEY),
            "power": p.get_goods(RES_POWER),
            "goldPlate": p.get_goods(RES_GOLD_PLATE),
            "leaf": p.get_goods(RES_LEAF),
            "openTime": now - 86400 * 30,
            "serverTime": now,
            "week": int(time.strftime("%w")),
            "lastPower": now,
            "lastGoldPlate": now,
            "version": 1,
            "processes": [],
            "singlecraftState": 0,
            "towerRefreshTime": now + 86400,
            "server_id": 1,
        }

    def on_ClientCoreRecordReqBody(self, req: dict[str, Any], notices: list):
        line = req.get("errorLine", "")
        stack = req.get("errorStack", "")
        if line and "ServerIP" not in str(stack):
            print(f"[CLIENT_LUA_ERR] {line}\n{str(stack)[:400]}")
        return {}

    def on_RelationInfoReqBody(self, req: dict[str, Any], notices: list):
        z = self.reg.encode_struct("RelationInfoZip", {
            "relationApplying": [],
            "applys": [],
            "relations": [],
            "givepower": [],
            "reward_power": 0,
        })
        return {"relationInfo": compress_blob(z)}

    def on_QueryTeachInfoReqBody(self, req: dict[str, Any], notices: list):
        p = self._ensure_player()
        return {"teachInfo": {"teachItems": list(p.data.get("teach_items") or [])}}

    def on_SaveTeachInfoReqBody(self, req: dict[str, Any], notices: list):
        p = self._ensure_player()
        incoming = req.get("teachItems") or []
        by_key = {int(t["key"]): int(t["value"]) for t in p.data.get("teach_items", [])}
        for t in incoming:
            by_key[int(t["key"])] = int(t["value"])
        p.data["teach_items"] = [{"key": k, "value": v} for k, v in sorted(by_key.items())]
        return {"gameInfo": {}}

    def on_ModifyRoleNameReqBody(self, req: dict[str, Any], notices: list):
        p = self._ensure_player()
        name = str(req.get("name") or "").strip()
        if name:
            p.data["name"] = name
            p.data["modify_name"] = int(p.data.get("modify_name", 0)) + 1
        return {"gameInfo": p.build_delta_game_info(base=True)}

    def on_ModifyRolePicReqBody(self, req: dict[str, Any], notices: list):
        p = self._ensure_player()
        p.data["picId"] = int(req.get("picId") or p.data["picId"])
        return {"gameInfo": p.build_delta_game_info(base=True)}

    def on_ModifyRolePicFrameReqBody(self, req: dict[str, Any], notices: list):
        p = self._ensure_player()
        p.data["picFrameId"] = int(req.get("picFrame") or p.data["picFrameId"])
        return {"gameInfo": p.build_delta_game_info(base=True)}

    def on_ModifyRoleTitleReqBody(self, req: dict[str, Any], notices: list):
        p = self._ensure_player()
        p.data["titleId"] = int(req.get("titleId") or p.data["titleId"])
        return {"gameInfo": p.build_delta_game_info(base=True)}

    def on_ModifyRoleHaloReqBody(self, req: dict[str, Any], notices: list):
        p = self._ensure_player()
        p.data["haloId"] = int(req.get("haloId") or p.data["haloId"])
        return {"gameInfo": p.build_delta_game_info(base=True)}

    def on_SaveClientOperationReqBody(self, req: dict[str, Any], notices: list):
        p = self._ensure_player()
        p.data["operations"] = int(req.get("clientOperation") or 0)
        return {"gameInfo": p.build_delta_game_info(base=True)}

    def on_RandNameReqBody(self, req: dict[str, Any], notices: list):
        names = ["空条承太郎", "乔瑟夫·乔斯达", "花京院典明", "波鲁纳雷夫", "东方仗助", "乔鲁诺·乔巴拿", "布加拉提"]
        return {"name": random.choice(names)}

    def on_QueryRoleInfoReqBody(self, req: dict[str, Any], notices: list):
        p = self._ensure_player()
        qri = {
            "baseInfo": p.build_role_base_info(),
            "generals": [build_general_info(self.gd, gs) for gs in p.data["generals"].values()],
            "formations": list(p.data["formations"].values()),
            "historyGenerals": list(p.data.get("general_history") or []),
        }
        return {"roleInfo": compress_blob(self.reg.encode_struct("QueryRoleInfo", qri))}

    # =========================================================================
    # 2. FORMATIONS, MOBS, BATTLE START & PVE / TOWER / WANTED / VILLAGE / RELIC
    # =========================================================================

    def on_SetFormationReqBody(self, req: dict[str, Any], notices: list):
        p = self._ensure_player()
        for f in (req.get("formations") or []):
            ftype = int(f.get("formationType") or 1)
            p.data["formations"][str(ftype)] = {
                "formationType": ftype,
                "formationIndex": int(f.get("formationIndex") or 1),
                "adviserId": int(f.get("adviserId") or 0),
                "generals": [int(x) for x in (f.get("generals") or [])],
                "reserves": [int(x) for x in (f.get("reserves") or [])],
                "supports": [int(x) for x in (f.get("supports") or [])],
            }
        return {}

    def on_MobsInfoReqBody(self, req: dict[str, Any], notices: list):
        battle_type = int(req.get("battleType") or 1)
        mobs_id = int(req.get("mobsId") or 100001)
        stages = build_army_stages(self.gd, battle_type, mobs_id)
        print(f"[MOBS] battleType={battle_type} mobsId={mobs_id} -> {len(stages)} waves, stage_ids={[s['stage_id'] for s in stages]}")
        zip_bytes = self.reg.encode_struct("ArmyStageZip", {"stageInfo": stages})
        return {"stageInfo": compress_blob(zip_bytes)}

    def on_BattleStartReqBody(self, req: dict[str, Any], notices: list):
        p = self._ensure_player()
        btype = int(req.get("type") or 1)
        bid = int(req.get("id") or 100001)
        p.battle_seq += 1
        seq = p.battle_seq
        p.pending_battle = {"seq": seq, "type": btype, "id": bid, "ext": req.get("ext", 0)}

        # Deduct start energy if configured
        changed_goods: list[int] = []
        inst = self.gd.instances.get(bid)
        if inst:
            cost_start = int(inst.get("challenge_start") or 0)
            if cost_start > 0 and p.get_goods(RES_POWER) >= cost_start:
                p.consume_goods(RES_POWER, cost_start)
                changed_goods.append(RES_POWER)

        # Build DetailFormationInfo (used by PVP/Ladder/Group battles, empty valid struct for PVE)
        detail = self._build_opponent_detail_formation(btype, bid)
        detail_blob = compress_blob(self.reg.encode_struct("DetailFormationInfo", detail))
        stage_blob = compress_blob(self.reg.encode_struct("LeagueInstanceStageInfo", {}))
        print(f"[BATTLE_START] seq={seq} type={btype} id={bid}")
        return {
            "sequence": seq,
            "detailFormation": detail_blob,
            "stageInfos": stage_blob,
            "gameInfo": p.build_delta_game_info(goods_ids=changed_goods),
        }

    def _build_opponent_detail_formation(self, btype: int, bid: int) -> dict[str, Any]:
        # For PVP / Ladder (btype == 4 or similar), build a fun AI JoJo team!
        p = self._ensure_player()
        if btype in (4, 15, 16, 17, 18, 22):
            lv = max(1, int(p.data["level"]) - 1)
            opp_ids = [10005, 10019, 10043, 10041]
            gens = []
            for gid in opp_ids:
                if gid in self.gd.generals:
                    gens.append(build_general_info(self.gd, p.make_default_general_state(gid, level=lv)))
            return {
                "adviserId": 0,
                "generals": gens,
                "reserves": [],
                "supports": [],
                "advisers": [],
                "pets": [],
                "historyGenerals": opp_ids,
            }
        return {}

    def _grant_instance_rewards(self, p: PlayerState, mobs_id: int, star: int, count: int = 1) -> tuple[list[int], list[dict[str, Any]]]:
        """Compute authentic drops, first-clear rewards, money, and EXP from table_instance."""
        inst = self.gd.instances.get(mobs_id) or {}
        mob_key = str(mobs_id)
        prev = p.data["mobs"].get(mob_key)
        is_first = prev is None or int(prev.get("star", 0)) == 0

        changed: list[int] = []
        got: list[dict[str, Any]] = []

        def give(gid: int, amt: int) -> None:
            if gid <= 0 or amt <= 0:
                return
            p.add_goods(gid, amt)
            changed.append(gid)
            got.append({"goodsId": gid, "count": amt, "index": 0, "showType": 0, "overdue_time": 0})

        win_cost = int(inst.get("challenge_win") or 0) * count
        if win_cost > 0:
            p.consume_goods(RES_POWER, min(win_cost, p.get_goods(RES_POWER)))
            changed.append(RES_POWER)

        # Money & Role EXP
        drop_money = int(inst.get("drop_money") or 1200) * count
        give(RES_MONEY, drop_money)
        exp_gain = max(10, (int(inst.get("challenge_win") or 4) + int(inst.get("challenge_start") or 1)) * 10) * count
        give(RES_ROLE_EXP, exp_gain)

        # First-clear bonus rewards
        if is_first:
            for pair in (inst.get("first_reward") or []):
                if isinstance(pair, list) and len(pair) >= 2:
                    give(int(pair[0]), int(pair[1]))
            # Guaranteed first_drop items
            for gid in (inst.get("challenge_goods") or []):
                if isinstance(gid, int) and gid > 0:
                    give(gid, 1)
        else:
            # Normal drop roll from challenge_goods
            cg = [int(x) for x in (inst.get("challenge_goods") or []) if isinstance(x, int) and x > 0]
            for _ in range(count):
                for gid in cg:
                    if random.random() < 0.65:
                        give(gid, 1)

        # Update mob clear record
        if prev is None:
            p.data["mobs"][mob_key] = {
                "dayTime": count,
                "star": star,
                "allTime": count,
                "buyTime": 0,
                "chestReward": False,
                "firstReward": True,
            }
        else:
            prev["dayTime"] = int(prev.get("dayTime", 0)) + count
            prev["allTime"] = int(prev.get("allTime", 0)) + count
            prev["star"] = max(int(prev.get("star", 0)), star)
            prev["firstReward"] = True

        # Grant hero EXP to current formation heroes
        ftype = 2 if mobs_id >= 200000 else 1
        form = p.data["formations"].get(str(ftype)) or {}
        for gid in (form.get("generals") or []):
            if str(gid) in p.data["generals"]:
                self._add_general_exp(p, int(gid), 50 * count)

        return changed, got

    def _add_general_exp(self, p: PlayerState, gid: int, amount: int) -> None:
        gs = p.data["generals"].get(str(gid))
        if not gs:
            return
        max_lv = max(1, int(p.data["level"]))
        gs["exp"] = int(gs.get("exp", 0)) + int(amount)
        while gs["level"] < max_lv:
            need = max(50, gs["level"] * 120)
            if gs["exp"] >= need:
                gs["exp"] -= need
                gs["level"] += 1
            else:
                break

    def _unlock_next_stage(self, p: PlayerState, cleared_mob_id: int) -> list[int]:
        """Unlock the next sequential normal/elite stage (and elite chapter gate) in p.data['mobs']."""
        unlocked: list[int] = [cleared_mob_id]
        nxt = cleared_mob_id + 1
        if nxt in self.gd.instances and str(nxt) not in p.data["mobs"]:
            p.data["mobs"][str(nxt)] = {
                "dayTime": 0,
                "star": 0,
                "allTime": 0,
                "buyTime": 0,
                "chestReward": False,
                "firstReward": False,
            }
            unlocked.append(nxt)
        inst = self.gd.instances.get(cleared_mob_id) or {}
        elite_id = inst.get("open_elite")
        if isinstance(elite_id, int) and elite_id in self.gd.instances and str(elite_id) not in p.data["mobs"]:
            p.data["mobs"][str(elite_id)] = {
                "dayTime": 0,
                "star": 0,
                "allTime": 0,
                "buyTime": 0,
                "chestReward": False,
                "firstReward": False,
            }
            unlocked.append(elite_id)
        return unlocked

    def on_ChallengeMobReqBody(self, req: dict[str, Any], notices: list):
        p = self._ensure_player()
        mobs_id = int(req.get("mobsId") or p.pending_battle.get("id") or 100001)
        binfo = req.get("battleInfo") or {}
        bresult = int(binfo.get("battleResult") or 1)  # 1 = WIN
        star = max(1, min(3, int(binfo.get("battleStar") or 3)))

        # Save formation if sent
        if req.get("formation"):
            self.on_SetFormationReqBody({"formations": req["formation"]}, notices)

        print(f"[CHALLENGE_MOB] mobsId={mobs_id} result={bresult} star={star}")
        if bresult == 1:
            changed, got = self._grant_instance_rewards(p, mobs_id, star, count=1)
            mob_ids = self._unlock_next_stage(p, mobs_id)
            ftype = 2 if mobs_id >= 200000 else 1
            f_gens = [g for g in (p.data["formations"].get(str(ftype), {}).get("generals") or []) if g > 0]
            gi = p.build_delta_game_info(
                base=True,
                goods_ids=changed,
                get_goods=got,
                general_ids=f_gens,
                mob_ids=mob_ids,
                instance=True,
            )
            return {"gameInfo": gi}
        return {"gameInfo": p.build_delta_game_info(base=True)}

    def on_SweepMobsReqBody(self, req: dict[str, Any], notices: list):
        p = self._ensure_player()
        mobs_id = int(req.get("mobsId") or 100001)
        cnt = max(1, min(10, int(req.get("sweepCount") or 1)))
        sweep_goods = []
        all_changed: list[int] = []
        for _ in range(cnt):
            changed, got = self._grant_instance_rewards(p, mobs_id, 3, count=1)
            all_changed.extend(changed)
            sweep_goods.append({"goodsInfo": got})
        return {
            "sweepGoods": sweep_goods,
            "gameInfo": p.build_delta_game_info(base=True, goods_ids=all_changed, mob_ids=[mobs_id], instance=True),
        }

    def on_BuyMobsTimeReqBody(self, req: dict[str, Any], notices: list):
        p = self._ensure_player()
        mobs_id = int(req.get("mobsId") or 100001)
        m = p.data["mobs"].setdefault(str(mobs_id), {"dayTime": 0, "star": 3, "allTime": 1, "buyTime": 0, "chestReward": False, "firstReward": True})
        m["dayTime"] = 0
        m["buyTime"] = int(m.get("buyTime", 0)) + 1
        p.consume_goods(RES_TOKEN, 20)
        return {"gameInfo": p.build_delta_game_info(goods_ids=[RES_TOKEN], mob_ids=[mobs_id])}

    def on_InstanceChestReqBody(self, req: dict[str, Any], notices: list):
        p = self._ensure_player()
        mobs_id = int(req.get("mobsId") or 100001)
        m = p.data["mobs"].setdefault(str(mobs_id), {"dayTime": 1, "star": 3, "allTime": 1, "buyTime": 0, "chestReward": False, "firstReward": True})
        m["chestReward"] = True
        got = []
        changed = []
        chest = self.gd.instance_chest.get(mobs_id)
        if chest:
            ids = chest.get("goods_ids") or chest.get("goods") or []
            cnts = chest.get("goods_counts") or chest.get("counts") or []
            for idx, gid in enumerate(ids):
                amt = int(cnts[idx]) if idx < len(cnts) else 1
                p.add_goods(int(gid), amt)
                changed.append(int(gid))
                got.append({"goodsId": int(gid), "count": amt, "index": 0, "showType": 0, "overdue_time": 0})
        if not got:
            p.add_goods(RES_TOKEN, 50)
            p.add_goods(RES_MONEY, 10000)
            changed = [RES_TOKEN, RES_MONEY]
            got = [
                {"goodsId": RES_TOKEN, "count": 50, "index": 0, "showType": 0, "overdue_time": 0},
                {"goodsId": RES_MONEY, "count": 10000, "index": 0, "showType": 0, "overdue_time": 0},
            ]
        return {"gameInfo": p.build_delta_game_info(goods_ids=changed, get_goods=got, mob_ids=[mobs_id])}

    def on_MobsListReqBody(self, req: dict[str, Any], notices: list):
        p = self._ensure_player()
        return {"mobInfos": p.build_mob_list()}

    def on_RewardInstanceReqBody(self, req: dict[str, Any], notices: list):
        p = self._ensure_player()
        itype = int(req.get("type") or 1)  # 1 = normal, 2 = elite
        ch_id = int(req.get("instanceId") or 1)
        idx = int(req.get("index") or 1)
        rdict = p.data["elite_rewards"] if itype == 2 else p.data["normal_rewards"]
        claimed = rdict.setdefault(str(ch_id), [])
        if idx not in claimed:
            claimed.append(idx)
        ch_tbl = self.gd.chapters_elite if itype == 2 else self.gd.chapters_normal
        ch = ch_tbl.get(ch_id) or {}
        got = []
        changed = []
        # Chapter reward table columns: reward_goods, reward_counts (indexed by idx-1)
        rg = ch.get("reward_goods") or ch.get("box_goods") or []
        rc = ch.get("reward_counts") or ch.get("box_counts") or []
        if isinstance(rg, list) and 0 <= idx - 1 < len(rg):
            g_entry = rg[idx - 1]
            c_entry = rc[idx - 1] if isinstance(rc, list) and idx - 1 < len(rc) else []
            if isinstance(g_entry, list):
                for j, gid in enumerate(g_entry):
                    amt = int(c_entry[j]) if isinstance(c_entry, list) and j < len(c_entry) else 1
                    p.add_goods(int(gid), amt)
                    changed.append(int(gid))
                    got.append({"goodsId": int(gid), "count": amt, "index": 0, "showType": 0, "overdue_time": 0})
        if not got:
            p.add_goods(RES_TOKEN, 100 * idx)
            p.add_goods(RES_MONEY, 20000 * idx)
            changed = [RES_TOKEN, RES_MONEY]
            got = [
                {"goodsId": RES_TOKEN, "count": 100 * idx, "index": 0, "showType": 0, "overdue_time": 0},
                {"goodsId": RES_MONEY, "count": 20000 * idx, "index": 0, "showType": 0, "overdue_time": 0},
            ]
        return {"gameInfo": p.build_delta_game_info(goods_ids=changed, get_goods=got, instance=True)}

    def on_ChallengeVillageReqBody(self, req: dict[str, Any], notices: list):
        p = self._ensure_player()
        p.add_goods(RES_MONEY, 50000)
        p.add_goods(30002, 10)
        got = [
            {"goodsId": RES_MONEY, "count": 50000, "index": 0, "showType": 0, "overdue_time": 0},
            {"goodsId": 30002, "count": 10, "index": 0, "showType": 0, "overdue_time": 0},
        ]
        return {"addPerc": 100, "gameInfo": p.build_delta_game_info(goods_ids=[RES_MONEY, 30002], get_goods=got, instance=True)}

    def on_TowerChallengeReqBody(self, req: dict[str, Any], notices: list):
        p = self._ensure_player()
        binfo = req.get("battleInfo") or {}
        if int(binfo.get("battleResult") or 1) == 1:
            floor = int(p.data.get("tower_floor", 1))
            tw = self.gd.tower.get(floor) or {}
            p.data["tower_floor"] = floor + 1
            p.data["tower_max_floor"] = max(int(p.data.get("tower_max_floor", 1)), floor + 1)
            changed, got = [], []
            for pair in (tw.get("first_reward") or [[RES_TOKEN, 30], [RES_MONEY, 15000]]):
                if isinstance(pair, list) and len(pair) >= 2:
                    p.add_goods(int(pair[0]), int(pair[1]))
                    changed.append(int(pair[0]))
                    got.append({"goodsId": int(pair[0]), "count": int(pair[1]), "index": 0, "showType": 0, "overdue_time": 0})
            return {"gameInfo": p.build_delta_game_info(goods_ids=changed, get_goods=got, tower=True, instance=True)}
        return {"gameInfo": p.build_delta_game_info(tower=True)}

    def on_WantedQueryReqBody(self, req: dict[str, Any], notices: list):
        p = self._ensure_player()
        return {"mapRoles": [10007, 10035, 10011, 10005], "gameInfo": {}}

    def on_WantedBattleReqBody(self, req: dict[str, Any], notices: list):
        p = self._ensure_player()
        wid = int(req.get("wantedId") or 10001)
        p.data["wanted_cleared"][str(wid)] = 3
        p.add_goods(RES_MONEY, 30000)
        p.add_goods(RES_TOKEN, 40)
        got = [
            {"goodsId": RES_MONEY, "count": 30000, "index": 0, "showType": 0, "overdue_time": 0},
            {"goodsId": RES_TOKEN, "count": 40, "index": 0, "showType": 0, "overdue_time": 0},
        ]
        return {"gameInfo": p.build_delta_game_info(goods_ids=[RES_MONEY, RES_TOKEN], get_goods=got)}

    def on_LadderListReqBody(self, req: dict[str, Any], notices: list):
        p = self._ensure_player()
        rivals = []
        rival_defs = [
            (90001, "迪奥·布兰度", int(self.gd.generals.get(10005, {}).get("pic_id") or 140050), 95, [10005, 10019, 10043, 10007]),
            (90002, "吉良吉影", int(self.gd.generals.get(10041, {}).get("pic_id") or 140410), 90, [10041, 10018, 10004, 10012]),
            (90003, "究极生物卡兹", int(self.gd.generals.get(10019, {}).get("pic_id") or 140190), 80, [10019, 10043, 10005, 10013]),
            (90004, "世界·Dio", int(self.gd.generals.get(10068, {}).get("pic_id") or 140550), 60, [10068, 10069, 10018, 10012]),
        ]
        lv = max(1, int(p.data["level"]) - 1)
        for rid, name, pic, rank, team in rival_defs:
            rivals.append({
                "baseInfo": {
                    "id": rid,
                    "name_type": 0,
                    "name": name,
                    "level": lv,
                    "picId": pic,
                    "haloId": 101,
                    "picFrameId": 150001,
                    "fashionId": 0,
                    "titleId": 160001,
                    "ladderRank": rank,
                    "ladderMax": rank,
                    "leagueId": 0,
                    "leagueName": "",
                    "matchScore": 1000,
                    "is_online": True,
                    "logoutTime": 0,
                    "battleValue": 12000 + (100 - rank) * 200,
                    "licenceLevel": 2,
                    "vipLevel": 3,
                    "maxInstance": 100020,
                    "petInfo": [],
                    "agree_detail": True,
                    "group_id": 1,
                    "server_id": 1,
                    "group_name": "离线私服1区",
                },
                "formation": {
                    "adviserId": 1,
                    "generals": [
                        {
                            "general_id": gid,
                            "level": lv,
                            "star": 4,
                            "step": 2,
                            "picId": int(self.gd.generals.get(gid, {}).get("pic_id") or 140010),
                            "battleValue": 3000,
                        }
                        for gid in team if gid in self.gd.generals
                    ],
                    "reserves": [],
                    "supports": [],
                },
            })
        return {"ladders": rivals, "gameInfo": {}}

    def on_LadderBattleReqBody(self, req: dict[str, Any], notices: list):
        p = self._ensure_player()
        p.data["ladder_rank"] = max(1, int(p.data.get("ladder_rank", 100)) - 5)
        p.data["ladder_max"] = min(int(p.data.get("ladder_max", 100)), p.data["ladder_rank"])
        p.add_goods(RES_LADDER, 200)
        p.add_goods(RES_TOKEN, 50)
        got = [
            {"goodsId": RES_LADDER, "count": 200, "index": 0, "showType": 0, "overdue_time": 0},
            {"goodsId": RES_TOKEN, "count": 50, "index": 0, "showType": 0, "overdue_time": 0},
        ]
        return {"gameInfo": p.build_delta_game_info(base=True, goods_ids=[RES_LADDER, RES_TOKEN], get_goods=got)}

    # =========================================================================
    # 3. GENERAL (HERO) PROGRESSION — FULL UPGRADE, STAR, QUALITY, SKILL, EQUIP
    # =========================================================================

    def on_GeneralExpPropReqBody(self, req: dict[str, Any], notices: list):
        p = self._ensure_player()
        gid = int(req.get("generalId") or 0)
        if str(gid) not in p.data["generals"]:
            return {"gameInfo": {}}
        exp_map = {30001: 100, 30002: 500, 30003: 2000, 30004: 8000}
        changed: list[int] = []
        total_exp = 0
        for g in (req.get("goods") or []):
            item_id = int(g.get("goodsId") or 0)
            cnt = max(1, int(g.get("count") or 1))
            if p.consume_goods(item_id, cnt):
                changed.append(item_id)
                total_exp += exp_map.get(item_id, 500) * cnt
        if total_exp > 0:
            self._add_general_exp(p, gid, total_exp)
        return {"gameInfo": p.build_delta_game_info(base=True, goods_ids=changed, general_ids=[gid])}

    def on_GeneralRecruitReqBody(self, req: dict[str, Any], notices: list):
        p = self._ensure_player()
        gid = int(req.get("generalId") or 0)
        cfg = self.gd.generals.get(gid)
        if not cfg:
            return {"gameInfo": {}}
        soul_id = int(cfg.get("general_soul") or 0)
        need = int(cfg.get("soul_count") or 30)
        changed: list[int] = []
        if soul_id > 0 and p.get_goods(soul_id) >= need:
            p.consume_goods(soul_id, need)
            changed.append(soul_id)
        p.unlock_general(gid, level=1)
        return {"gameInfo": p.build_delta_game_info(base=True, goods_ids=changed, general_ids=[gid], history=True, pics=True, fashions=True)}

    def on_GeneralUpStarReqBody(self, req: dict[str, Any], notices: list):
        p = self._ensure_player()
        gid = int(req.get("generalId") or 0)
        gs = p.data["generals"].get(str(gid))
        if not gs:
            return {"gameInfo": {}}
        cfg = self.gd.generals.get(gid) or {}
        cur_star = int(gs.get("star", 3))
        if cur_star < 7:
            gs["star"] = cur_star + 1
            soul_id = int(cfg.get("general_soul") or 0)
            changed = []
            if soul_id > 0:
                p.consume_goods(soul_id, min(p.get_goods(soul_id), 20))
                changed.append(soul_id)
            p.consume_goods(RES_MONEY, min(p.get_goods(RES_MONEY), 5000))
            changed.append(RES_MONEY)
            return {"gameInfo": p.build_delta_game_info(base=True, goods_ids=changed, general_ids=[gid])}
        return {"gameInfo": {}}

    def on_PartnerActivateReqBody(self, req: dict[str, Any], notices: list):
        p = self._ensure_player()
        gid = int(req.get("generalId") or 0)
        pos = int(req.get("pos") or 1)
        gs = p.data["generals"].get(str(gid))
        if not gs:
            return {"gameInfo": {}}
        partner = list(gs.get("partner") or [0, 0, 0, 0, 0, 0])
        idx = max(0, min(5, pos - 1))
        partner[idx] = 1
        gs["partner"] = partner
        return {"gameInfo": p.build_delta_game_info(base=True, general_ids=[gid])}

    def on_PartnerComposeReqBody(self, req: dict[str, Any], notices: list):
        p = self._ensure_player()
        pid = int(req.get("partnerId") or 0)
        if pid > 0:
            p.add_goods(pid, 1)
            return {"gameInfo": p.build_delta_game_info(goods_ids=[pid])}
        return {"gameInfo": {}}

    def on_GeneralUpQualityReqBody(self, req: dict[str, Any], notices: list):
        p = self._ensure_player()
        gid = int(req.get("generalId") or 0)
        gs = p.data["generals"].get(str(gid))
        if not gs:
            return {"gameInfo": {}}
        gs["step"] = min(22, int(gs.get("step", 0)) + 1)
        gs["partner"] = [0, 0, 0, 0, 0, 0]
        p.consume_goods(RES_MONEY, min(p.get_goods(RES_MONEY), 5000))
        return {"gameInfo": p.build_delta_game_info(base=True, goods_ids=[RES_MONEY], general_ids=[gid])}

    def on_SkillUpLevelReqBody(self, req: dict[str, Any], notices: list):
        p = self._ensure_player()
        gid = int(req.get("generalId") or 0)
        pos = int(req.get("pos") or 1)
        gs = p.data["generals"].get(str(gid))
        if not gs:
            return {"gameInfo": {}}
        sks = gs.setdefault("skill_levels", {"1": 1, "2": 1})
        cur = int(sks.get(str(pos), 1))
        cap = max(1, int(gs.get("level", 1)))
        if req.get("isQuick"):
            sks[str(pos)] = max(cur, cap)
        else:
            sks[str(pos)] = min(cap, cur + 1)
        p.consume_goods(RES_MONEY, min(p.get_goods(RES_MONEY), 2000))
        return {"gameInfo": p.build_delta_game_info(base=True, goods_ids=[RES_MONEY], general_ids=[gid])}

    def on_PassiveUpLevelReqBody(self, req: dict[str, Any], notices: list):
        p = self._ensure_player()
        gid = int(req.get("generalId") or 0)
        pos = int(req.get("pos") or 1)
        gs = p.data["generals"].get(str(gid))
        if not gs:
            return {"gameInfo": {}}
        ps = gs.setdefault("passive_levels", {"1": 1})
        ps[str(pos)] = min(max(1, int(gs.get("level", 1))), int(ps.get(str(pos), 1)) + 1)
        p.consume_goods(RES_MONEY, min(p.get_goods(RES_MONEY), 2000))
        return {"gameInfo": p.build_delta_game_info(base=True, goods_ids=[RES_MONEY], general_ids=[gid])}

    def on_AwakenPassiveToDoReqBody(self, req: dict[str, Any], notices: list):
        p = self._ensure_player()
        gid = int(req.get("generalId") or 0)
        gs = p.data["generals"].get(str(gid))
        if not gs:
            return {"gameInfo": {}}
        gs["awake_level"] = min(6, int(gs.get("awake_level", 0)) + 1)
        # Unlock awakened portrait/skin if available
        cfg = self.gd.generals.get(gid) or {}
        aw_pic = int(cfg.get("awake_pic_id") or 0)
        if aw_pic > 0 and aw_pic not in gs.get("picIds", []):
            gs.setdefault("picIds", []).append(aw_pic)
            if aw_pic not in p.data["pic_ids"]:
                p.data["pic_ids"].append(aw_pic)
        return {"gameInfo": p.build_delta_game_info(base=True, general_ids=[gid], pics=True)}

    def on_GeneralBreakReqBody(self, req: dict[str, Any], notices: list):
        p = self._ensure_player()
        gid = int(req.get("generalId") or 0)
        gs = p.data["generals"].get(str(gid))
        if not gs:
            return {"gameInfo": {}}
        gs["break_level"] = min(3, int(gs.get("break_level", 0)) + 1)
        return {"gameInfo": p.build_delta_game_info(base=True, general_ids=[gid])}

    def on_GeneralUplevelEquipReqBody(self, req: dict[str, Any], notices: list):
        p = self._ensure_player()
        gid = int(req.get("generalId") or 0)
        etype = int(req.get("equip_type") or 1)
        gs = p.data["generals"].get(str(gid))
        if not gs:
            return {"gameInfo": {}}
        cfg = self.gd.generals.get(gid) or {}
        eqs = cfg.get("equip_info") or []
        idx = max(0, min(len(eqs) - 1, etype - 1)) if eqs else -1
        if idx >= 0 and eqs[idx] > 0:
            eid = str(eqs[idx])
            e = gs.setdefault("equips", {}).setdefault(eid, {"level": 1, "step": 0})
            e["level"] = int(e.get("level", 1)) + 1
            p.consume_goods(RES_MONEY, min(p.get_goods(RES_MONEY), 2000))
        return {"gameInfo": p.build_delta_game_info(base=True, goods_ids=[RES_MONEY], general_ids=[gid])}

    def on_GeneralUpstepEquipReqBody(self, req: dict[str, Any], notices: list):
        p = self._ensure_player()
        gid = int(req.get("generalId") or 0)
        etype = int(req.get("equip_type") or 1)
        gs = p.data["generals"].get(str(gid))
        if not gs:
            return {"gameInfo": {}}
        cfg = self.gd.generals.get(gid) or {}
        eqs = cfg.get("equip_info") or []
        idx = max(0, min(len(eqs) - 1, etype - 1)) if eqs else -1
        if idx >= 0 and eqs[idx] > 0:
            eid = str(eqs[idx])
            e = gs.setdefault("equips", {}).setdefault(eid, {"level": 1, "step": 0})
            e["step"] = int(e.get("step", 0)) + 1
        return {"gameInfo": p.build_delta_game_info(base=True, general_ids=[gid])}

    def on_GeneralTransferReqBody(self, req: dict[str, Any], notices: list):
        p = self._ensure_player()
        gid = int(req.get("generalId") or 0)
        gs = p.data["generals"].get(str(gid))
        if gs:
            gs["transfer_level"] = int(gs.get("transfer_level", 0)) + 1
            gs["is_show_transfer"] = True
        return {"gameInfo": p.build_delta_game_info(base=True, general_ids=[gid])}

    def on_GeneralUpAptitudeReqBody(self, req: dict[str, Any], notices: list):
        p = self._ensure_player()
        gid = int(req.get("generalId") or 0)
        gs = p.data["generals"].get(str(gid))
        if gs:
            gs["aptitude_level"] = int(gs.get("aptitude_level", 0)) + 1
        return {"gameInfo": p.build_delta_game_info(base=True, general_ids=[gid])}

    def on_FashionBuyReqBody(self, req: dict[str, Any], notices: list):
        p = self._ensure_player()
        pic_id = int(req.get("picId") or 0)
        if pic_id > 0:
            if pic_id not in p.data["pic_ids"]:
                p.data["pic_ids"].append(pic_id)
            pic_cfg = self.gd.item_pic.get(pic_id) or {}
            fid = int(pic_cfg.get("fashion_id") or 0)
            if fid > 0 and fid not in p.data["fashions"]:
                p.data["fashions"].append(fid)
            mg = int(pic_cfg.get("match_general") or 0)
            if str(mg) in p.data["generals"] and pic_id not in p.data["generals"][str(mg)]["picIds"]:
                p.data["generals"][str(mg)]["picIds"].append(pic_id)
                return {"gameInfo": p.build_delta_game_info(general_ids=[mg], pics=True, fashions=True)}
        return {"gameInfo": p.build_delta_game_info(pics=True, fashions=True)}

    def on_FashionWearReqBody(self, req: dict[str, Any], notices: list):
        p = self._ensure_player()
        gid = int(req.get("generalId") or 0)
        pic_id = int(req.get("picId") or 0)
        gs = p.data["generals"].get(str(gid))
        if gs and pic_id > 0:
            gs["picId"] = pic_id
            if pic_id not in gs["picIds"]:
                gs["picIds"].append(pic_id)
            return {"gameInfo": p.build_delta_game_info(general_ids=[gid])}
        return {"gameInfo": {}}

    def on_GeneralPsychicActivateReqBody(self, req: dict[str, Any], notices: list):
        p = self._ensure_player()
        gid = int(req.get("generalId") or 0)
        gs = p.data["generals"].get(str(gid))
        if gs:
            psy = gs.setdefault("psychic", {})
            nxt = len(psy) + 1
            if nxt <= 6:
                psy[str(nxt)] = 1
        return {"gameInfo": p.build_delta_game_info(base=True, general_ids=[gid])}

    # =========================================================================
    # 4. LOTTERY / CAMERA GACHA (念写招募)
    # =========================================================================

    def on_QueryIntegralReqBody(self, req: dict[str, Any], notices: list):
        p = self._ensure_player()
        return {"gameInfo": p.build_delta_game_info(base=True)}

    def on_NormalLotteryReqBody(self, req: dict[str, Any], notices: list):
        p = self._ensure_player()
        ltype = int(req.get("lottery_type") or 1)   # 1=普通(beer/soda), 2=高级(redwine), 3=典藏(champagne)
        lidx = int(req.get("lottery_index", 0))     # HXH_Tavern.lua: 0=单抽, 1=十连抽
        count = 10 if lidx >= 1 else 1

        cost_map = {1: (RES_BEER, 150), 2: (RES_REDWINE, 300), 3: (RES_CHAMPAGNE, 500), 4: (RES_SODA, 0)}
        cam_id, token_unit = cost_map.get(ltype, (RES_BEER, 150))
        changed: list[int] = []

        if p.get_goods(cam_id) >= count:
            p.consume_goods(cam_id, count)
            changed.append(cam_id)
        elif token_unit > 0:
            tcost = int(token_unit * count * (0.9 if count == 10 else 1.0))
            if p.get_goods(RES_TOKEN) >= tcost:
                p.consume_goods(RES_TOKEN, tcost)
                changed.append(RES_TOKEN)

        # Build authentic JOJO pool by aptitude based on camera tier (exclude fodder 大笨蛋)
        pool_src = self.gd.playable_jojo_ids or self.gd.open_general_ids
        s_pool = [g for g in pool_src if (self.gd.generals[g].get("aptitude") or 12) >= 14]
        a_pool = [g for g in pool_src if (self.gd.generals[g].get("aptitude") or 12) == 13]
        b_pool = [g for g in pool_src if (self.gd.generals[g].get("aptitude") or 12) <= 12]
        if not s_pool:
            s_pool = pool_src
        if not a_pool:
            a_pool = pool_src
        if not b_pool:
            b_pool = pool_src

        got: list[dict[str, Any]] = []
        new_gens: list[int] = []
        for i in range(count):
            r = random.random()
            if ltype == 3:
                gid = random.choice(s_pool)
            elif ltype == 2:
                gid = random.choice(s_pool if (r < 0.35 or i == count - 1) else a_pool)
            elif ltype == 1:
                if r < 0.15 or (count == 10 and i == count - 1):
                    gid = random.choice(s_pool)
                elif r < 0.55:
                    gid = random.choice(a_pool)
                else:
                    gid = random.choice(b_pool)
            else:
                gid = random.choice(a_pool if r < 0.3 else b_pool)

            if str(gid) not in p.data["generals"]:
                p.unlock_general(gid, level=1)
                new_gens.append(gid)
            else:
                soul_id = int(self.gd.generals[gid].get("general_soul") or 0)
                if soul_id > 0:
                    p.add_goods(soul_id, 30)
                    changed.append(soul_id)
            # HXH_TavernPopA.lua expects goodsId to always be a general ID for the 10-card display
            got.append({"goodsId": gid, "count": 1, "index": 0, "showType": 1, "overdue_time": 0})

        p.data["lottery_count"] = int(p.data.get("lottery_count", 0)) + count
        score_add = 10 * count
        p.add_goods(RES_LOTTERY_SCORE, score_add)
        changed.append(RES_LOTTERY_SCORE)
        # HXH_TavernPopA.lua:159 triggers SetButtonState() (Confirm/Again buttons) via trailing RESOURCE_LOTTERYSCORE!
        got.append({"goodsId": RES_LOTTERY_SCORE, "count": score_add, "index": 0, "showType": 1, "overdue_time": 0})
        print(f"[GACHA] type={ltype} count={count} new_heroes={new_gens}")
        return {
            "gameInfo": p.build_delta_game_info(
                base=True,
                goods_ids=changed,
                get_goods=got,
                general_ids=new_gens,
                lottery=True,
                history=bool(new_gens),
                pics=bool(new_gens),
                fashions=bool(new_gens),
            )
        }

    # =========================================================================
    # 5. MALL / SHOPS / ITEMS / BUY MONEY / BUY POWER
    # =========================================================================

    def _generate_mall_items(self, mtype: int) -> list[dict[str, Any]]:
        currency_map = {
            1: RES_MONEY,
            2: RES_LADDER,
            3: RES_LEAGUE,
            4: RES_HONOR,
            5: RES_LOTTERY_SCORE,
            6: RES_LEAGUE_SCORE,
            7: RES_RELIC,
        }
        cur = currency_map.get(mtype, RES_MONEY)
        # Curate authentic JOJO items & hero souls that all have exact table_language names
        souls = [
            int(self.gd.generals[g]["general_soul"])
            for g in self.gd.playable_jojo_ids
            if self.gd.generals[g].get("general_soul") in self.gd.item_lang_map
        ]
        base_items = [
            g for g in (30002, 30003, 30004, 30506, 30507, 31301, 35001, 33059, 33060, RES_BEER, RES_REDWINE, RES_CHAMPAGNE, RES_PSYCHIC)
            if g in self.gd.item_lang_map
        ]
        pool = list(dict.fromkeys(base_items + souls + self.gd.mall_curated_goods[:20]))
        if not pool:
            pool = [30002, 30003, 30004, RES_BEER, RES_REDWINE]
        chosen = random.sample(pool, min(8, len(pool)))
        items = []
        for idx, gid in enumerate(chosen, 1):
            price = 5000 if cur == RES_MONEY else 100
            items.append({
                "mall_id": mtype * 100 + idx,
                "mall_name": self.gd.resolve_item_lang_id(gid),
                "buy_limit": 1,
                "goods_id": [gid],
                "goods_count": [5 if gid >= 40000 or gid in (30002, 30003, 35001) else 1],
                "show_type": [0],
                "consume_type": cur,
                "original_price": price,
                "discount_price": price,
                "remain": 5,
                "picId": 0,
            })
        return items

    def on_MallListReqBody(self, req: dict[str, Any], notices: list):
        p = self._ensure_player()
        mtype = int(req.get("type") or 1)
        mkey = str(mtype)
        cur_items = p.data["mall_items"].get(mkey) or []
        # Auto-upgrade any legacy saved items with mall_name==0
        if not cur_items or any(int(it.get("mall_name") or 0) == 0 for it in cur_items):
            p.data["mall_items"][mkey] = self._generate_mall_items(mtype)
        return {"items": p.data["mall_items"][mkey], "gameInfo": {}}

    def on_MallListRefreshReqBody(self, req: dict[str, Any], notices: list):
        p = self._ensure_player()
        mtype = int(req.get("type") or 1)
        p.data["mall_items"][str(mtype)] = self._generate_mall_items(mtype)
        p.consume_goods(RES_TOKEN, min(p.get_goods(RES_TOKEN), 20))
        return {"items": p.data["mall_items"][str(mtype)], "gameInfo": p.build_delta_game_info(goods_ids=[RES_TOKEN])}

    def on_MallBuyReqBody(self, req: dict[str, Any], notices: list):
        p = self._ensure_player()
        mtype = int(req.get("type") or 1)
        mall_id = int(req.get("mallId") or 0)
        cnt = max(1, int(req.get("count") or 1))
        items = p.data["mall_items"].get(str(mtype)) or []
        changed, got = [], []
        for it in items:
            if int(it["mall_id"]) == mall_id and int(it["remain"]) > 0:
                cost_id = int(it["consume_type"])
                cost = int(it["discount_price"]) * cnt
                if p.consume_goods(cost_id, cost):
                    changed.append(cost_id)
                    it["remain"] = max(0, int(it["remain"]) - cnt)
                    for gid, gcnt in zip(it["goods_id"], it["goods_count"]):
                        p.add_goods(int(gid), int(gcnt) * cnt)
                        changed.append(int(gid))
                        got.append({"goodsId": int(gid), "count": int(gcnt) * cnt, "index": 0, "showType": 0, "overdue_time": 0})
                break
        return {"gameInfo": p.build_delta_game_info(goods_ids=changed, get_goods=got)}

    def on_QuickMallReqBody(self, req: dict[str, Any], notices: list):
        p = self._ensure_player()
        item_id = int(req.get("item_id") or 0)
        num = max(1, int(req.get("item_num") or 1))
        changed, got = [], []
        if item_id > 0:
            p.add_goods(item_id, num)
            changed.append(item_id)
            got.append({"goodsId": item_id, "count": num, "index": 0, "showType": 0, "overdue_time": 0})
        return {"gameInfo": p.build_delta_game_info(goods_ids=changed, get_goods=got)}

    def on_UsePropReqBody(self, req: dict[str, Any], notices: list):
        p = self._ensure_player()
        changed, got = [], []
        for g in (req.get("goodses") or []):
            gid = int(g.get("goodsId") or 0)
            cnt = max(1, int(g.get("count") or 1))
            if not p.consume_goods(gid, cnt):
                continue
            changed.append(gid)
            # Check chest / transfer / prop reward
            ch = self.gd.chest.get(gid) or self.gd.item_cimelia.get(gid)
            if ch:
                p.add_goods(RES_MONEY, 10000 * cnt)
                p.add_goods(RES_TOKEN, 50 * cnt)
                changed.extend([RES_MONEY, RES_TOKEN])
                got.append({"goodsId": RES_MONEY, "count": 10000 * cnt, "index": 0, "showType": 0, "overdue_time": 0})
                got.append({"goodsId": RES_TOKEN, "count": 50 * cnt, "index": 0, "showType": 0, "overdue_time": 0})
            else:
                # Generic power/money/exp item
                p.add_goods(RES_POWER, 60 * cnt)
                changed.append(RES_POWER)
                got.append({"goodsId": RES_POWER, "count": 60 * cnt, "index": 0, "showType": 0, "overdue_time": 0})
        return {"gameInfo": p.build_delta_game_info(base=True, goods_ids=changed, get_goods=got)}

    def on_SellGoodsReqBody(self, req: dict[str, Any], notices: list):
        p = self._ensure_player()
        changed = []
        total_money = 0
        for g in (req.get("goodses") or []):
            gid = int(g.get("goodsId") or 0)
            cnt = max(1, int(g.get("count") or 1))
            if p.consume_goods(gid, cnt):
                changed.append(gid)
                total_money += 500 * cnt
        if total_money > 0:
            p.add_goods(RES_MONEY, total_money)
            changed.append(RES_MONEY)
        return {"gameInfo": p.build_delta_game_info(goods_ids=changed)}

    def on_BuyMoneyReqBody(self, req: dict[str, Any], notices: list):
        p = self._ensure_player()
        cnt = max(1, int(req.get("count") or 1))
        p.consume_goods(RES_TOKEN, min(p.get_goods(RES_TOKEN), 20 * cnt))
        p.add_goods(RES_MONEY, 50000 * cnt)
        p.data["buy_money_count"] = int(p.data.get("buy_money_count", 0)) + cnt
        return {"gameInfo": p.build_delta_game_info(goods_ids=[RES_TOKEN, RES_MONEY], licence=True)}

    def on_BuyPowerReqBody(self, req: dict[str, Any], notices: list):
        p = self._ensure_player()
        p.consume_goods(RES_TOKEN, min(p.get_goods(RES_TOKEN), 50))
        p.add_goods(RES_POWER, 120)
        p.data["buy_power_count"] = int(p.data.get("buy_power_count", 0)) + 1
        return {"gameInfo": p.build_delta_game_info(goods_ids=[RES_TOKEN, RES_POWER], licence=True)}

    def on_BuyPlateReqBody(self, req: dict[str, Any], notices: list):
        p = self._ensure_player()
        p.consume_goods(RES_TOKEN, min(p.get_goods(RES_TOKEN), 50))
        p.add_goods(RES_GOLD_PLATE, 30)
        return {"gameInfo": p.build_delta_game_info(goods_ids=[RES_TOKEN, RES_GOLD_PLATE], licence=True)}

    # =========================================================================
    # 6. SIGN-IN, MAIL, ACTIVITIES, ADVISER, PET, RANK, CHAT (+ /gm COMMANDS)
    # =========================================================================

    def _build_sign_items(self, p: PlayerState) -> list[dict[str, Any]]:
        # 30 days of authentic JOJO sign-in rewards (all valid item IDs in table_item_*)
        schedule = [
            (RES_TOKEN, 100), (RES_MONEY, 50000), (RES_BEER, 2), (30003, 10), (RES_TOKEN, 150),
            (30506, 5), (RES_REDWINE, 2), (RES_MONEY, 80000), (35001, 5), (RES_TOKEN, 200),
            (30004, 5), (RES_PSYCHIC, 100), (RES_BEER, 3), (30507, 5), (RES_CHAMPAGNE, 1),
            (RES_MONEY, 100000), (31301, 5), (RES_TOKEN, 250), (33059, 5), (RES_REDWINE, 2),
            (30012, 10), (RES_MONEY, 120000), (RES_TOKEN, 300), (31102, 5), (RES_BEER, 5),
            (30013, 10), (RES_CHAMPAGNE, 2), (33060, 5), (30014, 10), (RES_TOKEN, 500),
        ]
        signed = set(p.data.get("sign_days") or [])
        items = []
        for day in range(1, 31):
            gid, cnt = schedule[(day - 1) % len(schedule)]
            items.append({
                "dayIndex": day,
                "good_id": gid,
                "good_count": cnt,
                "show_type": 0,
                "vip_limit": 2 if day % 5 == 0 else 0,
                "vip_sign": day in signed,
                "repair_sign": False,
            })
        return items

    def on_SignListReqBody(self, req: dict[str, Any], notices: list):
        p = self._ensure_player()
        return {"items": self._build_sign_items(p), "gameInfo": {}}

    def on_SignReqBody(self, req: dict[str, Any], notices: list):
        p = self._ensure_player()
        day = int(req.get("dayIndex") or (len(p.data.get("sign_days", [])) + 1))
        if day not in p.data["sign_days"]:
            p.data["sign_days"].append(day)
        p.data["sign_today"] = True
        items = self._build_sign_items(p)
        row = items[day - 1] if 1 <= day <= len(items) else items[0]
        gid, cnt = int(row["good_id"]), int(row["good_count"])
        p.add_goods(gid, cnt)
        got = [{"goodsId": gid, "count": cnt, "index": 0, "showType": 0, "overdue_time": 0}]
        return {
            "items": items,
            "gameInfo": p.build_delta_game_info(goods_ids=[gid], get_goods=got, sign=True),
        }

    def on_SignRewardReqBody(self, req: dict[str, Any], notices: list):
        p = self._ensure_player()
        days = int(req.get("days") or 3)
        if days not in p.data["sign_rewards"]:
            p.data["sign_rewards"].append(days)
        sr = self.gd.sign_reward.get(days) or {}
        gid = int(sr.get("reward_id") or RES_TOKEN)
        cnt = int(sr.get("reward_count") or 200)
        p.add_goods(gid, cnt)
        got = [{"goodsId": gid, "count": cnt, "index": 0, "showType": 0, "overdue_time": 0}]
        return {"gameInfo": p.build_delta_game_info(goods_ids=[gid], get_goods=got, sign=True)}

    def on_RecievePowerReqBody(self, req: dict[str, Any], notices: list):
        p = self._ensure_player()
        idx = int(req.get("index") or 4)
        power_map = {2: 50, 4: 100, 6: 50}
        amt = power_map.get(idx, 60)
        got_list = p.data.setdefault("instance_power", [])
        if idx not in got_list:
            got_list.append(idx)
        p.add_goods(RES_POWER, amt)
        got = [{"goodsId": RES_POWER, "count": amt, "index": 0, "showType": 0, "overdue_time": 0}]
        return {"gameInfo": p.build_delta_game_info(goods_ids=[RES_POWER], get_goods=got, mix=True, licence=True)}

    def on_UpLevelRewardReqBody(self, req: dict[str, Any], notices: list):
        p = self._ensure_player()
        idx = int(req.get("index") or 1)
        row = self.gd.uplevel_reward.get(idx) or {}
        claimed = p.data.setdefault("level_rewards", [])
        if idx not in claimed:
            claimed.append(idx)
        pairs = row.get("level_reward") or [[RES_TOKEN, 200]]
        changed, got, new_gens = [], [], []
        for pair in pairs:
            if not isinstance(pair, (list, tuple)) or len(pair) < 2:
                continue
            gid, amt = int(pair[0]), int(pair[1])
            if gid in self.gd.generals:
                p.unlock_general(gid, level=1)
                new_gens.append(gid)
            else:
                p.add_goods(gid, amt)
                changed.append(gid)
            got.append({"goodsId": gid, "count": amt, "index": 0, "showType": 0, "overdue_time": 0})
        return {"gameInfo": p.build_delta_game_info(goods_ids=changed, get_goods=got, general_ids=new_gens, mix=True)}

    def on_LoginRewardReqBody(self, req: dict[str, Any], notices: list):
        p = self._ensure_player()
        idx = int(req.get("index") or 1)
        row = self.gd.continue_login.get(idx) or {}
        r_ids = row.get("reward_goods") or [10005]  # Day 2 吸血鬼迪奥!
        r_cnts = row.get("reward_count") or [1]
        changed, got, new_gens = [], [], []
        for i, gid in enumerate(r_ids):
            gi = int(gid)
            amt = int(r_cnts[i]) if i < len(r_cnts) else 1
            if gi in self.gd.generals:
                p.unlock_general(gi, level=1)
                new_gens.append(gi)
            else:
                p.add_goods(gi, amt)
                changed.append(gi)
            got.append({"goodsId": gi, "count": amt, "index": 0, "showType": 0, "overdue_time": 0})
        p.data["login_today_reward"] = True
        return {"gameInfo": p.build_delta_game_info(goods_ids=changed, get_goods=got, general_ids=new_gens, mix=True)}

    def on_GetMailListReqBody(self, req: dict[str, Any], notices: list):
        p = self._ensure_player()
        mails = []
        for m in (p.data.get("mails") or []):
            mails.append({
                "type": int(m.get("type", 1)),
                "mailId": str(m.get("mail_id", 1)),
                "title": str(m.get("title", "")),
                "title_arg": "",
                "content": str(m.get("content", "")),
                "content_type": "",
                "attachment": list(m.get("attachment") or []),
                "is_read": bool(m.get("is_read", False)),
                "is_attachment": bool(m.get("is_attachment", False)),
                "createtime": int(m.get("createtime", int(time.time()))),
                "rank_change": 0,
                "goodsInfo": list(m.get("attachment") or []),
            })
        mz = self.reg.encode_struct("MailInfoZip", {"mails": mails})
        unread = sum(1 for m in mails if not m["is_read"])
        unreward = sum(1 for m in mails if m["attachment"] and not m["is_attachment"])
        return {
            "mailBoxs": [{"boxType": 1, "unReadCount": unread, "unReward": unreward}],
            "mails": compress_blob(mz),
        }

    def on_GetMailDetailReqBody(self, req: dict[str, Any], notices: list):
        p = self._ensure_player()
        mids = set(str(x) for x in (req.get("mailIds") or []))
        for m in (p.data.get("mails") or []):
            if str(m.get("mail_id")) in mids:
                m["is_read"] = True
        return {}

    def on_RemoveMailsReqBody(self, req: dict[str, Any], notices: list):
        p = self._ensure_player()
        mids = set(str(x) for x in (req.get("mailIds") or []))
        p.data["mails"] = [m for m in (p.data.get("mails") or []) if str(m.get("mail_id")) not in mids]
        return {}

    def on_SaveAttachmentReqBody(self, req: dict[str, Any], notices: list):
        p = self._ensure_player()
        mids = set(str(x) for x in (req.get("mailIds") or []))
        changed, got = [], []
        for m in (p.data.get("mails") or []):
            if (not mids or str(m["mail_id"]) in mids) and not m.get("is_attachment"):
                m["is_read"] = True
                m["is_attachment"] = True
                for att in (m.get("attachment") or []):
                    p.add_goods(int(att["goodsId"]), int(att["count"]))
                    changed.append(int(att["goodsId"]))
                    got.append(att)
        return {"gameInfo": p.build_delta_game_info(goods_ids=changed, get_goods=got)}

    def on_QueryActivitysReqBody(self, req: dict[str, Any], notices: list):
        p = self._ensure_player()
        az = self.reg.encode_struct("ActivityInfoZip", {"activities": p.build_activities()})
        return {"activities": compress_blob(az)}

    def on_ActivityRewardReqBody(self, req: dict[str, Any], notices: list):
        p = self._ensure_player()
        act_type = int(req.get("type") or 0)
        act_index = int(req.get("index") or 0)
        reward_idx = int(req.get("rewardIndex") or 1)
        acts = p.build_activities()
        target = next((a for a in acts if a["type"] == act_type and a["index"] == act_index), None)
        act_st = p.data.setdefault("activity_state", {
            "continue_login_days": 4,
            "continue_login_today_reward": False,
            "mission_201_claimed": [1, 2],
            "mission_202_claimed": [42, 43],
        })
        changed, got, new_gens = [], [], []
        if target is not None:
            if act_type == 1:  # 七天连续登录
                day_idx = max(1, min(len(target.get("rewards") or []), reward_idx))
                goods_list = (target["rewards"][day_idx - 1]).get("goodsInfo") or []
                act_st["continue_login_days"] = max(int(act_st.get("continue_login_days", 0)), day_idx)
                act_st["continue_login_today_reward"] = True
                for item in goods_list:
                    gid, amt = int(item["goodsId"]), int(item["count"])
                    if gid in self.gd.generals:
                        p.unlock_general(gid, level=1)
                        new_gens.append(gid)
                    else:
                        p.add_goods(gid, amt)
                        changed.append(gid)
                    got.append({"goodsId": gid, "count": amt, "index": 0, "showType": 0, "overdue_time": 0})
            elif act_type == 15:  # 专题献礼 / 升星挑战
                m_row = next((m for m in (target.get("missions") or []) if int(m["mission_type"]) == reward_idx), None)
                key = "mission_201_claimed" if act_index == 201 else "mission_202_claimed"
                claimed = act_st.setdefault(key, [])
                if reward_idx not in claimed:
                    claimed.append(reward_idx)
                if m_row:
                    for item in (m_row.get("rewards") or []):
                        gid, amt = int(item["goodsId"]), int(item["count"])
                        if gid in self.gd.generals:
                            p.unlock_general(gid, level=1)
                            new_gens.append(gid)
                        else:
                            p.add_goods(gid, amt)
                            changed.append(gid)
                        got.append({"goodsId": gid, "count": amt, "index": 0, "showType": 0, "overdue_time": 0})
        return {
            "gameInfo": p.build_delta_game_info(
                goods_ids=changed,
                get_goods=got,
                general_ids=new_gens,
                activities=True,
                mix=True,
            )
        }

    def on_UpLevelRankReqBody(self, req: dict[str, Any], notices: list):
        p = self._ensure_player()
        rank_items = [
            {"roleId": int(p.data.get("role_id", 10001)), "rank": 1, "name": str(p.data.get("name", "空条承太郎")), "rewardTime": "2026-12-10 14:22"},
            {"roleId": 91001, "rank": 2, "name": "世界·Dio本尊", "rewardTime": "2026-12-10 15:08"},
            {"roleId": 91008, "rank": 3, "name": "究极生物卡兹", "rewardTime": "2026-12-10 16:45"},
            {"roleId": 91013, "rank": 4, "name": "黄金绅士大乔", "rewardTime": "2026-12-10 18:19"},
            {"roleId": 91007, "rank": 5, "name": "下一句话是", "rewardTime": "2026-12-10 20:03"},
            {"roleId": 91012, "rank": 6, "name": "神砂岚瓦姆乌", "rewardTime": "2026-12-11 09:31"},
            {"roleId": 91004, "rank": 7, "name": "杜王町上班族", "rewardTime": "2026-12-11 11:52"},
            {"roleId": 91002, "rank": 8, "name": "绿宝石水花", "rewardTime": "2026-12-11 14:16"},
            {"roleId": 91003, "rank": 9, "name": "银色战车波波", "rewardTime": "2026-12-11 17:40"},
            {"roleId": 91005, "rank": 10, "name": "波纹战士西撒", "rewardTime": "2026-12-12 08:25"},
        ]
        return {"rankItem": rank_items}

    def on_AdviserUpLevelReqBody(self, req: dict[str, Any], notices: list):
        p = self._ensure_player()
        aid = int(req.get("adviserId") or 1)
        adv = p.data["advisers"].setdefault(str(aid), {"adviserId": aid, "level": 1, "battleValue": 500, "levelfa_times": 0, "last_addTime": 0, "reward_count": 0})
        adv["level"] = int(adv.get("level", 1)) + 1
        adv["battleValue"] = adv["level"] * 500
        return {"gameInfo": p.build_delta_game_info(base=True, adviser_ids=[aid])}

    def on_AdviserComposeReqBody(self, req: dict[str, Any], notices: list):
        p = self._ensure_player()
        aid = int(req.get("adviserId") or 1)
        p.data["advisers"].setdefault(str(aid), {"adviserId": aid, "level": 1, "battleValue": 500, "levelfa_times": 0, "last_addTime": 0, "reward_count": 0})
        return {"gameInfo": p.build_delta_game_info(base=True, adviser_ids=[aid])}

    def on_PetGetReqBody(self, req: dict[str, Any], notices: list):
        p = self._ensure_player()
        pid = int(req.get("pet_id") or 1)
        p.data["pets"].setdefault(str(pid), {"pet_id": pid, "step": 0, "star": 1, "situtation": 0, "is_hidden": False, "hat_expireTime": 0})
        return {"gameInfo": p.build_delta_game_info(pet_ids=[pid])}

    def on_PetLevelUpReqBody(self, req: dict[str, Any], notices: list):
        p = self._ensure_player()
        pid = int(req.get("pet_id") or 1)
        pet = p.data["pets"].setdefault(str(pid), {"pet_id": pid, "step": 0, "star": 1, "situtation": 0, "is_hidden": False, "hat_expireTime": 0})
        pet["star"] = int(pet.get("star", 1)) + 1
        return {"gameInfo": p.build_delta_game_info(pet_ids=[pid])}

    def on_RankItemInfoReqBody(self, req: dict[str, Any], notices: list):
        p = self._ensure_player()
        bv_all, _, _ = p.calc_total_battle_values()
        item = {
            "rank": 1,
            "value": bv_all,
            "info": p.data.get("league_name", ""),
            "baseInfo": p.build_role_brief_info(),
        }
        rz = self.reg.encode_struct("RankRoleItemsZip", {"items": [item]})
        return {"items": compress_blob(rz)}

    def on_CheckProcessReqBody(self, req: dict[str, Any], notices: list):
        p = self._ensure_player()
        req_types = req.get("types") or []
        all_procs = {int(pr["type"]): pr for pr in p.build_progresses()}
        out = []
        for t in req_types:
            ti = int(t)
            out.append(all_procs.get(ti, {"type": ti, "info": 0, "leftTime": 0}))
        return {"processes": out}

    def _build_league_info(self, p: PlayerState) -> dict[str, Any]:
        lg = p.data.get("league")
        if not lg:
            return {
                "info": {
                    "leagueId": 0, "picId": 140330, "picFrameId": 150001,
                    "name": "", "level": 1, "exp": 0, "rank": 0, "curNum": 0,
                    "introduce": "", "notice": "", "join_condition": 0, "join_level": 1,
                },
                "members": [], "applicants": [], "picIds": [], "picFrameIds": [],
                "instances": [], "openInstanceIds": [],
            }
        me = {
            "monarchbase": p.build_role_brief_info(),
            "officialId": 1,
            "contribution": int(lg.get("donate", 0)),
            "is_donate": False,
        }
        return {
            "info": {
                "leagueId": int(lg["leagueId"]),
                "picId": int(p.data["picId"]),
                "picFrameId": int(p.data["picFrameId"]),
                "name": str(lg["name"]),
                "level": int(lg.get("level", 1)),
                "exp": int(lg.get("exp", 0)),
                "rank": 1,
                "curNum": 1,
                "introduce": str(lg.get("introduce", "史比特瓦根财团离线公会")),
                "notice": str(lg.get("notice", "欢迎加入离线公会！")),
                "join_condition": 0,
                "join_level": 1,
            },
            "members": [me],
            "applicants": [],
            "picIds": [int(p.data["picId"])],
            "picFrameIds": [int(p.data["picFrameId"])],
            "instances": [],
            "openInstanceIds": [],
        }

    def on_LeagueInfoReqBody(self, req: dict[str, Any], notices: list):
        p = self._ensure_player()
        li = self._build_league_info(p)
        blob = compress_blob(self.reg.encode_struct("LeagueInfo", li))
        return {"gameInfo": {}, "info": blob}

    def on_LeagueCreateReqBody(self, req: dict[str, Any], notices: list):
        p = self._ensure_player()
        name = str(req.get("name") or "星尘十字军").strip() or "星尘十字军"
        intro = str(req.get("introduce") or "替身使者会相互吸引").strip()
        p.data["league"] = {
            "leagueId": 1001, "name": name, "introduce": intro,
            "notice": "欢迎来到离线服公会！", "level": 3, "exp": 0, "donate": 0,
        }
        p.data["league_id"] = 1001
        p.data["league_name"] = name
        li = self._build_league_info(p)
        return {"gameInfo": p.build_delta_game_info(base=True), "info": li}

    def on_LeagueSearchReqBody(self, req: dict[str, Any], notices: list):
        sample = {
            "leagueId": 1001, "picId": 140330, "picFrameId": 150001,
            "name": "史比特瓦根财团", "level": 5, "exp": 0, "rank": 1, "curNum": 1,
            "introduce": "离线服官方推荐公会", "notice": "", "join_condition": 0, "join_level": 1,
        }
        return {"info": [sample]}

    def on_LeagueApplyReqBody(self, req: dict[str, Any], notices: list):
        p = self._ensure_player()
        p.data["league"] = {
            "leagueId": 1001, "name": "史比特瓦根财团", "introduce": "离线服官方推荐公会",
            "notice": "欢迎加入史比特瓦根财团！", "level": 5, "exp": 0, "donate": 0,
        }
        p.data["league_id"] = 1001
        p.data["league_name"] = "史比特瓦根财团"
        li = self._build_league_info(p)
        blob = compress_blob(self.reg.encode_struct("LeagueInfo", li))
        return {"gameInfo": p.build_delta_game_info(base=True), "info": blob}

    # =========================================================================
    # 7. MISSIONS, WONDERLAND (杜王町), POTATO CARDS (卡片)
    # =========================================================================

    def on_MissionListReqBody(self, req: dict[str, Any], notices: list):
        return {"gathers": []}

    def on_MissionRewardReqBody(self, req: dict[str, Any], notices: list):
        p = self._ensure_player()
        mid = int(req.get("missionId") or 0)
        if mid > 0 and mid not in p.data["mission_rewarded"]:
            p.data["mission_rewarded"].append(mid)
        p.add_goods(RES_TOKEN, 50)
        p.add_goods(RES_MONEY, 10000)
        got = [
            {"goodsId": RES_TOKEN, "count": 50, "index": 0, "showType": 0, "overdue_time": 0},
            {"goodsId": RES_MONEY, "count": 10000, "index": 0, "showType": 0, "overdue_time": 0},
        ]
        return {
            "gameInfo": p.build_delta_game_info(base=True, goods_ids=[RES_TOKEN, RES_MONEY], get_goods=got),
            "info": {},
            "finishId": mid,
        }

    def on_MissionActiveReqBody(self, req: dict[str, Any], notices: list):
        p = self._ensure_player()
        p.add_goods(RES_TOKEN, 100)
        got = [{"goodsId": RES_TOKEN, "count": 100, "index": 0, "showType": 0, "overdue_time": 0}]
        return {"gameInfo": p.build_delta_game_info(goods_ids=[RES_TOKEN], get_goods=got)}

    def _build_wonderland_role(self, p: PlayerState, scene_id: int, x: int = 800, y: int = 400) -> dict[str, Any]:
        return {
            "posInfo": {
                "posItem": {
                    "joiner_id": int(p.data["role_id"]),
                    "sceneType": 1,
                    "sceneId": scene_id,
                    "posState": 0,
                    "joinerType": 0,  # SCENE_ITEM_TYPE_ROLE = 0
                    "scene_x": x,
                    "scene_y": y,
                },
                "battleMode": 0,
                "hpPre": 100.0,
                "curGenerals": [],
            },
            "mobsKillCount": 0,
            "evil_value": 0,
        }

    def on_WonderlandEnterReqBody(self, req: dict[str, Any], notices: list):
        p = self._ensure_player()
        scene_id = int(req.get("id") or 1)
        x, y = 800, 400
        p.data["wonderland_scene"] = scene_id
        p.data["wonderland_x"] = x
        p.data["wonderland_y"] = y
        self_pos = {
            "posItem": {
                "joiner_id": int(p.data["role_id"]),
                "sceneType": 1,
                "sceneId": scene_id,
                "posState": 0,
                "joinerType": 0,
                "scene_x": x,
                "scene_y": y,
            },
            "roleBase": p.build_role_brief_info(),
            "hpPre": 100.0,
            "recovery_hp": 100.0,
            "buildId": 0,
            "clickTime": 0,
            "deadProtectTime": 0,
            "battleProtectTime": 0,
            "invincibleTime": 0,
            "fasterTime": 0,
            "frozenTime": 0,
            "otherBase": [],
            "battleMode": 0,
            "kill_combo": 0,
            "kill_time": 0,
            "kill_rank": 0,
            "evil_value": 0,
        }
        pos_list = [self_pos]
        # Populate Morioh (杜王町) with 12 lively JOJO bot players (with titles, halos & pets!)
        bot_roster = [
            (92001, "世界·Dio本尊",   62, 140550, 160007, 501, 560,  340, 1),
            (92002, "绿宝石水花",      48, 140170, 160010, 301, 980,  460, 1),
            (92003, "银色战车波波",    45, 140010, 160008, 201, 1120, 310, 0),
            (92004, "杜王町上班族",    55, 140410, 160011, 401, 680,  510, 1),
            (92005, "波纹战士西撒",    41, 140350, 160009, 201, 1260, 420, 0),
            (92006, "究极生物卡兹",    68, 140190, 160006, 701, 450,  470, 1),
            (92007, "下一句话是",      58, 140440, 160010, 401, 910,  260, 0),
            (92008, "神砂岚瓦姆乌",    60, 140430, 160005, 501, 1420, 360, 1),
            (92009, "吸血鬼迪奥sama",  52, 140050, 160005, 301, 340,  290, 0),
            (92010, "黄金绅士大乔",    64, 140490, 160010, 501, 1080, 540, 1),
            (92011, "黑发恋爱少女",    36, 140140, 160002, 101, 740,  280, 0),
            (92012, "巴斯特女神",      39, 140040, 160002, 101, 1320, 520, 0),
        ]
        for bid, bname, blv, bpic, btitle, bhalo, bx, by, has_pet in bot_roster:
            bpets = [{"pet_id": 1, "step": 0, "star": 2, "situtation": 1, "is_hidden": False, "hat_expireTime": 0}] if has_pet else []
            pos_list.append({
                "posItem": {
                    "joiner_id": bid,
                    "sceneType": 1,
                    "sceneId": scene_id,
                    "posState": 0,
                    "joinerType": 0,
                    "scene_x": bx,
                    "scene_y": by,
                },
                "roleBase": {
                    "id": bid,
                    "name_type": 0,
                    "name": bname,
                    "level": blv,
                    "picId": bpic,
                    "haloId": bhalo,
                    "picFrameId": 150001,
                    "fashionId": 0,
                    "titleId": btitle,
                    "ladderRank": 20 + (bid % 50),
                    "ladderMax": 20,
                    "leagueId": 1001,
                    "leagueName": "史比特瓦根财团",
                    "matchScore": 1200,
                    "is_online": True,
                    "logoutTime": 0,
                    "battleValue": 80000 + blv * 2500,
                    "licenceLevel": 3,
                    "vipLevel": 5,
                    "maxInstance": 100050,
                    "petInfo": bpets,
                    "agree_detail": True,
                    "group_id": 1,
                    "server_id": 1,
                    "group_name": "离线私服1区",
                },
                "hpPre": 100.0,
                "recovery_hp": 100.0,
                "buildId": 0,
                "clickTime": 0,
                "deadProtectTime": 0,
                "battleProtectTime": 0,
                "invincibleTime": 0,
                "fasterTime": 0,
                "frozenTime": 0,
                "otherBase": [],
                "battleMode": 0,
                "kill_combo": 0,
                "kill_time": 0,
                "kill_rank": 0,
                "evil_value": 0,
            })
        return {
            "roleInfo": self._build_wonderland_role(p, scene_id, x, y),
            "posInfos": pos_list,
            "sceneId": scene_id,
        }

    def on_WonderlandMoveReqBody(self, req: dict[str, Any], notices: list):
        p = self._ensure_player()
        x = int(req.get("scene_x") or 800)
        y = int(req.get("scene_y") or 400)
        scene_id = int(p.data.get("wonderland_scene", 1))
        p.data["wonderland_x"] = x
        p.data["wonderland_y"] = y
        return {"roleInfo": [self._build_wonderland_role(p, scene_id, x, y)]}

    def on_WonderlandLeaveReqBody(self, req: dict[str, Any], notices: list):
        return {}

    def on_WonderlandCollectionReqBody(self, req: dict[str, Any], notices: list):
        p = self._ensure_player()
        p.add_goods(RES_PSYCHIC, 100)
        p.add_goods(RES_MONEY, 20000)
        got = [
            {"goodsId": RES_PSYCHIC, "count": 100, "index": 0, "showType": 0, "overdue_time": 0},
            {"goodsId": RES_MONEY, "count": 20000, "index": 0, "showType": 0, "overdue_time": 0},
        ]
        return {"gameInfo": p.build_delta_game_info(goods_ids=[RES_PSYCHIC, RES_MONEY], get_goods=got)}

    def on_WonderlandAddBloodReqBody(self, req: dict[str, Any], notices: list):
        return {"gameInfo": {}}

    def on_WonderlandFasterReqBody(self, req: dict[str, Any], notices: list):
        return {"gameInfo": {}}

    def on_WonderlandBattleModeReqBody(self, req: dict[str, Any], notices: list):
        return {}

    def on_CraftQueryListReqBody(self, req: dict[str, Any], notices: list):
        return {
            "index": 1,
            "roleinfos": [],
            "score": 1000,
            "rank": 1,
            "rank_self": 1,
            "zone": 1,
            "group_name": ["离线私服1区"],
        }

    def on_EnterChatReqBody(self, req: dict[str, Any], notices: list):
        ch = int(req.get("channel_id") or 0)
        return {"channel_id": ch, "channel_count": 1}

    def on_ChatHistroyReqBody(self, req: dict[str, Any], notices: list):
        cz = self.reg.encode_struct("ChatMessageChunk", {"chats": self.chat_history[-30:]})
        return {"chats": compress_blob(cz)}

    def on_SendChatReqBody(self, req: dict[str, Any], notices: list):
        p = self._ensure_player()
        content = str(req.get("content") or "").strip()
        ctype = int(req.get("type") or 1)
        now = int(time.time())

        if content.startswith("__RADAR_CMD__:"):
            action = content.split(":", 1)[1].strip().lower()
            if action == "run":
                self.radar.run_8team_2match_league()
            elif action == "reset":
                self.radar.reset_all()
            payload_str = json.dumps(
                self.radar.build_client_payload(),
                ensure_ascii=False,
                separators=(",", ":"),
            )
            radar_msg = {
                "type": 1,
                "channel_id": 1,
                "chat_id": self.next_chat_id,
                "sender_id": 0,
                "sender_name": "RADAR",
                "sender_level": 1,
                "sender_licence": 1,
                "sender_pic": 0,
                "sender_picFrame": 0,
                "sender_title": 0,
                "sender_league_id": 0,
                "sender_league_name": "",
                "send_time": now,
                "content_type": "client_radar_json",
                "content": payload_str,
                "receiver_id": 0,
                "receiver_name": "",
                "show_type": 0,
                "show_uid": 0,
                "sender_group_id": 1,
            }
            notice_bytes = self.reg.encode_struct("ChatMessageNotice", {"chatinfos": [radar_msg]})
            notices.append((22010, notice_bytes))
            return {"gameInfo": {}}

        msg_obj = {
            "type": ctype,
            "channel_id": 1,
            "chat_id": self.next_chat_id,
            "sender_id": int(p.data["role_id"]),
            "sender_name": str(p.data["name"]),
            "sender_level": int(p.data["level"]),
            "sender_licence": int(p.data.get("licence_level", 2)),
            "sender_pic": int(p.data["picId"]),
            "sender_picFrame": int(p.data["picFrameId"]),
            "sender_title": int(p.data["titleId"]),
            "sender_league_id": int(p.data.get("league_id", 0)),
            "sender_league_name": str(p.data.get("league_name", "")),
            "send_time": now,
            "content_type": "",
            "content": content,
            "receiver_id": 0,
            "receiver_name": "",
            "show_type": 0,
            "show_uid": 0,
            "sender_group_id": 1,
        }
        self.next_chat_id += 1
        self.chat_history.append(msg_obj)

        # In-game GM commands for offline sandbox convenience!
        gi = {}
        if content.startswith("/gm"):
            gi = self._exec_gm(p, content)
        return {"gameInfo": gi}

    def _exec_gm(self, p: PlayerState, cmd: str) -> dict[str, Any]:
        parts = cmd.split()
        sub = parts[1].lower() if len(parts) > 1 else "help"
        if sub == "allhero":
            lv = int(parts[2]) if len(parts) > 2 and parts[2].isdigit() else int(p.data["level"])
            p.unlock_all_generals(level=lv)
            print(f"[GM] Unlocked all {len(p.data['generals'])} heroes at lv {lv}!")
            return p.build_delta_game_info(
                base=True,
                general_ids=[int(k) for k in p.data["generals"]],
                history=True,
                pics=True,
                fashions=True,
            )
        if sub in ("gold", "money"):
            p.add_goods(RES_MONEY, 10000000)
            return p.build_delta_game_info(goods_ids=[RES_MONEY])
        if sub in ("gem", "token"):
            p.add_goods(RES_TOKEN, 100000)
            return p.build_delta_game_info(goods_ids=[RES_TOKEN])
        if sub == "camera":
            for cid in (RES_BEER, RES_REDWINE, RES_CHAMPAGNE, RES_DOLL):
                p.add_goods(cid, 50)
            return p.build_delta_game_info(goods_ids=[RES_BEER, RES_REDWINE, RES_CHAMPAGNE, RES_DOLL])
        if sub == "lv" and len(parts) > 2 and parts[2].isdigit():
            p.data["level"] = max(1, min(120, int(parts[2])))
            return p.build_delta_game_info(base=True)
        if sub == "vip" and len(parts) > 2 and parts[2].isdigit():
            p.data["vip_level"] = max(0, min(15, int(parts[2])))
            return p.build_delta_game_info(base=True)
        if sub == "power":
            p.add_goods(RES_POWER, 500)
            return p.build_delta_game_info(goods_ids=[RES_POWER])
        if sub == "items":
            changed = []
            for gid in (30001, 30002, 30003, 30004, 30012, 30013, 30014, 30506, 30507, 31101, 31102, 31301, 35001, 39001, 39002, 39003):
                p.add_goods(gid, 100)
                changed.append(gid)
            for pid in range(60011, 60080):
                if pid in self.gd.item_partner:
                    p.add_goods(pid, 50)
                    changed.append(pid)
            return p.build_delta_game_info(goods_ids=changed)
        if sub == "chapter":
            ch_max = int(parts[2]) if len(parts) > 2 and parts[2].isdigit() else 5
            unlocked = []
            for cid in range(1, min(17, ch_max + 1)):
                ch = self.gd.chapters_normal.get(cid)
                if not ch:
                    continue
                for mid in (ch.get("chapter_pack") or []):
                    if isinstance(mid, int):
                        p.data["mobs"][str(mid)] = {
                            "dayTime": 0, "star": 3, "allTime": 1, "buyTime": 0,
                            "chestReward": False, "firstReward": True,
                        }
                        unlocked.append(mid)
                        inst = self.gd.instances.get(mid)
                        if inst and int(inst.get("open_elite") or 0) > 0:
                            em = int(inst["open_elite"])
                            p.data["mobs"].setdefault(str(em), {
                                "dayTime": 0, "star": 0, "allTime": 0, "buyTime": 0,
                                "chestReward": False, "firstReward": False,
                            })
            # Ensure next chapter stage 1 is also unlocked
            nxt_ch = self.gd.chapters_normal.get(ch_max + 1)
            if nxt_ch and nxt_ch.get("chapter_pack"):
                nxt_mid = int(nxt_ch["chapter_pack"][0])
                p.data["mobs"].setdefault(str(nxt_mid), {
                    "dayTime": 0, "star": 0, "allTime": 0, "buyTime": 0,
                    "chestReward": False, "firstReward": False,
                })
            print(f"[GM] Unlocked chapters 1..{ch_max} ({len(unlocked)} stages)")
            return p.build_delta_game_info(base=True, mobs=True)
        return {}
