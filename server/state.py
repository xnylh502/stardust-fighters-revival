"""Persistent player state and GameInfo snapshot / delta generator."""

from __future__ import annotations

import json
import time
from pathlib import Path
from typing import Any

from .gamedata import GameData
from .stats import build_general_info

# Core resource goods IDs (EGoodsId)
RES_MONEY = 20001       # 游戏币/金币
RES_TOKEN = 20002       # 元宝/钻石
RES_POWER = 20003       # 体力
RES_LADDER = 20004      # 天梯积分
RES_LEAGUE_SCORE = 20005
RES_PSYCHIC = 20006     # 念力果
RES_LEAGUE = 20007      # 联盟币
RES_RELIC = 20008       # 遗迹币
RES_PROMISE = 20009     # 许愿牌
RES_LIEREN = 20010      # 猎人币
RES_ROLE_EXP = 20011    # 角色经验
RES_VIP_EXP = 20012     # VIP经验
RES_GINSENG = 20013
RES_LOTTERY_SCORE = 20014
RES_GOLD_PLATE = 20015  # 能量胶囊
RES_WANTED = 20016
RES_ARREST = 20017
RES_HUNT = 20018
RES_HONOR = 20019
RES_BEER = 20020        # 普通相机
RES_REDWINE = 20021     # 高档相机
RES_CHAMPAGNE = 20022   # 典藏相机
RES_SODA = 20023        # 苏打水
RES_DOLL = 20024        # 限定相机
RES_DUST = 20025
RES_CRYSTAL = 20026
RES_PERMIT_EXP = 20027
RES_STARDUST = 20029
RES_STARSAND = 20030
RES_LEAF = 20031
RES_LAVA = 20032


class PlayerState:
    """In-memory + JSON-persisted full player account."""

    def __init__(self, gd: GameData, account: str, save_dir: Path):
        self.gd = gd
        self.account = account
        self.save_dir = save_dir
        self.save_dir.mkdir(parents=True, exist_ok=True)
        self.save_path = self.save_dir / f"{self._safe_name(account)}.json"
        self.battle_seq = 1000
        self.pending_battle: dict[str, Any] = {}
        self.data: dict[str, Any] = {}

        if self.save_path.exists():
            try:
                self.data = json.loads(self.save_path.read_text(encoding="utf-8"))
                self._ensure_defaults()
            except Exception:
                self.data = self._create_new_account(account)
                self.save()
        else:
            self.data = self._create_new_account(account)
            self.save()

    @staticmethod
    def _safe_name(s: str) -> str:
        clean = "".join(c if c.isalnum() or c in "_-" else "_" for c in (s or "player"))
        return clean[:40] or "player"

    def _create_new_account(self, account: str) -> dict[str, Any]:
        now = int(time.time())
        # Authentic JoJo Stardust Crusaders starter squad:
        # 10033 空条承太郎, 10001 波鲁纳雷夫, 10017 花京院典明, 10044 乔瑟夫·乔斯达, 10011 阿布德尔, 10032 少年乔纳森
        starter_ids = [10033, 10001, 10017, 10044, 10011, 10032]
        generals: dict[str, dict[str, Any]] = {}
        for gid in starter_ids:
            if gid in self.gd.generals:
                generals[str(gid)] = self.make_default_general_state(gid, level=15)

        # Starter resources & generous offline consumables so every system is immediately playable
        goods: dict[str, int] = {
            str(RES_MONEY): 5000000,
            str(RES_TOKEN): 50000,
            str(RES_POWER): 500,
            str(RES_LADDER): 5000,
            str(RES_LEAGUE_SCORE): 5000,
            str(RES_PSYCHIC): 2000,
            str(RES_LEAGUE): 5000,
            str(RES_RELIC): 5000,
            str(RES_PROMISE): 50,
            str(RES_LIEREN): 5000,
            str(RES_LOTTERY_SCORE): 1000,
            str(RES_GOLD_PLATE): 100,
            str(RES_WANTED): 20,
            str(RES_ARREST): 20,
            str(RES_HUNT): 20,
            str(RES_HONOR): 5000,
            str(RES_BEER): 50,
            str(RES_REDWINE): 20,
            str(RES_CHAMPAGNE): 10,
            str(RES_SODA): 50,
            str(RES_DOLL): 20,
            str(RES_DUST): 2000,
            str(RES_CRYSTAL): 500,
            str(RES_STARDUST): 5000,
            str(RES_STARSAND): 5000,
            str(RES_LEAF): 5000,
            str(RES_LAVA): 20,
            # EXP potions, equip stones, skill books, breakthrough materials
            "30001": 200,
            "30002": 200,
            "30003": 100,
            "30004": 50,
            "39001": 200,
            "39002": 100,
            "39003": 50,
        }
        # Give starter partner breakthrough materials (60011..60040)
        for pid in range(60011, 60041):
            if pid in self.gd.item_partner:
                goods[str(pid)] = 30

        # Default formations for all battle types (1..31)
        # Normal stage (type 1): 3 general slots before 1-7 (4th unlocks at 100008), 3 support slots at lv20 (4th at lv30)
        formations: dict[str, dict[str, Any]] = {}
        for ftype in range(1, 32):
            if ftype == 1:
                g_list = [10033, 10001, 10017, 0]
                s_list = [10044, 10011, 10032, 0]
            else:
                g_list = [10033, 10001, 10017, 10044]
                s_list = [10011, 10032, 0, 0]
            formations[str(ftype)] = {
                "formationType": ftype,
                "formationIndex": 1,
                "adviserId": 1,
                "generals": g_list,
                "reserves": [],
                "supports": s_list,
            }

        # Unlock starter adviser & pet
        advisers = {
            "1": {"adviserId": 1, "level": 1, "battleValue": 500, "levelfa_times": 0, "last_addTime": 0, "reward_count": 0},
        }
        pets = {
            "1": {"pet_id": 1, "star": 1, "step": 0, "situtation": 1, "is_hidden": False, "hat_expireTime": 0},
        }

        # Mark all server-tracked tutorial parts completed so fresh accounts have full freedom
        teach_part_set: set[int] = set(range(1001, 1025)) | set(range(2001, 2025)) | set(range(3001, 3050)) | set(range(8001, 8030)) | set(range(9001, 9040))
        for row in self.gd.load("table_teach").values():
            if isinstance(row, dict) and isinstance(row.get("part"), int):
                teach_part_set.add(int(row["part"]))
        teach_items = [{"key": tid, "value": 1} for tid in sorted(teach_part_set)]

        return {
            "role_id": 10001,
            "name": "空条承太郎" if account == "tester" else account,
            "level": 20,
            "cur_exp": 0,
            "vip_level": 5,
            "vip_exp": 5000,
            "licence_level": 2,
            "picId": 140330,          # 空条承太郎头像
            "picFrameId": 150001,     # 普通头像框
            "titleId": 160001,        # 波纹新手
            "haloId": 101,            # 光环 v1
            "fashionId": 180330,      # 空条承太郎形象
            "createTime": now,
            "modify_name": 1,
            "league_id": 0,
            "league_name": "",
            "goods": goods,
            "generals": generals,
            "general_history": list(starter_ids),
            "formations": formations,
            "mobs": {
                "100001": {
                    "dayTime": 0,
                    "star": 0,
                    "allTime": 0,
                    "buyTime": 0,
                    "chestReward": False,
                    "firstReward": False,
                },
            },               # mob_id_str -> {star, dayTime, allTime, buyTime, chestReward, firstReward}
            "normal_rewards": {},     # chapter_str -> [index1, ...]
            "elite_rewards": {},
            "advisers": advisers,
            "pets": pets,
            "potatos": [],            # PotatoInfo list
            "potato_next_index": 1,
            "tower_floor": 1,
            "tower_max_floor": 1,
            "high_tower_floor": 1,
            "wanted_cleared": {},     # wanted_id_str -> star
            "sign_days": [1, 2, 3, 4, 5, 6, 7, 8, 9, 10],
            "sign_today": False,
            "sign_rewards": [3, 7],
            "instance_power": [2],
            "level_rewards": [1, 2, 3],
            "activity_state": {
                "continue_login_days": 4,
                "continue_login_today_reward": False,
                "mission_201_claimed": [1, 2],
                "mission_202_claimed": [42, 43],
            },
            "login_days": 5,
            "login_today_reward": False,
            "lottery_count": 0,
            "lottery_rewards": [],
            "lottery_free_beer_time": 0,
            "lottery_free_wine_time": 0,
            "mission_finished": [],
            "mission_rewarded": [],
            "mission_values": {},
            "mall_items": {},         # mall_type_str -> list of MallItem
            "exchange_malls": {},     # mall_id_str -> bought count
            "teach_items": teach_items,
            "pic_ids": [140330, 140010, 140170, 140440, 140110, 140320],
            "pic_frame_ids": [150001, 150002],
            "title_ids": [160001],
            "halo_ids": [101],
            "fashions": [180330, 180010, 180170, 180440, 180110, 180320],
            "mails": [
                {
                    "mail_id": 1,
                    "type": 1,
                    "title": "欢迎回到星尘斗士离线服",
                    "content": "欢迎！离线服已载入全部87名JOJO角色、完整技能、剧情关卡与抽卡/养成系统。可在聊天框输入 /gm help 查看快捷指令。",
                    "sender_name": "史比特瓦根财团",
                    "createtime": now,
                    "is_read": False,
                    "is_attachment": False,
                    "attachment": [
                        {"goodsId": RES_TOKEN, "count": 10000, "index": 0, "showType": 0, "overdue_time": 0},
                        {"goodsId": RES_CHAMPAGNE, "count": 5, "index": 0, "showType": 0, "overdue_time": 0},
                    ],
                }
            ],
            "league": None,
            "ladder_rank": 100,
            "ladder_max": 100,
            "buy_money_count": 0,
            "buy_power_count": 0,
            "runes": 0,
            "operations": 0,
        }

    def _ensure_defaults(self) -> None:
        fresh = self._create_new_account(self.account)
        for k, v in fresh.items():
            self.data.setdefault(k, v)
        fmts = self.data.setdefault("formations", {})
        for ftype in range(1, 32):
            key = str(ftype)
            if key not in fmts:
                fmts[key] = fresh["formations"][key]
            else:
                f = fmts[key]
                f["generals"] = (list(f.get("generals") or []) + [0, 0, 0, 0])[:4]
                f["supports"] = (list(f.get("supports") or []) + [0, 0, 0, 0])[:4]
        # Normalize AdviserInfo & PetInfo fields to exact protocol schema
        for aid, adv in list((self.data.get("advisers") or {}).items()):
            self.data["advisers"][aid] = {
                "adviserId": int(adv.get("adviserId", int(aid) if str(aid).isdigit() else 1)),
                "level": int(adv.get("level", 1)),
                "battleValue": int(adv.get("battleValue", int(adv.get("level", 1)) * 500)),
                "levelfa_times": int(adv.get("levelfa_times", 0)),
                "last_addTime": int(adv.get("last_addTime", 0)),
                "reward_count": int(adv.get("reward_count", 0)),
            }
        for pid, pet in list((self.data.get("pets") or {}).items()):
            self.data["pets"][pid] = {
                "pet_id": int(pet.get("pet_id", int(pid) if str(pid).isdigit() else 1)),
                "step": int(pet.get("step", 0)),
                "star": int(pet.get("star", 1)),
                "situtation": int(pet.get("situtation", 1)),
                "is_hidden": bool(pet.get("is_hidden", False)),
                "hat_expireTime": int(pet.get("hat_expireTime", 0)),
            }
        # Seed historical sign-in / activity records for legacy saves that had empty lists
        if not self.data.get("sign_days"):
            self.data["sign_days"] = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]
            self.data["sign_today"] = False
            self.data["sign_rewards"] = [3, 7]
        if not isinstance(self.data.get("instance_power"), list):
            self.data["instance_power"] = [2]
        if not isinstance(self.data.get("level_rewards"), list):
            self.data["level_rewards"] = [1, 2, 3]
        if not isinstance(self.data.get("activity_state"), dict):
            self.data["activity_state"] = {
                "continue_login_days": 4,
                "continue_login_today_reward": False,
                "mission_201_claimed": [1, 2],
                "mission_202_claimed": [42, 43],
            }

    def make_default_general_state(self, gid: int, level: int = 1) -> dict[str, Any]:
        cfg = self.gd.generals.get(gid) or self.gd.generals[10001]
        pic_id = int(cfg.get("pic_id") or 140010)
        equips = {}
        for eid in (cfg.get("equip_info") or []):
            if isinstance(eid, int) and eid > 0:
                equips[str(eid)] = {"level": 1, "step": 1}
        return {
            "general_id": gid,
            "level": max(1, level),
            "exp": 0,
            "star": int(cfg.get("init_star") or 3),
            "step": int(cfg.get("init_quality") or 0),
            "picId": pic_id,
            "picIds": [pic_id],
            "partner": [0, 0, 0, 0, 0, 0],
            "skill_levels": {"1": max(1, level), "2": max(1, level)},
            "passive_levels": {"1": max(1, level)},
            "awake_level": 0,
            "equips": equips,
            "lifes": {},
            "psychic": {},
            "break_level": 0,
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

    def save(self) -> None:
        tmp = self.save_path.with_suffix(".tmp")
        tmp.write_text(json.dumps(self.data, ensure_ascii=False, indent=2), encoding="utf-8")
        tmp.replace(self.save_path)

    # ---------------- Inventory & Progression Helpers ----------------

    def get_goods(self, gid: int) -> int:
        return int(self.data["goods"].get(str(gid), 0))

    def add_goods(self, gid: int, delta: int) -> dict[str, Any]:
        """Add or subtract item/resource; handles special virtual goods (role EXP, general grant)."""
        if gid == RES_ROLE_EXP and delta > 0:
            self.add_role_exp(delta)
            return {"goodsId": gid, "count": delta, "index": 0, "showType": 0, "overdue_time": 0}
        if gid == RES_VIP_EXP and delta > 0:
            self.data["vip_exp"] = int(self.data.get("vip_exp", 0)) + delta
            self._recalc_vip()
            return {"goodsId": gid, "count": self.data["vip_exp"], "index": 0, "showType": 0, "overdue_time": 0}
        # If gid is directly a playable general (10001..10099)
        if gid in self.gd.generals and delta > 0:
            if str(gid) not in self.data["generals"]:
                self.unlock_general(gid)
            else:
                # Duplicate hero converts to soul shards!
                soul_id = int(self.gd.generals[gid].get("general_soul") or 0)
                if soul_id > 0:
                    return self.add_goods(soul_id, 30 * delta)
            return {"goodsId": gid, "count": 1, "index": 0, "showType": 0, "overdue_time": 0}

        key = str(gid)
        cur = int(self.data["goods"].get(key, 0))
        nxt = max(0, cur + delta)
        if nxt == 0 and gid >= 30000:
            self.data["goods"].pop(key, None)
        else:
            self.data["goods"][key] = nxt
        return {"goodsId": gid, "count": nxt, "index": 0, "showType": 0, "overdue_time": 0}

    def consume_goods(self, gid: int, amount: int) -> bool:
        if amount <= 0:
            return True
        if self.get_goods(gid) < amount:
            return False
        self.add_goods(gid, -amount)
        return True

    def add_role_exp(self, amount: int) -> None:
        self.data["cur_exp"] = int(self.data.get("cur_exp", 0)) + int(amount)
        while True:
            lv = int(self.data["level"])
            lcfg = self.gd.levels.get(lv)
            if not lcfg:
                break
            need = int(lcfg.get("role_exp") or lcfg.get("exp") or (lv * 200))
            if need <= 0 or lv >= 120:
                break
            if self.data["cur_exp"] >= need:
                self.data["cur_exp"] -= need
                self.data["level"] = lv + 1
                self.add_goods(RES_POWER, 30)
            else:
                break

    def _recalc_vip(self) -> None:
        exp = int(self.data.get("vip_exp", 0))
        best = int(self.data.get("vip_level", 0))
        for k, row in self.gd.vip_weal.items():
            if isinstance(k, int) and isinstance(row, dict):
                s = int(row.get("sum") or 0)
                if exp >= s and k > best:
                    best = k
        self.data["vip_level"] = min(15, best)

    def unlock_general(self, gid: int, level: int = 1) -> dict[str, Any]:
        key = str(gid)
        if key not in self.data["generals"]:
            gs = self.make_default_general_state(gid, level=level)
            self.data["generals"][key] = gs
            if gid not in self.data["general_history"]:
                self.data["general_history"].append(gid)
            pic_id = gs["picId"]
            if pic_id not in self.data["pic_ids"]:
                self.data["pic_ids"].append(pic_id)
            cfg = self.gd.generals.get(gid) or {}
            fid = cfg.get("fashion_id")
            if isinstance(fid, int) and fid > 0 and fid not in self.data["fashions"]:
                self.data["fashions"].append(fid)
        return self.data["generals"][key]

    def unlock_all_generals(self, level: int = 20) -> list[dict[str, Any]]:
        added = []
        for gid in self.gd.playable_jojo_ids:
            gs = self.unlock_general(gid, level=level)
            added.append(build_general_info(self.gd, gs))
        return added

    def calc_total_battle_values(self) -> tuple[int, int, int]:
        built = [build_general_info(self.gd, gs) for gs in self.data["generals"].values()]
        bvs = sorted((g["battleValue"] for g in built), reverse=True)
        bv_all = sum(bvs)
        bv_three = sum(bvs[:3])
        bv_six = sum(bvs[:6])
        return bv_all, bv_three, bv_six

    # ---------------- Full & Delta GameInfo Builders ----------------

    def build_role_base_info(self) -> dict[str, Any]:
        bv_all, bv_three, bv_six = self.calc_total_battle_values()
        return {
            "id": int(self.data["role_id"]),
            "name": str(self.data["name"]),
            "bind_phone": 1,
            "level": int(self.data["level"]),
            "cur_exp": int(self.data["cur_exp"]),
            "picId": int(self.data["picId"]),
            "haloId": int(self.data["haloId"]),
            "picFrameId": int(self.data["picFrameId"]),
            "fashionId": int(self.data["fashionId"]),
            "titleId": int(self.data["titleId"]),
            "ladderRank": int(self.data.get("ladder_rank", 100)),
            "ladderMax": int(self.data.get("ladder_max", 100)),
            "leagueId": int(self.data.get("league_id", 0)),
            "leagueName": str(self.data.get("league_name", "")),
            "matchScore": 1000,
            "operations": int(self.data.get("operations", 0)),
            "is_online": True,
            "logoutTime": 0,
            "battleValue": bv_all,
            "bvThree": bv_three,
            "bvSix": bv_six,
            "createTime": int(self.data.get("createTime", int(time.time()))),
            "group_id": 1,
            "modify_name": int(self.data.get("modify_name", 1)),
            "agree_detail": True,
            "potato_buy_count": 0,
            "contend_battle_time": 0,
        }

    def build_role_brief_info(self) -> dict[str, Any]:
        bv_all, _, _ = self.calc_total_battle_values()
        max_mob = max((int(k) for k in self.data.get("mobs", {}) if k.isdigit()), default=100001)
        return {
            "id": int(self.data["role_id"]),
            "name_type": 0,
            "name": str(self.data["name"]),
            "level": int(self.data["level"]),
            "picId": int(self.data["picId"]),
            "haloId": int(self.data["haloId"]),
            "picFrameId": int(self.data["picFrameId"]),
            "fashionId": int(self.data["fashionId"]),
            "titleId": int(self.data["titleId"]),
            "ladderRank": int(self.data.get("ladder_rank", 100)),
            "ladderMax": int(self.data.get("ladder_max", 100)),
            "leagueId": int(self.data.get("league_id", 0)),
            "leagueName": str(self.data.get("league_name", "")),
            "matchScore": 1000,
            "is_online": True,
            "logoutTime": 0,
            "battleValue": bv_all,
            "licenceLevel": int(self.data.get("licence_level", 2)),
            "vipLevel": int(self.data.get("vip_level", 5)),
            "maxInstance": max_mob,
            "petInfo": list(self.data.get("pets", {}).values()),
            "agree_detail": True,
            "group_id": 1,
            "server_id": 1,
            "group_name": "离线私服1区",
        }

    def build_progresses(self) -> list[dict[str, Any]]:
        # PROCESS_TYPE_RECIEVE_POWER = 1062: info=4 matches afternoon slot (16:00-20:00),
        # so slot 2 (12:00) is historical/claimed, slot 4 (+100) is claimable now, slot 6 (20:00) upcoming.
        return [
            {"type": 1062, "info": 4, "leftTime": 7200},
        ]

    def build_activities(self) -> list[dict[str, Any]]:
        """Build 4 authentic JOJO activities with historical participation records and live claim state."""
        now = int(time.time())
        open_t = now - 86400 * 4
        close_t = now + 86400 * 30
        stop_t = now + 86400 * 35
        act_st = self.data.setdefault("activity_state", {
            "continue_login_days": 4,
            "continue_login_today_reward": False,
            "mission_201_claimed": [1, 2],
            "mission_202_claimed": [42, 43],
        })

        def g(gid: int, cnt: int) -> dict[str, Any]:
            return {"goodsId": gid, "count": cnt, "index": 0, "showType": 0, "overdue_time": 0}

        # 1) 七天连续登录 (ACT_TYPE_CONTINUELOGIN = 1)
        seven_days = [
            [g(RES_TOKEN, 300), g(RES_MONEY, 100000), g(30506, 5)],
            [g(RES_TOKEN, 500), g(RES_CHAMPAGNE, 2), g(30811, 15)],
            [g(40035, 20), g(RES_TOKEN, 600), g(30507, 5)],
            [g(40018, 25), g(RES_MONEY, 200000), g(30812, 15)],
            [g(40033, 30), g(RES_TOKEN, 888), g(33060, 10)],
            [g(40068, 30), g(RES_CHAMPAGNE, 5), g(30813, 10)],
            [g(40069, 40), g(RES_TOKEN, 1888), g(35001, 20)],
        ]
        act_login = {
            "type": 1,
            "index": 101,
            "noticeType": 2,
            "picId": 1,
            "name": "七日登录豪礼",
            "des": "连续登录领取星尘远征军专属豪礼！前4日已累计签到领奖，今日可领承太郎碎片×30！",
            "openTime": open_t,
            "closeTime": close_t,
            "stopTime": stop_t,
            "topTime": now + 100,
            "rewardZone": [1, 2, 3, 4, 5, 6, 7],
            "rewards": [{"goodsInfo": day_goods} for day_goods in seven_days],
            "todayReward": bool(act_st.get("continue_login_today_reward", False)),
            "daysIndex": int(act_st.get("continue_login_days", 4)),
        }

        # 2) 专题献礼·星尘征途 (ACT_TYPE_MISSION = 15 -> NodeActivity5)
        gens = self.data.get("generals") or {}
        max_step = max((int(x.get("step", 0)) for x in gens.values()), default=0)
        awake_sum = sum(1 for x in gens.values() if int(x.get("awake_level", 0)) >= 1)
        m201_items = [
            {"mission_type": 1, "mission_condition": 1, "mission_value": 1, "value": 1, "rewards": [g(RES_TOKEN, 200), g(RES_MONEY, 80000)]},
            {"mission_type": 2, "mission_condition": 5, "mission_value": 5, "value": 5, "rewards": [g(RES_TOKEN, 300), g(30003, 10), g(30506, 5)]},
            {"mission_type": 4, "mission_condition": 3, "mission_value": 3, "value": 3, "rewards": [g(20004, 1500), g(RES_TOKEN, 400), g(30507, 5)]},
            {"mission_type": 8, "mission_condition": 5, "mission_value": 5, "value": 5, "rewards": [g(RES_CHAMPAGNE, 3), g(40033, 15), g(RES_TOKEN, 500)]},
            {"mission_type": 29, "mission_condition": 5, "mission_value": 5, "value": 5, "rewards": [g(31301, 10), g(35001, 10), g(RES_MONEY, 200000)]},
            {"mission_type": 5, "mission_condition": 5, "mission_value": 5, "value": 5, "rewards": [g(20013, 15), g(RES_TOKEN, 300)]},
            {"mission_type": 44, "mission_condition": 10, "mission_value": 10, "value": 10, "rewards": [g(30813, 15), g(40068, 20), g(RES_TOKEN, 666)]},
        ]
        m201_kv = [
            {"key": 1, "value": 1},
            {"key": 2, "value": 8},
            {"key": 4, "value": 5},
            {"key": 8, "value": max(10, int(self.data.get("lottery_count", 0)))},
            {"key": 29, "value": max(5, max_step)},
            {"key": 5, "value": 2},
            {"key": 44, "value": max(6, awake_sum)},
        ]
        act_mission_main = {
            "type": 15,
            "index": 201,
            "noticeType": 2,
            "picId": 2,
            "name": "星尘远征专题",
            "des": "参与日常副本、格斗场与招募挑战，领取海量钻石、香槟与SS碎片（含历史参与记录）。",
            "openTime": open_t,
            "closeTime": close_t,
            "stopTime": stop_t,
            "topTime": now + 80,
            "missions": m201_items,
            "kvInfos": m201_kv,
            "rewardIndex": [int(x) for x in (act_st.get("mission_201_claimed") or [])],
        }

        # 3) 升星挑战·替身觉醒 (ACT_TYPE_MISSION = 15 with mission_type in {37,38,42,43} -> NodeActivity3)
        star4_cnt = sum(1 for x in gens.values() if int(x.get("star", 0)) >= 4)
        star5_cnt = sum(1 for x in gens.values() if int(x.get("star", 0)) >= 5)
        max_star = max((int(x.get("star", 0)) for x in gens.values()), default=3)
        m202_items = [
            {"mission_type": 42, "mission_condition": 3, "mission_value": 3, "value": 3, "rewards": [g(RES_TOKEN, 300), g(30811, 15), g(RES_MONEY, 100000)]},
            {"mission_type": 43, "mission_condition": 10, "mission_value": 10, "value": 10, "rewards": [g(RES_TOKEN, 500), g(30812, 15), g(33059, 10)]},
            {"mission_type": 37, "mission_condition": 6, "mission_value": 6, "value": 6, "rewards": [g(40033, 25), g(30813, 10), g(RES_TOKEN, 800)]},
            {"mission_type": 38, "mission_condition": 5, "mission_value": 5, "value": 5, "rewards": [g(40068, 25), g(33060, 15), g(RES_TOKEN, 1000)]},
        ]
        m202_kv = [
            {"key": 42, "value": max(3, star4_cnt)},
            {"key": 43, "value": max(12, star5_cnt + star4_cnt)},
            {"key": 37, "value": max_star},
            {"key": 38, "value": star5_cnt},
        ]
        act_mission_star = {
            "type": 15,
            "index": 202,
            "noticeType": 3,
            "picId": 3,
            "name": "替身升星挑战",
            "des": "培养替身使者星级赢取SS魂石与高阶觉醒石！已同步读取历史星级达成记录。",
            "openTime": open_t,
            "closeTime": close_t,
            "stopTime": stop_t,
            "topTime": now + 60,
            "missions": m202_items,
            "kvInfos": m202_kv,
            "rewardIndex": [int(x) for x in (act_st.get("mission_202_claimed") or [])],
        }

        # 4) 冲级达人榜 (ACT_TYPE_UPLEVEL = 8 -> NodeActivity2 + UpLevelRankReqBody)
        act_uplevel = {
            "type": 8,
            "index": 301,
            "noticeType": 2,
            "picId": 4,
            "name": "开服冲级达人",
            "des": "率先达到20级的冒险者可登上星尘冲级荣誉榜，领取顶级SS角色碎片与海量钻石！",
            "openTime": open_t,
            "closeTime": close_t,
            "stopTime": stop_t,
            "topTime": now + 40,
            "uplevel": 20,
            "is_uplevel": int(self.data.get("level", 1)) >= 20,
            "uplevelReward": 18,
            "uplevelItems": [
                {"index": 1, "picId": 1, "rewardCount": 10, "goodsInfo": [g(40033, 50), g(RES_TOKEN, 2000), g(33060, 20)]},
                {"index": 2, "picId": 2, "rewardCount": 30, "goodsInfo": [g(40068, 30), g(RES_TOKEN, 1200), g(30813, 15)]},
                {"index": 3, "picId": 3, "rewardCount": 60, "goodsInfo": [g(40004, 20), g(RES_TOKEN, 600), g(RES_MONEY, 300000)]},
            ],
        }

        return [act_login, act_mission_main, act_mission_star, act_uplevel]

    def build_mix_unit_info(self) -> dict[str, Any]:
        return {
            "isBindReward": True,
            "spgeneralReward": [],
            "isMissionnewReward": False,
            "buy_money_list": [],
            "buy_fund": False,
            "fund_reward": [],
            "loginTodayReward": bool(self.data.get("login_today_reward", False)),
            "loginDaysIndex": int(self.data.get("login_days", 1)),
            "runes": int(self.data.get("runes", 0)),
            "exchangeMalls": [
                {"key": int(k), "value": int(v)}
                for k, v in (self.data.get("exchange_malls") or {}).items()
            ],
            "collectionFruit": [],
            "fishing_refresh": 0,
            "already_fish": [],
            "process": {},
            "goodses": [],
            "refresh_purple_time": 0,
            "refresh_double_time": 0,
            "last_publish_post_time": [],
            "auctionlock": [],
            "redFruit": 0,
            "blueFruit": [],
            "lotteryRewards": list(self.data.get("lottery_rewards") or []),
            "levelReward": [int(x) for x in (self.data.get("level_rewards") or [])],
            "monthReward": [],
            "starReward": [],
            "last_publish_comment_time": [],
            "newGiftSeven": [],
            "sevenLoginReward": [],
            "collect_goods": [],
            "wonderlandRebirthTime": 0,
            "first_beer": True,
            "instancePower": [int(x) for x in (self.data.get("instance_power") or [])],
            "bossBattleTime": [],
            "bossCommonInspire": [],
            "bossSeniorInspire": [],
            "title_check": [],
            "activityGrab": [],
            "activityGrabDes": [],
        }

    def build_goods_list(self, ids: list[int] | None = None) -> list[dict[str, Any]]:
        items = []
        if ids is None:
            for k, v in sorted(self.data["goods"].items(), key=lambda kv: int(kv[0])):
                items.append({
                    "goodsId": int(k),
                    "count": int(v),
                    "index": 0,
                    "showType": 0,
                    "overdue_time": 0,
                })
        else:
            for gid in ids:
                items.append({
                    "goodsId": int(gid),
                    "count": self.get_goods(gid),
                    "index": 0,
                    "showType": 0,
                    "overdue_time": 0,
                })
        return items

    def build_instance_info(self) -> dict[str, Any]:
        normal_rw = [
            {"instanceId": int(ch), "indexs": list(idxs)}
            for ch, idxs in (self.data.get("normal_rewards") or {}).items()
        ]
        elite_rw = [
            {"instanceId": int(ch), "indexs": list(idxs)}
            for ch, idxs in (self.data.get("elite_rewards") or {}).items()
        ]
        return {
            "instance_money": 0,
            "instance_money_time": 0,
            "instance_exp": 0,
            "instance_exp_time": 0,
            "instance_money_max": 0,
            "instance_exp_max": 0,
            "instance_money_last": 0,
            "instance_exp_last": 0,
            "normalReward": normal_rw,
            "eliteReward": elite_rw,
            "searchInfo": [],
            "lastTowerRefreshTime": 0,
            "monsterTowerIndex": int(self.data.get("tower_floor", 1)),
            "is_jumpTower": False,
            "searchTimes": 0,
            "high_lastTowerRefreshTime": 0,
            "high_monsterTowerIndex": int(self.data.get("high_tower_floor", 1)),
            "high_is_jumpTower": False,
            "relicInfo": [],
            "relicChest": [],
            "relicBattleTimes": [],
            "activityRandMobs": [],
            "activityBattleCount": 0,
            "instanceSoul_rand": [],
            "instanceSoul_count": [],
            "instanceSoul_step": [],
            "instanceSoul_buytime": 0,
        }

    def build_mob_list(self) -> list[dict[str, Any]]:
        out = []
        for mid_str, m in sorted(self.data["mobs"].items(), key=lambda kv: int(kv[0])):
            out.append({
                "mobId": int(mid_str),
                "dayTime": int(m.get("dayTime", 0)),
                "star": int(m.get("star", 0)),
                "allTime": int(m.get("allTime", 1)),
                "buyTime": int(m.get("buyTime", 0)),
                "chestReward": bool(m.get("chestReward", False)),
                "firstReward": bool(m.get("firstReward", False)),
            })
        return out

    def build_full_game_info(self) -> dict[str, Any]:
        """Build complete initial GameInfo for LoginByNameRespBody / LoginGameserverRespBody."""
        generals = [
            build_general_info(self.gd, gs)
            for gs in sorted(self.data["generals"].values(), key=lambda x: int(x["general_id"]))
        ]
        formations = list(self.data["formations"].values())
        advisers = list(self.data["advisers"].values())
        pets = list(self.data["pets"].values())
        licence = {
            "licenceLevel": int(self.data.get("licence_level", 2)),
            "pvpPower": int(self.data.get("pvp_used_today", 0)),
            "buyPvpPower": 0,
            "buyPower": int(self.data.get("buy_power_count", 0)),
            "buyPlate": 0,
            "tower_time": 0,
            "mall_ordinary_time": 0,
            "rewardPower": 0,
            "buy_money": int(self.data.get("buy_money_count", 0)),
            "buy_money_exp": 0,
            "league_fishing": 0,
            "wish_tree_time": 0,
            "gain_runes_time": 0,
            "change_runes_time": 0,
            "craft_time": 0,
            "craft_buy": 0,
            "buy_wantedtime": 0,
            "buy_arresttime": 0,
            "buy_hunttime": 0,
            "assist_time": 0,
            "xuyuan_free": 1,
            "mall_relic_time": 0,
            "buy_coin_free_time": 0,
            "activity_time": 0,
            "buy_activity_time": 0,
        }
        pay_info = {
            "chargeToken": int(self.data.get("vip_exp", 5000)),
            "chargeCount": 1,
            "vipLevel": int(self.data.get("vip_level", 5)),
            "vipExp": int(self.data.get("vip_exp", 5000)),
            "payIndexs": [],
            "giftInfos": [],
            "monthGift": [],
            "isTodayReward": False,
            "lowVipWeal": [],
            "firstChargeReward": [],
            "vipReward": [],
            "newFirstChargeReward": [],
        }
        tower_info = {
            "towerCur": int(self.data.get("tower_floor", 1)),
            "towerMax": int(self.data.get("tower_max_floor", 1)),
            "sweep_time": 0,
            "sweep_reward": False,
            "towerRewardId": [],
            "mallItems": [],
            "towerFirstReward": [],
            "high_tower_cur": int(self.data.get("high_tower_floor", 1)),
            "high_tower_max": int(self.data.get("high_tower_floor", 1)),
        }
        signed_days = sorted(int(d) for d in (self.data.get("sign_days") or []))
        sign_info = {
            "sign_index": max(1, len(signed_days) + (0 if self.data.get("sign_today") else 1)),
            "already_sign_index": len(signed_days),
            "already_sign_today": bool(self.data.get("sign_today", False)),
            "already_sign_reward": [int(x) for x in (self.data.get("sign_rewards") or [])],
            "sign_repair_count": 0,
        }
        lcnt = int(self.data.get("lottery_count", 0))
        lottery_info = {
            "lotteryInfo": [
                {"id": 1, "lottery_count": lcnt, "is_discount": False, "is_first": lcnt > 0},
                {"id": 2, "lottery_count": 0, "is_discount": False, "is_first": False},
                {"id": 3, "lottery_count": 0, "is_discount": False, "is_first": False},
            ],
            "integralInfo": {
                "integral_allScore": int(self.get_goods(RES_LOTTERY_SCORE)),
                "integral_currentScore": int(self.get_goods(RES_LOTTERY_SCORE)),
                "integral_time": 0,
                "integral_freeZone": [],
                "integral_exchangeZone": [],
            },
            "xuyuanInfo": {
                "xuyuan_allScore": 0,
                "xuyuan_currentScore": 0,
                "xuyuan_time": 0,
                "xuyuan_freeZone": [],
                "xuyuan_exchangeZone": [],
            },
        }
        wanted_info = {
            "refreshTime": int(time.time()),
            "typeLevel": [{"key": i, "value": i * 10000 + 1} for i in range(1, 9)],
            "itemIds": [],
            "maxBattleStar": [0] * 8,
            "battleStar": [],
            "leftTime": 0,
            "wantedFirstReward": [],
            "groupBattleUsed": [],
            "groupBattleTime": [],
            "groupBattleFirst": [],
            "groupBattleStar": [],
            "wantedTicketTime": [],
            "wantedEightNum": 0,
            "wantedEightBuytime": 0,
            "wantedTenNum": 0,
            "wantedTenBuytime": 0,
        }
        mission_info = {
            "finishIds": list(self.data.get("mission_finished") or []),
            "activateGatherIds": [],
            "activeScore": 0,
            "activeIndex": [],
            "weekScore": 0,
            "weekActiveIndex": [],
            "carnivalFinish": [],
            "carnivalReward": [],
            "weekIndex": 1,
            "weekStart": int(time.time()),
            "weekReward": [],
        }
        permit_info = {
            "permitLevel": 1,
            "permitExp": 0,
            "permitPay": 0,
            "permit_index": 1,
            "permit_season_index": 1,
            "left_time": 86400 * 30,
            "permit_free_reward": [],
            "permit_pay_reward": [],
            "permitMissionReward": [],
        }
        return {
            "baseInfo": [self.build_role_base_info()],
            "mixUnitInfo": [self.build_mix_unit_info()],
            "potatos": list(self.data.get("potatos") or []),
            "signInfo": [sign_info],
            "goodsInfo": self.build_goods_list(),
            "delGoods": [],
            "licenceInfo": [licence],
            "missionGather": [],
            "missionInfo": [mission_info],
            "generals": generals,
            "mobInfos": self.build_mob_list(),
            "instanceInfo": [self.build_instance_info()],
            "towerInfo": [tower_info],
            "advisers": advisers,
            "formations": formations,
            "progresses": self.build_progresses(),
            "sprintInfo": [{
                "cdGenerals": [],
                "statGenerals": [],
                "reviveGenerals": [],
            }],
            "memberInfo": [],
            "wantedInfo": [wanted_info],
            "activities": self.build_activities(),
            "payInfo": [pay_info],
            "contendInfo": [],
            "picIds": [{"key": int(x), "value": 0} for x in self.data.get("pic_ids", [140330])],
            "picFrameIds": [{"key": int(x), "value": 0} for x in self.data.get("pic_frame_ids", [150001])],
            "titleIds": [{"key": int(x), "value": 0} for x in self.data.get("title_ids", [160001])],
            "haloIds": [{"key": int(x), "value": 0} for x in self.data.get("halo_ids", [101])],
            "singlecraft": [],
            "generalHistoryIds": list(self.data.get("general_history") or []),
            "potatoHistoryIds": [],
            "lotteryInfo": [lottery_info],
            "sharedInfo": [{}],
            "teachInfo": [{"teachItems": list(self.data.get("teach_items") or [])}],
            "generalFashion": [{"fashions": list(self.data.get("fashions") or [])}],
            "permitInfo": [permit_info],
            "petInfo": pets,
            "getGoods": [],
            "missionItems": [],
        }

    def build_delta_game_info(
        self,
        *,
        base: bool = False,
        mix: bool = False,
        goods_ids: list[int] | None = None,
        get_goods: list[dict[str, Any]] | None = None,
        general_ids: list[int] | None = None,
        mob_ids: list[int] | None = None,
        instance: bool = False,
        tower: bool = False,
        licence: bool = False,
        lottery: bool = False,
        sign: bool = False,
        adviser_ids: list[int] | None = None,
        pet_ids: list[int] | None = None,
        fashions: bool = False,
        pics: bool = False,
        history: bool = False,
        activities: bool = False,
    ) -> dict[str, Any]:
        """Build a compact incremental GameInfo update returned by gameplay actions."""
        gi: dict[str, Any] = {}
        if base:
            gi["baseInfo"] = [self.build_role_base_info()]
        if mix:
            gi["mixUnitInfo"] = [self.build_mix_unit_info()]
        if goods_ids:
            gi["goodsInfo"] = self.build_goods_list(list(dict.fromkeys(goods_ids)))
        if get_goods:
            gi["getGoods"] = get_goods
        if general_ids:
            gi["generals"] = [
                build_general_info(self.gd, self.data["generals"][str(gid)])
                for gid in dict.fromkeys(general_ids)
                if str(gid) in self.data["generals"]
            ]
        if mob_ids:
            gi["mobInfos"] = [
                {
                    "mobId": int(mid),
                    "dayTime": int(self.data["mobs"][str(mid)].get("dayTime", 0)),
                    "star": int(self.data["mobs"][str(mid)].get("star", 0)),
                    "allTime": int(self.data["mobs"][str(mid)].get("allTime", 1)),
                    "buyTime": int(self.data["mobs"][str(mid)].get("buyTime", 0)),
                    "chestReward": bool(self.data["mobs"][str(mid)].get("chestReward", False)),
                    "firstReward": bool(self.data["mobs"][str(mid)].get("firstReward", False)),
                }
                for mid in dict.fromkeys(mob_ids)
                if str(mid) in self.data["mobs"]
            ]
        if instance:
            gi["instanceInfo"] = [self.build_instance_info()]
        if tower:
            gi["towerInfo"] = self.build_full_game_info()["towerInfo"]
        if licence:
            gi["licenceInfo"] = self.build_full_game_info()["licenceInfo"]
        if lottery:
            gi["lotteryInfo"] = self.build_full_game_info()["lotteryInfo"]
        if sign:
            gi["signInfo"] = self.build_full_game_info()["signInfo"]
        if adviser_ids:
            gi["advisers"] = [
                self.data["advisers"][str(aid)]
                for aid in adviser_ids
                if str(aid) in self.data["advisers"]
            ]
        if pet_ids:
            gi["petInfo"] = [
                self.data["pets"][str(pid)]
                for pid in pet_ids
                if str(pid) in self.data["pets"]
            ]
        if fashions:
            gi["generalFashion"] = [{"fashions": list(self.data.get("fashions") or [])}]
        if pics:
            gi["picIds"] = [{"key": int(x), "value": 0} for x in self.data.get("pic_ids", [])]
            gi["picFrameIds"] = [{"key": int(x), "value": 0} for x in self.data.get("pic_frame_ids", [])]
            gi["titleIds"] = [{"key": int(x), "value": 0} for x in self.data.get("title_ids", [])]
            gi["haloIds"] = [{"key": int(x), "value": 0} for x in self.data.get("halo_ids", [])]
        if history:
            gi["generalHistoryIds"] = list(self.data.get("general_history") or [])
        if activities:
            gi["activities"] = self.build_activities()
        return gi
