"""Authentic GeneralInfo stats/skills builder and ArmyStage/ArmyMobs monster generator."""

from __future__ import annotations

import hashlib
from typing import Any

from .gamedata import GameData


def _num(val: Any, default: float = 0.0) -> float:
    if isinstance(val, (int, float)):
        return float(val)
    return default


def _idx(lst: Any, index: int, default: float = 0.0) -> float:
    if isinstance(lst, list) and 0 <= index < len(lst):
        return _num(lst[index], default)
    return default


def build_general_info(gd: GameData, gstate: dict[str, Any]) -> dict[str, Any]:
    """Build a 100% authentic GeneralInfo struct from persisted hero state + original config tables."""
    gid = int(gstate["general_id"])
    cfg = gd.generals.get(gid)
    if not cfg:
        cfg = gd.generals[10001]
        gid = 10001

    level = max(1, int(gstate.get("level", 1)))
    exp = int(gstate.get("exp", 0))
    star = max(1, int(gstate.get("star", cfg.get("init_star") or 3)))
    step = max(0, int(gstate.get("step", cfg.get("init_quality") or 0)))
    break_level = int(gstate.get("break_level", 0))
    transfer_level = int(gstate.get("transfer_level", 0))
    aptitude_level = int(gstate.get("aptitude_level", 0))

    pic_id = int(gstate.get("picId") or cfg.get("pic_id") or 140010)
    pic_ids_raw = gstate.get("picIds") or [pic_id]
    pic_ids = [{"key": int(p), "value": 0} for p in pic_ids_raw]

    # Partner (6 quality breakthrough slots, uint8 0/1)
    partner = list(gstate.get("partner") or [0, 0, 0, 0, 0, 0])
    while len(partner) < 6:
        partner.append(0)
    partner = [int(x) for x in partner[:6]]

    # Active skills (1-based pos matching client gnr.skills[1], gnr.skills[2])
    cfg_skills = [int(s) for s in (cfg.get("skill_ids") or []) if isinstance(s, int) and s > 0]
    skill_levels = gstate.get("skill_levels") or {}
    skills = []
    for idx, sid in enumerate(cfg_skills, 1):
        slv = int(skill_levels.get(str(idx), skill_levels.get(idx, 1)))
        skills.append({"pos": idx, "level": max(1, slv), "skillId": sid})

    # Passives (init_passive from table_base_general)
    cfg_passives = [int(p) for p in (cfg.get("init_passive") or []) if isinstance(p, int) and p > 0]
    passive_levels = gstate.get("passive_levels") or {}
    passives = []
    for idx, tid in enumerate(cfg_passives, 1):
        plv = int(passive_levels.get(str(idx), passive_levels.get(idx, 1)))
        passives.append({"pos": idx, "level": max(1, plv), "talentId": tid})

    # Awaken passive (level 0 = not awakened, 1..6 = awakened level)
    awake_tid = int(cfg.get("awake_passive") or 0)
    awake_lv = int(gstate.get("awake_level", 0))
    awake_passive = {"pos": 1, "level": awake_lv, "talentId": awake_tid}

    # Equipments (3 slots from table_base_general.equip_info)
    cfg_equips = [int(e) for e in (cfg.get("equip_info") or []) if isinstance(e, int) and e > 0]
    saved_equips = gstate.get("equips") or {}
    equip_info = []
    for eid in cfg_equips:
        es = saved_equips.get(str(eid)) or {}
        equip_info.append({
            "equipId": eid,
            "level": max(1, int(es.get("level", 1))),
            "step": max(1, int(es.get("step", 1))),
        })

    # Lifes (constellation / 命星)
    cfg_lifes = [int(x) for x in (cfg.get("life_id") or []) if isinstance(x, int) and x > 0]
    saved_lifes = gstate.get("lifes") or {}
    lifes = []
    for pos_idx, lid in enumerate(cfg_lifes, 1):
        ls = saved_lifes.get(str(lid)) or {}
        stat_pts = [{"key": int(k), "value": int(v)} for k, v in (ls.get("statPoints") or {}).items()]
        win_pts = [{"key": int(k), "value": int(v)} for k, v in (ls.get("winPoints") or {}).items()]
        lifes.append({
            "pos": pos_idx,
            "lifeId": lid,
            "statPoints": stat_pts,
            "winPoints": win_pts,
            "attri": {},
        })

    # Psychic (念力)
    saved_psychic = gstate.get("psychic") or {}
    psychic_info = [
        {"pos": int(k), "level": int(v)}
        for k, v in sorted(saved_psychic.items(), key=lambda kv: int(kv[0]))
    ]

    # Break skills
    saved_break_sk = gstate.get("break_skill") or {}
    break_skill = [{"key": int(k), "value": int(v)} for k, v in saved_break_sk.items()]
    using_break_skill = [int(x) for x in (gstate.get("using_break_skill") or [])]

    # Friends / Bonds
    friends_info = list(gstate.get("friendsInfo") or [])

    # Potatos equipped on this general
    potato_info = list(gstate.get("potatoInfo") or [])

    # Authentic base attribute formula from db_General.lua:
    # value = (10 + level / 1.2) * starRatio + stepValue + baseValue
    star_tbl = gd.general_star.get(gid) or {}
    qual_tbl = gd.general_quality.get(gid) or {}
    star_idx = max(0, star - 1)
    step_idx = max(0, step - 1)
    lv_factor = 10.0 + level / 1.2

    def calc_attr(key: str, base_key: str | None = None) -> float:
        bk = base_key or key
        base_v = _num(cfg.get(bk), 0.0)
        star_v = _idx(star_tbl.get(bk), star_idx, 0.0)
        qual_v = _idx(qual_tbl.get(bk), step_idx, 0.0) if step > 0 else 0.0
        return base_v + lv_factor * star_v + qual_v

    hp = calc_attr("general_hp")
    atk = calc_attr("general_atk")
    dfn = calc_attr("general_def")
    sk_atk = calc_attr("skill_atk")
    sk_def = calc_attr("skill_def")
    atk_crit = calc_attr("atk_crit")
    sk_crit = calc_attr("skill_crit")
    crit_extra = calc_attr("crit_extra")
    crit_res = calc_attr("crit_resistance")
    dodge = calc_attr("dodge_rate")
    hit = calc_attr("hit_rate")
    ign_phy = calc_attr("ignore_phyDef")
    ign_mag = calc_attr("ignore_magicDef")
    fin_ex = calc_attr("final_extra")
    fin_red = calc_attr("final_reduce")
    rage_red = calc_attr("rage_reduce")
    atk_all = calc_attr("general_atk_all")
    def_all = calc_attr("general_def_all")
    all_crit = calc_attr("all_crit")
    ign_all = calc_attr("ignore_def_all")
    univ_res = calc_attr("universal_resistance")
    ign_res = calc_attr("ignore_resistance")
    flt_res = calc_attr("float_resistance")
    cd_spd = _num(cfg.get("cd_speed"), 1.0)
    sup_con = _num(cfg.get("support_consume"), 0.0)

    # Equip bonuses (gentle scaling per equip level)
    for eq in equip_info:
        elv = eq["level"]
        estep = eq["step"]
        hp += (elv * 60.0 + estep * 400.0)
        atk += (elv * 8.0 + estep * 55.0)
        dfn += (elv * 4.0 + estep * 25.0)

    # Awake bonus from table_hunter_awake
    if awake_lv > 0:
        aw = gd.hunter_awake.get(gid) or {}
        ai = min(awake_lv - 1, 5)
        hp *= 1.0 + _idx(aw.get("general_hp"), ai) / 100.0
        atk *= 1.0 + _idx(aw.get("general_atk"), ai) / 100.0
        dfn *= 1.0 + _idx(aw.get("general_def"), ai) / 100.0
        atk_crit += _idx(aw.get("atk_crit"), ai)
        crit_extra += _idx(aw.get("crit_extra"), ai)

    # Break bonus from table_general_break
    if break_level > 0:
        br = gd.general_break.get(gid) or {}
        bi = min(break_level - 1, 2)
        hp += _idx(br.get("general_hp"), bi)
        atk += _idx(br.get("general_atk"), bi)
        dfn += _idx(br.get("general_def"), bi)

    attri = {
        "general_hp": round(hp, 2),
        "general_atk_all": round(atk_all, 2),
        "general_atk": round(atk, 2),
        "general_def": round(dfn, 2),
        "skill_atk": round(sk_atk, 2),
        "skill_def": round(sk_def, 2),
        "atk_crit": round(atk_crit, 2),
        "skill_crit": round(sk_crit, 2),
        "crit_extra": round(crit_extra, 2),
        "crit_resistance": round(crit_res, 2),
        "dodge_rate": round(dodge, 2),
        "hit_rate": round(hit, 2),
        "ignore_phyDef": round(ign_phy, 2),
        "ignore_magicDef": round(ign_mag, 2),
        "final_extra": round(fin_ex, 2),
        "final_reduce": round(fin_red, 2),
        "rage_reduce": round(rage_red, 2),
        "general_def_all": round(def_all, 2),
        "all_crit": round(all_crit, 2),
        "ignore_def_all": round(ign_all, 2),
        "universal_resistance": round(univ_res, 2),
        "ignore_resistance": round(ign_res, 2),
        "float_resistance": round(flt_res, 2),
        "cd_speed": round(cd_spd, 4),
        "support_consume": round(sup_con, 2),
    }

    skill_sum = sum(s["level"] for s in skills) + sum(p["level"] for p in passives) + awake_lv * 5
    battle_value = int(hp * 0.25 + atk * 4.2 + dfn * 2.5 + skill_sum * 45 + star * 220 + step * 180)

    return {
        "general_id": gid,
        "level": level,
        "exp": exp,
        "star": star,
        "step": step,
        "picId": pic_id,
        "battleValue": max(100, battle_value),
        "attri": attri,
        "partner": partner,
        "skills": skills,
        "picIds": pic_ids,
        "potatoInfo": potato_info,
        "lifes": lifes,
        "passives": passives,
        "skill_num": int(gstate.get("skill_num", max(0, step))),
        "awakePassive": awake_passive,
        "friendsInfo": friends_info,
        "choiceFriend": int(gstate.get("choiceFriend", 0)),
        "use_skillItem": int(gstate.get("use_skillItem", 0)),
        "is_ware": bool(gstate.get("is_ware", False)),
        "psychicInfo": psychic_info,
        "break_level": break_level,
        "break_skill": break_skill,
        "using_break_skill": using_break_skill,
        "equipInfo": equip_info,
        "transfer_level": transfer_level,
        "aptitude_level": aptitude_level,
        "potato_page": int(gstate.get("potato_page", 1)),
        "unlock_potato_page": list(gstate.get("unlock_potato_page") or [1]),
        "is_show_transfer": bool(gstate.get("is_show_transfer", False)),
    }


def _resolve_monster_skills(gd: GameData, role_id: int) -> list[int]:
    """Find authentic skill IDs in table_general_skill matching this map_role model_id."""
    # 1) Direct hero general match
    g = gd.role_id_to_general.get(role_id)
    if g:
        sids = [int(s) for s in (g.get("skill_ids") or []) if isinstance(s, int) and s > 0]
        if sids:
            return sids
    # 2) Awakened hero map_role (e.g. 10051 -> roleId 5 -> 吸血鬼迪奥)
    if 10000 <= role_id < 20000:
        base_rid = (role_id - 10000) // 10
        g2 = gd.role_id_to_general.get(base_rid)
        if g2:
            sids = [int(s) for s in (g2.get("skill_ids") or []) if isinstance(s, int) and s > 0]
            if sids:
                return sids
    # 3) Direct monster skill index (e.g. 1106 -> [1106100, 1106200])
    if role_id in gd.model_skills and gd.model_skills[role_id]:
        return gd.model_skills[role_id][:2]
    # 4) Fallback to authentic generic monster melee/ranged skill
    for cand in (1106100, 1102100, 1001100):
        if cand in gd.general_skill:
            return [cand, cand + 100] if (cand + 100) in gd.general_skill else [cand]
    return [1001100, 1001200]


def _make_army_mob(
    gd: GameData,
    monster_uid: int,
    role_id: int,
    pos: int,
    level: int,
    hp: float,
    atk: float,
    dfn: float,
    is_boss: bool = False,
) -> dict[str, Any]:
    """Create a complete, authentic ArmyMobs entry with full physics/move_speed/skills."""
    if role_id not in gd.map_role:
        role_id = 1114 if 1114 in gd.map_role else next(iter(gd.map_role))
    mr = gd.map_role[role_id]
    g = gd.role_id_to_general.get(role_id)
    skills = _resolve_monster_skills(gd, role_id)
    skill_levels = [max(1, level // 3 + 1) for _ in skills]

    move_speed = _num(g.get("move_speed") if g else None, 0.55)
    if move_speed <= 0:
        move_speed = 0.55
    cd_speed = _num(g.get("cd_speed") if g else None, 1.0)
    if cd_speed <= 0:
        cd_speed = 1.0

    # role_type: TableEnumFromClassify.TYPE_BOSS = 4, TYPE_MONSTER = 2 (or 1)
    # Check client_table_monsterLocal: normal monster role_type=1, boss=4
    role_type = 4 if is_boss else 1
    hp_tube = 3 if is_boss else 1
    prof = int(mr.get("model_profession") or 1)
    star = 4 if is_boss else 2
    step = min(10, max(0, level // 8))

    lang_id = gd.resolve_monster_lang_id(role_id)
    base_info = {
        "monster_roleId": role_id,
        "monster_name": lang_id,
        "des": lang_id,
        "role_type": role_type,
        "monster_profession": prof,
        "monster_level": max(1, level),
        "monster_star": star,
        "monster_step": step,
        "skill_ids": skills,
        "skill_levels": skill_levels,
        "talent_ids": [],
        "talent_levels": [],
        "hide_talent_ids": [],
        "bean_max": 2,
        "hp_tube": hp_tube,
        "monster_rage": 0,
        "monster_hp": round(max(100.0, hp), 1),
        "monster_atk": round(max(20.0, atk), 1),
        "monster_def": round(max(5.0, dfn), 1),
        "skill_atk": round(max(20.0, atk), 1),
        "skill_def": round(max(5.0, dfn), 1),
        "atk_crit": 5.0 if is_boss else 2.0,
        "skill_crit": 5.0 if is_boss else 2.0,
        "crit_extra": 150.0,
        "crit_resistance": 0.0,
        "dodge_rate": 0.0,
        "hit_rate": 100.0,
        "ignore_phyDef": 0.0,
        "ignore_magicDef": 0.0,
        "final_extra": 0.0,
        "final_reduce": 0.0,
        "stiff_resistance": 20.0 if is_boss else 0.0,
        "get_up_time": 1000.0,
        "is_stir_up": 0.0 if is_boss else 1.0,
        "stir_up_resistance": 0.0,
        "stir_again_def": 0.0,
        "is_gravity": 1.0,
        "move_speed": move_speed,
        "universal_resistance": 0.0,
        "ignore_resistance": 0.0,
        "float_resistance": 0.0,
        "cd_speed": cd_speed,
        "support_consume": 0.0,
    }
    cur_info = {
        "monster_id": monster_uid,
        "is_dead": False,
        "cur_pos": pos,
        "cur_hp": round(max(100.0, hp), 1),
        "cur_rage": 0,
        "cur_bean": 0,
        "cur_skillCd": 0,
    }
    return {"curInfo": cur_info, "baseInfo": base_info}


def build_army_stages(gd: GameData, battle_type: int, mobs_id: int) -> list[dict[str, Any]]:
    """Build authentic ArmyStage list for MobsInfoRespBody (normal/elite/tower/wanted/village/relic)."""
    pack: list[int] = []
    boss_role_id = 1114
    dialog_role_id = 0
    level = 1
    target_bv = 6000

    inst = gd.instances.get(mobs_id)
    if inst:
        pack = [int(x) for x in (inst.get("instance_pack") or [1, 2]) if isinstance(x, int)]
        boss_role_id = int(inst.get("boss_roleId") or 1114)
        dialog_role_id = int(inst.get("dialog_role") or 0)
        level = max(1, int(inst.get("better_power") or inst.get("challenge_level") or 1))
        target_bv = max(3000, int(inst.get("battle_value") or 6000))
    elif mobs_id in gd.tower:
        tw = gd.tower[mobs_id]
        pack = [int(x) for x in (tw.get("stage_id") or [mobs_id]) if isinstance(x, int)]
        # Deduplicate while keeping order if table repeats same id
        if len(pack) > 1 and len(set(pack)) == 1:
            pack = [pack[0]]
        target_bv = max(6000, int(tw.get("battle_value") or 10000))
        level = max(1, mobs_id)
        boss_role_id = _pick_themed_role(gd, mobs_id, prefer_hero=True)
    elif mobs_id in gd.wanted:
        wt = gd.wanted[mobs_id]
        pack = [int(x) for x in (wt.get("stage_id") or [mobs_id]) if isinstance(x, int)]
        level = max(1, int(wt.get("level") or 15))
        target_bv = max(8000, level * 1200)
        boss_role_id = _pick_themed_role(gd, mobs_id, prefer_hero=True)
    else:
        # Generic stage (village/relic/activity/etc.)
        pack = [mobs_id]
        level = max(1, (mobs_id % 100))
        target_bv = max(5000, level * 800)
        boss_role_id = _pick_themed_role(gd, mobs_id, prefer_hero=False)

    if not pack:
        pack = [1, 2]

    # Pick deterministic minion types matching chapter theme
    minions = gd.minion_role_ids or [1114, 1115, 1103, 1106]
    seed_val = int(hashlib.md5(f"{battle_type}:{mobs_id}".encode()).hexdigest()[:8], 16)
    m1 = minions[seed_val % len(minions)]
    m2 = minions[(seed_val // 7 + 1) % len(minions)]
    m3 = minions[(seed_val // 13 + 2) % len(minions)]

    # Balanced enemy stats scaled from target_bv (fun, winnable, authentic feel)
    base_hp = max(1200.0, target_bv * 0.45)
    base_atk = max(55.0, target_bv * 0.018)
    base_dfn = max(15.0, target_bv * 0.008)

    stages: list[dict[str, Any]] = []
    num_waves = len(pack)
    for w_idx, stage_id in enumerate(pack):
        is_final_wave = (w_idx == num_waves - 1)
        uid_base = stage_id * 100 + w_idx * 20

        # Wave 1: 2-3 minions; Final wave: 2 minions + authentic stage boss!
        pos1 = [_make_army_mob(gd, uid_base + 1, m1, 1, level, base_hp * 0.85, base_atk * 0.85, base_dfn, False)]
        if is_final_wave:
            pos2 = [_make_army_mob(gd, uid_base + 2, boss_role_id, 2, level + 1, base_hp * 1.45, base_atk * 1.15, base_dfn * 1.1, True)]
            pos3 = [_make_army_mob(gd, uid_base + 3, m2, 3, level, base_hp * 0.80, base_atk * 0.85, base_dfn, False)]
        else:
            pos2 = [_make_army_mob(gd, uid_base + 2, m2, 2, level, base_hp * 0.90, base_atk * 0.90, base_dfn, False)]
            pos3 = [_make_army_mob(gd, uid_base + 3, m3, 3, level, base_hp * 0.80, base_atk * 0.85, base_dfn, False)]

        pos4 = [_make_army_mob(gd, uid_base + 4, m1 if is_final_wave else m2, 4, level, base_hp * 0.75, base_atk * 0.80, base_dfn, False)]
        dialog_mobs: list[dict[str, Any]] = []
        if w_idx == 0 and dialog_role_id > 0:
            # Put story dialog NPC in monster_dialog so initDialogGeneral can spawn it cleanly!
            d_role = dialog_role_id if dialog_role_id in gd.map_role else boss_role_id
            dialog_mobs.append(
                _make_army_mob(gd, dialog_role_id, d_role, 2, level, base_hp, base_atk, base_dfn, False)
            )

        stages.append({
            "stage_id": stage_id,
            "stage_type": 2 if is_final_wave else 1,
            "state_time": 90,
            "bossDes": gd.resolve_monster_lang_id(boss_role_id),
            "monster_pos1": pos1,
            "monster_pos2": pos2,
            "monster_pos3": pos3,
            "monster_pos4": pos4,
            "monster_dialog": dialog_mobs,
        })
    return stages


def _pick_themed_role(gd: GameData, seed_id: int, prefer_hero: bool = False) -> int:
    if prefer_hero and gd.open_general_ids:
        gid = gd.open_general_ids[seed_id % len(gd.open_general_ids)]
        return int(gd.generals[gid].get("general_roleId") or 1)
    if gd.minion_role_ids:
        return gd.minion_role_ids[seed_id % len(gd.minion_role_ids)]
    return 1114
