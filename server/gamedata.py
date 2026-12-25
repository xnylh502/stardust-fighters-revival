"""Authentic game configuration tables loaded from extracted/res_ch/table/."""

from __future__ import annotations

from pathlib import Path
from typing import Any

from .lua_parser import load_csv_lua_table


class GameData:
    """Central read-only repository of original JoJo (星尘斗士) config tables."""

    def __init__(self, extracted_root: str | Path):
        self.table_dir = Path(extracted_root) / "res_ch" / "table"
        self._cache: dict[str, dict[Any, Any]] = {}

        # Preload hot tables needed immediately on startup & battle
        self.generals = self.load("table_base_general")
        self.general_star = self.load("table_general_star")
        self.general_quality = self.load("table_general_quality")
        self.general_step = self.load("table_general_step")
        self.general_skill = self.load("table_general_skill")
        self.general_equip = self.load("table_general_equip")
        self.general_equip_attri = self.load("table_general_equip_attri")
        self.general_talent = self.load("table_general_talent")
        self.general_life = self.load("table_general_life")
        self.general_life_statpoints = self.load("table_general_life_statpoints")
        self.general_psychic = self.load("table_general_psychic")
        self.general_break = self.load("table_general_break")
        self.general_break_skill = self.load("table_general_break_skill")
        self.general_transfer = self.load("table_general_transfer")
        self.general_aptitude = self.load("table_general_aptitude")
        self.hunter_awake = self.load("table_hunter_awake")
        self.map_role = self.load("table_map_role")
        self.monster_local = self.load("client_table_monsterLocal")
        self.language = self.load("table_language")

        self.instances = self.load("table_instance")
        self.chapters_normal = self.load("table_chapter_normal")
        self.chapters_elite = self.load("table_chapter_elite")
        self.instance_area = self.load("table_instance_area")
        self.instance_chest = self.load("table_instance_chest")
        self.instance_search = self.load("table_instance_search")
        self.instance_village = self.load("table_instance_village")
        self.instance_relic = self.load("table_instance_relic")
        self.instance_soul = self.load("table_instance_soul")
        self.tower = self.load("table_tower")
        self.wanted = self.load("table_wanted")

        self.levels = self.load("table_level")
        self.licence = self.load("table_licence")
        self.vip_info = self.load("table_vipinfo")
        self.vip_weal = self.load("table_vip_weal")

        self.item_resource = self.load("table_item_resource")
        self.item_prop = self.load("table_item_prop")
        self.item_general = self.load("table_item_general")
        self.item_general_soul = self.load("table_item_general_soul")
        self.item_partner = self.load("table_item_partner")
        self.item_potato = self.load("table_item_potato")
        self.item_cimelia = self.load("table_item_cimelia")
        self.item_pic = self.load("table_item_pic")
        self.item_pic_frame = self.load("table_item_pic_frame")
        self.item_title = self.load("table_item_title")
        self.item_fashion = self.load("table_item_fashion")
        self.item_transfer = self.load("table_item_transfer")
        self.halo = self.load("table_halo")
        self.fashion = self.load("table_fashion")
        self.chest = self.load("table_chest")
        self.rand_item = self.load("table_rand_item")

        self.lottery_draw = self.load("table_lottery_draw")
        self.lottery_item = self.load("table_lottery_item")
        self.lottery_normal_reward = self.load("table_lottery_normal_reward")
        self.quick_mall = self.load("table_quick_mall")
        self.exchange_mall = self.load("table_exchange_mall")
        self.buy_money = self.load("table_buy_money")

        self.advisers = self.load("table_base_adviser")
        self.adviser_level = self.load("table_adviser_level")
        self.pets = self.load("table_base_pet")
        self.sign_reward = self.load("table_sign_reward")
        self.continue_login = self.load("table_continue_login")
        self.uplevel_reward = self.load("table_uplevel_reward")
        self.mission_main = self.load("table_mission_main")
        self.mission_item = self.load("table_mission_item")
        self.mission_active = self.load("table_mission_active")
        self.mission_licence = self.load("table_mission_licence")
        self.mission_week = self.load("table_mission_week")
        self.potato_attri = self.load("table_potato_attri")
        self.potato_break = self.load("table_potato_break")
        self.formations = self.load("table_formations")

        # Build fast lookup indices
        self.role_id_to_general: dict[int, dict[str, Any]] = {}
        self.soul_to_general: dict[int, int] = {}
        for gid, g in self.generals.items():
            rid = g.get("general_roleId")
            if isinstance(rid, int):
                self.role_id_to_general[rid] = g
            sid = g.get("general_soul")
            if isinstance(sid, int) and sid > 0:
                self.soul_to_general[sid] = gid

        # Index monster skills by map_role model_id
        self.model_skills: dict[int, list[int]] = {}
        for sk_id, sk in self.general_skill.items():
            if not isinstance(sk_id, int):
                continue
            # Player skills: 1001100 -> roleId 1, monster skills: 1106100 -> model_id 1106
            # Also awakened/alt skills: 1005100 -> roleId 5
            if 1000000 <= sk_id < 2000000:
                rem = sk_id % 1000
                if rem in (100, 200):
                    prefix = sk_id // 1000
                    # Check if prefix is a direct map_role id (1100..1999) or 1000+roleId
                    if prefix in self.map_role:
                        self.model_skills.setdefault(prefix, []).append(sk_id)
                    elif (prefix - 1000) in self.map_role:
                        self.model_skills.setdefault(prefix - 1000, []).append(sk_id)
        for mid in self.model_skills:
            self.model_skills[mid].sort()

        # Index stage_id (pack entry) -> instance row
        self.pack_to_instance: dict[int, dict[str, Any]] = {}
        for iid, inst in self.instances.items():
            pack = inst.get("instance_pack") or []
            if isinstance(pack, list):
                for sid in pack:
                    if isinstance(sid, int):
                        self.pack_to_instance[sid] = inst

        # Authentic JoJo mob map_role IDs (zombies, zombie knights, thugs — all with full portraits & Spines)
        self.minion_role_ids: list[int] = sorted(
            mid for mid, mr in self.map_role.items()
            if isinstance(mid, int) and 1103 <= mid <= 1126
            and str(mr.get("table_map_role", "")).startswith("怪物-")
        )

        # All open playable heroes sorted by aptitude/id
        self.open_general_ids: list[int] = sorted(
            gid for gid, g in self.generals.items()
            if isinstance(gid, int) and g.get("is_open") == 1
        )
        # Pure 43 authentic JOJO heroes (excluding 3 star-fodder units 大笨蛋)
        self.playable_jojo_ids: list[int] = [
            gid for gid in self.open_general_ids
            if "大笨蛋" not in str(self.generals[gid].get("general_name", ""))
        ]
        self.all_general_ids: list[int] = sorted(
            gid for gid in self.generals.keys() if isinstance(gid, int)
        )

        # Build authentic map_role -> table_language ID index (prevents langdb.Des(0) crash)
        self.lang_name_to_id: dict[str, int] = {}
        # Prefer authentic JoJo monster/hero entries in 100001..100250, then 1..100, then rest
        for lid in sorted(k for k in self.language if isinstance(k, int)):
            ch = str(self.language[lid].get("ch") or "").strip()
            if not ch:
                continue
            if 100001 <= lid <= 100250:
                self.lang_name_to_id.setdefault(ch, lid)
        for lid in sorted(k for k in self.language if isinstance(k, int)):
            ch = str(self.language[lid].get("ch") or "").strip()
            if ch:
                self.lang_name_to_id.setdefault(ch, lid)

        # Build item goodsId -> table_language ID index (prevents MallAll_MainItem langdb.Des(0) crash)
        self.item_lang_map: dict[int, int] = {}
        self.mall_curated_goods: list[int] = []
        for tbl in (self.item_resource, self.item_prop, self.item_general_soul, self.item_partner, self.item_potato):
            for iid, row in tbl.items():
                if not isinstance(iid, int) or not isinstance(row, dict):
                    continue
                nm = str(row.get("name") or "").strip()
                if nm and nm in self.lang_name_to_id:
                    self.item_lang_map[iid] = self.lang_name_to_id[nm]
                    if iid in (
                        20006, 20020, 20021, 20022, 20023,
                        30002, 30003, 30004, 30012, 30013, 30014,
                        30506, 30507, 31101, 31102, 31301, 31401,
                        33050, 33058, 33059, 33060, 35001,
                    ) or (40000 <= iid < 50000) or (60011 <= iid <= 60040):
                        self.mall_curated_goods.append(iid)

    def resolve_item_lang_id(self, goods_id: int) -> int:
        """Map any goodsId to a valid table_language ID."""
        if goods_id in self.item_lang_map:
            return self.item_lang_map[goods_id]
        # Try matching hero name if it's a hero soul shard
        gid = self.soul_to_general.get(goods_id)
        if gid and gid in self.generals:
            gname = str(self.generals[gid].get("general_name") or "").strip()
            for cand in (f"{gname}碎片", f"{gname}-碎片", gname):
                if cand in self.lang_name_to_id:
                    return self.lang_name_to_id[cand]
        return 103 if 103 in self.language else next(iter(self.language))

    def resolve_monster_lang_id(self, role_id: int) -> int:
        """Map any map_role ID (hero, awakened hero, or JoJo minion) to a valid table_language ID."""
        # 1) Direct hero general match
        g = self.role_id_to_general.get(role_id)
        if g:
            name = str(g.get("general_name") or "").strip()
            if name in self.lang_name_to_id:
                return self.lang_name_to_id[name]
        # 2) Awakened hero map_role (e.g. 10051 -> roleId 5)
        if 10000 <= role_id < 20000:
            base_rid = (role_id - 10000) // 10
            g2 = self.role_id_to_general.get(base_rid)
            if g2:
                name = str(g2.get("general_name") or "").strip()
                if f"{name}-觉醒" in self.lang_name_to_id:
                    return self.lang_name_to_id[f"{name}-觉醒"]
                if name in self.lang_name_to_id:
                    return self.lang_name_to_id[name]
        # 3) Minion map_role label match (e.g. "怪物-尸生人骑士红" -> "尸生人骑士")
        mr = self.map_role.get(role_id)
        if mr:
            raw = str(mr.get("table_map_role") or "").strip()
            cleaned = raw.removeprefix("怪物-")
            for key_name in (
                "尸生人骑士", "尸生人", "贫民窟混混", "不良混混", "印度僵尸",
                "遥控鼠王", "遥控老鼠", "秘宝猛兽",
                "五星大笨蛋", "四星大笨蛋", "三星大笨蛋", "二星大笨蛋",
            ):
                if key_name in cleaned and key_name in self.lang_name_to_id:
                    return self.lang_name_to_id[key_name]
            if cleaned in self.lang_name_to_id:
                return self.lang_name_to_id[cleaned]
            # Try stripping parenthetical / trailing color words
            for tok in self.lang_name_to_id:
                if len(tok) >= 2 and tok in cleaned:
                    return self.lang_name_to_id[tok]
        # Safe authentic fallback ('不良混混' = 100038)
        return 100038 if 100038 in self.language else next(iter(self.language))

    def load(self, name: str) -> dict[Any, Any]:
        if name not in self._cache:
            path = self.table_dir / f"{name}.lua"
            self._cache[name] = load_csv_lua_table(path) if path.exists() else {}
        return self._cache[name]

    def get_general_hole(self, hole_id: int) -> dict[str, Any] | None:
        holes = self.load("table_general_hole")
        return holes.get(hole_id)
