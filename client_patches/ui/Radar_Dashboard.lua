-- 星辰斗士 (XCDS) - 极简流体玻璃 Rating 3.0 数据雷达图 + 原生 Spine/Live2D 活体骨骼舞台
-- 严格遵循克制、通透、高精第12期美学：
--   1. 背景与全部按钮/卡片/徽章 100% 使用 Nano Banana 3 生图模型定制透明玻璃贴图资产（零代码画按钮框）
--   2. 左卡：6维多层羽化霓虹雷达图 + 第3圈红色基准环 + 底部独立 Round Swing 双向条状图
--   3. 右舞台：无框极光流体空间 + 游戏原生 Spine 骨骼动态英雄 (resdb.HunterSpineX) + 生图玻璃队员切换卡
--   4. 换队伍：双阶段坍缩-弹簧绽放动效 (easeRadarSpring s=1.15)；换选手：Q弹流变过渡

local Radar_Dashboard = {}
_G.Radar_Dashboard = Radar_Dashboard

local DESIGN_W = 1334
local DESIGN_H = 750
local FONT_NAME = (StringConfig_Common and StringConfig_Common.defaultFontName) or "ssof.ttf"

local UI_TEX = {
    bg         = "ccbResources/custom_radar/radar_bg.png",
    tabIdle    = "ccbResources/custom_radar/btn_tab_idle.png",
    tabActive  = "ccbResources/custom_radar/btn_tab_active.png",
    btnSim     = "ccbResources/custom_radar/btn_sim.png",
    btnReset   = "ccbResources/custom_radar/btn_reset.png",
    btnClose   = "ccbResources/custom_radar/btn_close.png",
    cardIdle   = "ccbResources/custom_radar/card_idle.png",
    cardActive = "ccbResources/custom_radar/card_active.png",
}

local TEAM_THEMES = {
    { rgb = { 76, 194, 255 }, short = "白金", tag = "PLATINUM" },
    { rgb = { 248, 206, 82 }, short = "黄金", tag = "GOLD WIND" },
    { rgb = { 184, 118, 255 }, short = "不灭", tag = "DIAMOND" },
    { rgb = { 255, 148, 72 }, short = "波纹", tag = "HAMON" },
    { rgb = { 66, 224, 168 }, short = "柱男", tag = "PILLAR" },
    { rgb = { 250, 92, 128 }, short = "皇帝", tag = "EMPEROR" },
    { rgb = { 64, 220, 212 }, short = "九荣", tag = "GLORY 9" },
    { rgb = { 126, 148, 255 }, short = "杜王", tag = "MORIOH" },
    { rgb = { 208, 152, 255 }, short = "替补3", tag = "RESERVE" },
}

-- 6 axes clockwise from Top (90 deg)
local AXES = {
    { key = "kpr",    en = "KPR",        cn = "回合击杀", maxVal = 1.60,  decimals = 2, suffix = "",  bestKey = "kpr" },
    { key = "surv",   en = "Surviving",  cn = "存活率",   maxVal = 100.0, decimals = 1, suffix = "%", bestKey = "surviving" },
    { key = "adr",    en = "ADR",        cn = "回合伤害", maxVal = 140.0, decimals = 1, suffix = "",  bestKey = "adr" },
    { key = "kast",   en = "KAST",       cn = "不白给率", maxVal = 100.0, decimals = 1, suffix = "%", bestKey = "kast" },
    { key = "mk",     en = "Multi-kill", cn = "多杀回合", maxVal = 60.0,  decimals = 1, suffix = "%", bestKey = "multi_kill" },
    { key = "rating", en = "Rating",     cn = "综合评分", maxVal = 1.65,  decimals = 2, suffix = "",  bestKey = "rating" },
}

-- Exact sub-pixel alignment inside AI-generated left glass card [x:82..645, y_cc:70..608]
-- Magnified hexagon radar (diameter 308px) matching the prominent scale of reference screenshot!
local RADAR_CX = 363
local RADAR_CY = 384
local RADAR_MAX_R = 154
local STAGE_CX = 992

local function clamp(v, lo, hi)
    if v < lo then return lo end
    if v > hi then return hi end
    return v
end

local function easeInOutCubic(t)
    if t <= 0 then return 0 end
    if t >= 1 then return 1 end
    if t < 0.5 then
        return 4 * t * t * t
    else
        return 1 - math.pow(-2 * t + 2, 3) / 2
    end
end

local function easeRadarSpring(t)
    if t <= 0 then return 0 end
    if t >= 1 then return 1 end
    local s = 1.15
    local u = t - 1
    return 1 + (s + 1) * (u * u * u) + s * (u * u)
end

local function makeLabel(text, size, color, anchor, outlineW)
    local lbl = cc.Label:createWithTTF(tostring(text or ""), FONT_NAME, size or 20)
    lbl:setColor(color or cc.c3b(255, 255, 255))
    if anchor then
        lbl:setAnchorPoint(anchor)
    end
    lbl:enableOutline(cc.c4b(6, 10, 22, 210), outlineW or 2)
    return lbl
end

-- Create crisp scaled sprite directly from AI-generated transparent glass PNG asset
local function makeAssetSprite(texPath, targetW, targetH)
    local sp = cc.Sprite:create(texPath)
    if not sp then return nil end
    local sz = sp:getContentSize()
    if sz.width > 1 and sz.height > 1 then
        sp:setScaleX(targetW / sz.width)
        sp:setScaleY(targetH / sz.height)
    end
    return sp
end

local function getHeroMeta(gid)
    local halfPath = "ccbResources/hero_half/half_wj_1.png"
    local headPath = "ccbResources/hero_icon/Head_wj_1.png"
    local bodySpxId = -1
    local spineScale = 0.65
    pcall(function()
        local gcfg = gnrdb.Table(gid)
        if gcfg and gcfg.general_roleId then
            local mpr = mprdb.Instance(gcfg.general_roleId)
            if mpr then
                if mpr.half_path and mpr.half_path ~= "" then halfPath = mpr.half_path end
                if mpr.head_path and mpr.head_path ~= "" then headPath = mpr.head_path end
                if mpr.body_spx_id and mpr.body_spx_id > 0 then bodySpxId = mpr.body_spx_id end
                if mpr.spine_scale and mpr.spine_scale > 0 then spineScale = mpr.spine_scale end
            end
        end
    end)
    return halfPath, headPath, bodySpxId, spineScale
end

local state = {
    layer = nil,
    stageNode = nil,
    payload = nil,
    heroMap = {},
    teamIdx = 1,
    slotIdx = 1,
    viewMode = "radar",
    buttons = {},
    pressedBtn = nil,

    -- Animation state
    animActive = false,
    expandFromClose = false,
    animElapsed = 0,
    animDuration = 0.70,
    gridScale = 1.0,
    gridAlpha = 1.0,
    labelAlpha = 1.0,
    bestBounce = 1.0,
    startRadii = { 0, 0, 0, 0, 0, 0 },
    curRadii   = { 0, 0, 0, 0, 0, 0 },
    tgtRadii   = { 0, 0, 0, 0, 0, 0 },
    startVals  = { 0, 0, 0, 0, 0, 0 },
    curVals    = { 0, 0, 0, 0, 0, 0 },
    tgtVals    = { 0, 0, 0, 0, 0, 0 },
    startSwing = 0,
    curSwing   = 0,
    tgtSwing   = 0,
    startRgb   = { 76, 194, 255 },
    curRgb     = { 76, 194, 255 },
    tgtRgb     = { 76, 194, 255 },
    pulsePhase = 0,

    -- Cached UI nodes
    radarDraw = nil,
    barDraw = nil,
    axisNodes = {},
    swingValLbl = nil,
    swingHintLbl = nil,
    emptyBanner = nil,
    statusLbl = nil,
    rightHolder = nil,
    topBarHolder = nil,
}

function Radar_Dashboard.SendRpc(action)
    pcall(function()
        local req = ExecutePro:CreateMessage(SendChatReqBody)
        req.type = 1
        req.receiverId = 0
        req.content = "__RADAR_CMD__:" .. tostring(action)
        req.show_type = 0
        req.show_id = 0
        req.receiver_groupId = 0
        req.receiver_name = ""
        ExecutePro:ExecuteReq(req, SendChatReqBody)
    end)
end

local function buildHeroLookup(payload)
    local map = {}
    if payload and payload.heroes then
        for _, h in ipairs(payload.heroes) do
            map[tonumber(h.gid)] = h
        end
    end
    state.heroMap = map
end

local function getTeamRoster(tIdx)
    local pl = state.payload
    if not pl then return {} end
    if tIdx >= 1 and tIdx <= 8 and pl.teams and pl.teams[tIdx] then
        local out = {}
        for _, gid in ipairs(pl.teams[tIdx].starters or {}) do
            local h = state.heroMap[tonumber(gid)]
            if h then table.insert(out, h) end
        end
        return out
    elseif tIdx == 9 and pl.heroes then
        local benchNames = {}
        for _, nm in ipairs(pl.bench_3 or {}) do benchNames[nm] = true end
        local out = {}
        for _, h in ipairs(pl.heroes) do
            if benchNames[h.name] then table.insert(out, h) end
        end
        if #out == 0 and pl.heroes then
            for i = #pl.heroes - 2, #pl.heroes do
                if pl.heroes[i] then table.insert(out, pl.heroes[i]) end
            end
        end
        return out
    end
    return {}
end

local function getCurrentHero()
    local roster = getTeamRoster(state.teamIdx)
    if #roster == 0 then
        if state.payload and state.payload.heroes and #state.payload.heroes > 0 then
            return state.payload.heroes[1], {}
        end
        return nil, {}
    end
    local idx = clamp(state.slotIdx, 1, #roster)
    state.slotIdx = idx
    return roster[idx], roster
end

local function computeGlobalRank(gid)
    local pl = state.payload
    if not pl or not pl.heroes then return 1 end
    for i, h in ipairs(pl.heroes) do
        if tonumber(h.gid) == tonumber(gid) then return i end
    end
    return 1
end

local function rankOrdinalLabel(rank)
    if rank == 1 then return "1ST CHAMPIONS" end
    if rank == 2 then return "2ND PODIUM" end
    if rank == 3 then return "3RD PLACE" end
    return string.format("#%d RANKED", rank)
end

local function setupTargets(hero, fromCollapse)
    local theme = TEAM_THEMES[state.teamIdx] or TEAM_THEMES[1]
    state.tgtRgb = { theme.rgb[1], theme.rgb[2], theme.rgb[3] }
    state.startRgb = { state.curRgb[1], state.curRgb[2], state.curRgb[3] }

    local hasData = hero and hero.has_data == true
    for i = 1, 6 do
        state.startRadii[i] = state.curRadii[i] or 0
        state.startVals[i] = state.curVals[i] or 0
        if hasData then
            local val = tonumber(hero[AXES[i].key]) or 0
            local norm = clamp(val / AXES[i].maxVal, 0.08, 1.0)
            state.tgtVals[i] = val
            state.tgtRadii[i] = RADAR_MAX_R * norm
        else
            state.tgtVals[i] = 0
            state.tgtRadii[i] = 0
        end
    end
    state.startSwing = state.curSwing or 0
    state.tgtSwing = hasData and (tonumber(hero.swing) or 0) or 0

    state.expandFromClose = (fromCollapse == true)
    state.animDuration = state.expandFromClose and 0.68 or 0.56
    state.animElapsed = 0
    state.animActive = true
end

local function formatMetric(axis, val, hasData)
    if not hasData then return "--" end
    local fmt = "%." .. tostring(axis.decimals) .. "f"
    return string.format(fmt, val) .. axis.suffix
end

local function redrawRadar()
    local dn = state.radarDraw
    if not dn then return end
    dn:clear()

    local hero = getCurrentHero()
    local hasData = hero and hero.has_data == true
    local gs = state.gridScale
    local ga = state.gridAlpha
    local rC = state.curRgb[1] / 255.0
    local gC = state.curRgb[2] / 255.0
    local bC = state.curRgb[3] / 255.0

    local center = cc.p(RADAR_CX, RADAR_CY)
    local angles = {}
    for i = 1, 6 do
        angles[i] = math.rad(90 - (i - 1) * 60)
    end

    -- 1. Prominent crisp 5-ring hexagon grid (magnified outer border + red benchmark ring #3)
    local levels = { 0.20, 0.40, 0.60, 0.80, 1.00 }
    for li, lv in ipairs(levels) do
        local rad = RADAR_MAX_R * lv * gs
        local ringPts = {}
        for i = 1, 6 do
            ringPts[i] = cc.p(RADAR_CX + rad * math.cos(angles[i]), RADAR_CY + rad * math.sin(angles[i]))
        end
        local isRefRing = (li == 3)
        local isOuter = (li == 5)
        local lineCol = isRefRing
            and cc.c4f(0.98, 0.36, 0.45, 0.62 * ga)
            or cc.c4f(0.82, 0.90, 1.0, (isOuter and 0.48 or 0.18) * ga)
        local lineW = isOuter and 1.85 or (isRefRing and 1.30 or 0.95)
        for i = 1, 6 do
            local j = (i % 6) + 1
            dn:drawSegment(ringPts[i], ringPts[j], lineW, lineCol)
        end
    end

    -- 2. Crisp axis spokes
    for i = 1, 6 do
        local rad = RADAR_MAX_R * gs
        local pEnd = cc.p(RADAR_CX + rad * math.cos(angles[i]), RADAR_CY + rad * math.sin(angles[i]))
        dn:drawSegment(center, pEnd, 0.90, cc.c4f(0.82, 0.90, 1.0, 0.22 * ga))
    end

    -- 3. Round-12 Grade Multi-Pass Luminous Glass Radar Polygon (larger glow & vertices)
    local pts = {}
    local maxR = 0
    for i = 1, 6 do
        local r = math.max(0, state.curRadii[i] or 0)
        if r > maxR then maxR = r end
        pts[i] = cc.p(RADAR_CX + r * math.cos(angles[i]), RADAR_CY + r * math.sin(angles[i]))
    end

    if maxR > 2.5 then
        local outerFill = cc.c4f(rC, gC, bC, 0.28)
        local innerFill = cc.c4f(0.5 + 0.5 * rC, 0.5 + 0.5 * gC, 0.5 + 0.5 * bC, 0.18)
        local transCol = cc.c4f(rC, gC, bC, 0.0)
        for i = 1, 6 do
            local j = (i % 6) + 1
            dn:drawPolygon({ center, pts[i], pts[j] }, 3, outerFill, 0, transCol)
            local pIn1 = cc.p(RADAR_CX + (pts[i].x - RADAR_CX) * 0.56, RADAR_CY + (pts[i].y - RADAR_CY) * 0.56)
            local pIn2 = cc.p(RADAR_CX + (pts[j].x - RADAR_CX) * 0.56, RADAR_CY + (pts[j].y - RADAR_CY) * 0.56)
            dn:drawPolygon({ center, pIn1, pIn2 }, 3, innerFill, 0, transCol)
        end
        local glow1 = cc.c4f(rC, gC, bC, 0.15)
        local glow2 = cc.c4f(rC, gC, bC, 0.38)
        local core  = cc.c4f(0.75 + 0.25 * rC, 0.75 + 0.25 * gC, 0.75 + 0.25 * bC, 0.98)
        for i = 1, 6 do
            local j = (i % 6) + 1
            dn:drawSegment(pts[i], pts[j], 7.8, glow1)
            dn:drawSegment(pts[i], pts[j], 3.8, glow2)
            dn:drawSegment(pts[i], pts[j], 1.65, core)
        end
        for i = 1, 6 do
            dn:drawDot(pts[i], 8.0, cc.c4f(rC, gC, bC, 0.28))
            dn:drawDot(pts[i], 4.6, cc.c4f(rC, gC, bC, 0.75))
            dn:drawDot(pts[i], 2.8, cc.c4f(1, 1, 1, 1.0))
        end
    else
        local pulse = 4.0 + 1.8 * math.sin(state.pulsePhase * 3.2)
        dn:drawDot(center, pulse + 4, cc.c4f(rC, gC, bC, 0.20))
        dn:drawDot(center, pulse, cc.c4f(0.88, 0.94, 1.0, 0.80))
    end

    -- 4. Update 6 Axis Values & BEST Badges
    local bestLookup = {}
    if hasData and hero.best then
        for _, bk in ipairs(hero.best) do bestLookup[bk] = true end
    end

    local alpha255 = math.floor(clamp(state.labelAlpha, 0, 1) * 255)
    for i = 1, 6 do
        local an = state.axisNodes[i]
        if an then
            local ax = AXES[i]
            an.valLbl:setString(formatMetric(ax, state.curVals[i] or 0, hasData))
            an.valLbl:setOpacity(alpha255)
            an.titleLbl:setOpacity(alpha255)
            an.cnLbl:setOpacity(alpha255)
            if bestLookup[ax.bestKey] then
                an.bestPill:setVisible(true)
                an.bestPill:setScale(state.bestBounce)
                an.bestPill:setOpacity(alpha255)
                an.valLbl:setColor(cc.c3b(255, 232, 130))
            else
                an.bestPill:setVisible(false)
                an.valLbl:setColor(hasData and cc.c3b(255, 255, 255) or cc.c3b(148, 163, 184))
            end
        end
    end

    -- 5. Horizontal Diverging Bar (NOT on radar!): Round Swing (回合影响)
    local bdn = state.barDraw
    if bdn then
        bdn:clear()
        local barY = 122
        local zeroX = RADAR_CX
        local halfW = 204
        local barH = 16
        -- Sleek recessed glass track
        local trackR = { x = zeroX - halfW, y = barY + barH / 2, width = halfW * 2, height = barH }
        drawNodeRoundRect(bdn, trackR, 1.0, 5, cc.c4f(0.75, 0.85, 1.0, 0.22), cc.c4f(0.06, 0.08, 0.16, 0.68))

        for k = -2, 2 do
            if k ~= 0 then
                local tx = zeroX + k * (halfW * 0.45)
                bdn:drawSegment(cc.p(tx, barY - barH / 2 + 2), cc.p(tx, barY + barH / 2 - 2), 0.7, cc.c4f(1, 1, 1, 0.14))
            end
        end

        if hasData then
            local sw = state.curSwing or 0
            local ratio = clamp(math.abs(sw) / 14.0, 0.025, 1.0)
            local len = math.max(5, halfW * ratio)
            local rad = (len >= 10) and 3 or 0
            if sw >= 0 then
                drawNodeRoundRect(bdn, { x = zeroX, y = barY + barH / 2 - 2, width = len, height = barH - 4 }, 0, rad, cc.c4f(0, 0, 0, 0), cc.c4f(0.16, 0.84, 0.50, 0.92))
            else
                drawNodeRoundRect(bdn, { x = zeroX - len, y = barY + barH / 2 - 2, width = len, height = barH - 4 }, 0, rad, cc.c4f(0, 0, 0, 0), cc.c4f(0.95, 0.24, 0.34, 0.92))
            end
            if state.swingValLbl then
                local sign = sw >= 0 and "+" or ""
                state.swingValLbl:setString(string.format("%s%.2f%%", sign, sw))
                state.swingValLbl:setColor(sw >= 0 and cc.c3b(74, 228, 140) or cc.c3b(251, 113, 133))
            end
            if state.swingHintLbl then
                if bestLookup["round_swing"] then
                    state.swingHintLbl:setString("LEADER · 回合影响")
                    state.swingHintLbl:setColor(cc.c3b(255, 224, 102))
                else
                    state.swingHintLbl:setString("(回合影响 · 胜率净贡献)")
                    state.swingHintLbl:setColor(cc.c3b(168, 184, 210))
                end
            end
        else
            if state.swingValLbl then
                state.swingValLbl:setString("-- %")
                state.swingValLbl:setColor(cc.c3b(148, 163, 184))
            end
            if state.swingHintLbl then
                state.swingHintLbl:setString("(回合影响 · 暂无比赛记录)")
                state.swingHintLbl:setColor(cc.c3b(148, 163, 184))
            end
        end
        bdn:drawSegment(cc.p(zeroX, barY - barH / 2 - 4), cc.p(zeroX, barY + barH / 2 + 4), 1.4, cc.c4f(1, 1, 1, 0.92))
    end

    if state.emptyBanner then
        state.emptyBanner:setVisible(not hasData)
    end
end

local function rebuildTopTabs()
    if not state.topBarHolder then return end
    state.topBarHolder:removeAllChildren()

    local keptBtns = {}
    for _, b in ipairs(state.buttons) do
        if not b.isTabBtn then table.insert(keptBtns, b) end
    end
    state.buttons = keptBtns

    local startX = 186
    local y = 696
    local btnW = 74
    local btnH = 34
    local gap = 5

    for idx = 1, 10 do
        local x = startX + (idx - 1) * (btnW + gap)
        local th = TEAM_THEMES[idx]
        local isSelected = (state.viewMode == "radar" and idx == state.teamIdx) or (state.viewMode == "matches" and idx == 10)
        local text = (idx <= 8 and ((th and th.short) or ("队" .. idx))) or (idx == 9 and "替补3" or "赛程榜")

        -- 100% AI-generated glass tab sprite (NO code-drawn button rectangles!)
        local sp = makeAssetSprite(isSelected and UI_TEX.tabActive or UI_TEX.tabIdle, btnW + (isSelected and 8 or 2), btnH + (isSelected and 8 or 2))
        if sp then
            sp:setPosition(x + btnW / 2, y + btnH / 2)
            state.topBarHolder:addChild(sp, isSelected and 2 or 1)
        end

        local lbl = makeLabel(text, 15, isSelected and cc.c3b(255, 255, 255) or cc.c3b(190, 204, 226), cc.p(0.5, 0.5), 2)
        lbl:setPosition(x + btnW / 2, y + btnH / 2)
        state.topBarHolder:addChild(lbl, 3)

        table.insert(state.buttons, {
            isTabBtn = true,
            rect = cc.rect(x, y, btnW, btnH),
            onClick = function()
                if idx == 10 then
                    Radar_Dashboard.SetViewMode("matches")
                else
                    Radar_Dashboard.SelectTeam(idx)
                end
            end,
        })
    end
end

local function rebuildRightStage()
    if not state.rightHolder then return end
    state.rightHolder:removeAllChildren()

    local keptBtns = {}
    for _, b in ipairs(state.buttons) do
        if not b.isRosterBtn then table.insert(keptBtns, b) end
    end
    state.buttons = keptBtns

    if state.viewMode == "matches" then
        -- Frosted glass container panel built from subtle translucent layer + AI glass row strips
        local panelBg = cc.DrawNode:create()
        drawNodeRoundRect(panelBg, { x = 706, y = 608, width = 568, height = 538 }, 1.2, 18, cc.c4f(0.80, 0.88, 1.0, 0.25), cc.c4f(0.06, 0.08, 0.16, 0.65))
        state.rightHolder:addChild(panelBg, 0)

        local hdr = makeLabel("8 支战队 · 每队 2 局 × 10 回合战绩总览", 20, cc.c3b(255, 236, 155), cc.p(0.5, 0.5), 2)
        hdr:setPosition(STAGE_CX, 578)
        state.rightHolder:addChild(hdr, 2)

        local pl = state.payload
        if not pl or not pl.simulated then
            local tip = makeLabel("尚未开赛，点击右上「开赛模拟」即可生成全部 8 场赛果", 17, cc.c3b(170, 186, 212), cc.p(0.5, 0.5), 2)
            tip:setPosition(STAGE_CX, 360)
            state.rightHolder:addChild(tip, 2)
            return
        end

        for mi, m in ipairs(pl.matches or {}) do
            local rowY = 534 - (mi - 1) * 40
            local rowSp = makeAssetSprite(UI_TEX.tabIdle, 524, 34)
            if rowSp then
                rowSp:setPosition(STAGE_CX, rowY)
                rowSp:setOpacity(210)
                state.rightHolder:addChild(rowSp, 1)
            end
            local numLbl = makeLabel(string.format("G%d", m.no or mi), 14, cc.c3b(125, 211, 252), cc.p(0, 0.5), 1)
            numLbl:setPosition(748, rowY)
            state.rightHolder:addChild(numLbl, 2)

            local aWon = (m.sa or 0) > (m.sb or 0)
            local aLbl = makeLabel(m.a, 15, aWon and cc.c3b(255, 232, 128) or cc.c3b(203, 213, 225), cc.p(1, 0.5), 1)
            aLbl:setPosition(940, rowY)
            state.rightHolder:addChild(aLbl, 2)

            local scoreLbl = makeLabel(string.format("%d : %d", m.sa or 0, m.sb or 0), 17, cc.c3b(255, 255, 255), cc.p(0.5, 0.5), 2)
            scoreLbl:setPosition(STAGE_CX, rowY)
            state.rightHolder:addChild(scoreLbl, 2)

            local bLbl = makeLabel(m.b, 15, (not aWon) and cc.c3b(255, 232, 128) or cc.c3b(203, 213, 225), cc.p(0, 0.5), 1)
            bLbl:setPosition(1044, rowY)
            state.rightHolder:addChild(bLbl, 2)
        end

        local benchNames = table.concat(pl.bench_3 or {}, " · ")
        local bInfo = makeLabel("3 名替补第2局轮换: " .. benchNames, 14, cc.c3b(208, 160, 255), cc.p(0.5, 0.5), 1)
        bInfo:setPosition(STAGE_CX, 206)
        state.rightHolder:addChild(bInfo, 2)

        for ti, tm in ipairs(pl.teams or {}) do
            local col = (ti - 1) % 2
            local row = math.floor((ti - 1) / 2)
            local tx = 742 + col * 260
            local ty = 172 - row * 23
            local th = TEAM_THEMES[ti]
            local tLbl = makeLabel(string.format("%s  %d胜%d负 (%d-%d)", tm.name, tm.wins or 0, tm.losses or 0, tm.rounds_won or 0, tm.rounds_lost or 0), 13, cc.c3b(th.rgb[1], th.rgb[2], th.rgb[3]), cc.p(0, 0.5), 1)
            tLbl:setPosition(tx, ty)
            state.rightHolder:addChild(tLbl, 2)
        end
        return
    end

    -- Open Aurora Showcase Stage (EXACT clean visual restraint of reference image!)
    local hero, roster = getCurrentHero()
    if not hero then return end
    local theme = TEAM_THEMES[state.teamIdx] or TEAM_THEMES[1]
    local rgb = theme.rgb
    local cx = STAGE_CX

    -- Subtle soft translucent ambient crest ring behind live hero (resembling reference soft circular watermark)
    local auraDn = cc.DrawNode:create()
    auraDn:drawDot(cc.p(cx, 440), 135, cc.c4f(rgb[1] / 255, rgb[2] / 255, rgb[3] / 255, 0.11))
    auraDn:drawDot(cc.p(cx, 440), 92, cc.c4f(rgb[1] / 255, rgb[2] / 255, rgb[3] / 255, 0.13))
    state.rightHolder:addChild(auraDn, 1)

    -- 1. LIVE NATIVE SPINE SKELETAL CHARACTER (real breathing/blinking/animated Live2D-grade skeleton!)
    local halfPath, _, bodySpxId, spineScale = getHeroMeta(hero.gid)
    local liveAdded = false
    if bodySpxId and bodySpxId > 0 then
        local ok, spNode = pcall(function()
            local sc = clamp((spineScale or 0.65) * 1.65, 0.85, 1.35)
            return resdb.HunterSpineX(bodySpxId, sc)
        end)
        if ok and spNode then
            spNode:setPosition(cx, 336)
            spNode:setOpacity(40)
            state.rightHolder:addChild(spNode, 3)
            spNode:runAction(cc.FadeIn:create(0.32))
            -- Add gentle Live2D-style ambient float so even idle pose breathes smoothly
            spNode:runAction(cc.RepeatForever:create(cc.Sequence:create(
                cc.MoveBy:create(2.2, cc.p(0, 5)),
                cc.MoveBy:create(2.2, cc.p(0, -5))
            )))
            liveAdded = true
        end
    end

    -- Fallback smoothly to animated half portrait if any unit lacks Spine data
    if not liveAdded then
        local portrait = cc.Sprite:create(halfPath)
        if portrait then
            local sz = portrait:getContentSize()
            local baseScale = (sz.height > 10) and (250 / sz.height) or 0.70
            portrait:setPosition(cx, 440)
            portrait:setScale(baseScale)
            state.rightHolder:addChild(portrait, 3)
            portrait:runAction(cc.RepeatForever:create(cc.Sequence:create(
                cc.ScaleTo:create(1.8, baseScale * 1.018, baseScale * 1.028),
                cc.ScaleTo:create(1.8, baseScale, baseScale)
            )))
        end
    end

    -- 2. Clean Reference Typography Stack (EXACT layout hierarchy of Gemini 4 Neon screenshot)
    local teamTitle = (state.teamIdx <= 8 and state.payload and state.payload.teams and state.payload.teams[state.teamIdx])
        and state.payload.teams[state.teamIdx].name or "替补轮换席"
    local rank = computeGlobalRank(hero.gid)

    local subTeam = makeLabel(string.format("TEAM · %s · %s", teamTitle, hero.role_en or "FIGHTER"), 14, cc.c3b(180, 198, 224), cc.p(0.5, 0.5), 1)
    subTeam:setPosition(cx, 300)
    state.rightHolder:addChild(subTeam, 4)

    local subGold = makeLabel(string.format("%s · 资质 %d · %s", hero.role_cn or "", hero.apt or 13, hero.has_data and string.format("%d局 / %d回合", hero.mp or 0, hero.rp or 0) or "待开赛积累"), 13, cc.c3b(245, 206, 98), cc.p(0.5, 0.5), 1)
    subGold:setPosition(cx, 278)
    state.rightHolder:addChild(subGold, 4)

    local nameLbl = makeLabel(hero.name or "", 34, cc.c3b(255, 255, 255), cc.p(0.5, 0.5), 3)
    nameLbl:setPosition(cx, 240)
    state.rightHolder:addChild(nameLbl, 4)

    local rankLbl = makeLabel(hero.has_data and rankOrdinalLabel(rank) or "UNRANKED · 待出战", 18, cc.c3b(255, 196, 92), cc.p(0.5, 0.5), 2)
    rankLbl:setPosition(cx, 204)
    state.rightHolder:addChild(rankLbl, 4)

    -- 3. Bottom Row of AI-Generated Frosted Glass Member Switcher Cards (NO code-drawn card boxes!)
    local count = #roster
    local cardW = 94
    local cardH = 114
    local gap = 10
    local totalW = count * cardW + math.max(0, count - 1) * gap
    local startX = cx - totalW / 2
    local cardY = 62

    for idx, mem in ipairs(roster) do
        local x = startX + (idx - 1) * (cardW + gap)
        local isMe = (idx == state.slotIdx)
        local cardSp = makeAssetSprite(isMe and UI_TEX.cardActive or UI_TEX.cardIdle, cardW + (isMe and 8 or 2), cardH + (isMe and 8 or 2))
        if cardSp then
            cardSp:setPosition(x + cardW / 2, cardY + cardH / 2)
            state.rightHolder:addChild(cardSp, isMe and 3 or 2)
        end

        local _, headPath = getHeroMeta(mem.gid)
        local hSp = cc.Sprite:create(headPath)
        if hSp then
            local hs = hSp:getContentSize()
            local sc = (hs.width > 5) and (52 / math.max(hs.width, hs.height)) or 0.5
            hSp:setScale(sc)
            hSp:setPosition(x + cardW / 2, cardY + 70)
            state.rightHolder:addChild(hSp, 4)
        end

        local mLbl = makeLabel(mem.name or "", 12, isMe and cc.c3b(255, 255, 255) or cc.c3b(196, 210, 232), cc.p(0.5, 0.5), 1)
        mLbl:setPosition(x + cardW / 2, cardY + 32)
        state.rightHolder:addChild(mLbl, 4)

        local rtStr = mem.has_data and string.format("R %.2f", mem.rating or 0) or "--"
        local rtLbl = makeLabel(rtStr, 12, isMe and cc.c3b(255, 224, 102) or cc.c3b(125, 211, 252), cc.p(0.5, 0.5), 1)
        rtLbl:setPosition(x + cardW / 2, cardY + 15)
        state.rightHolder:addChild(rtLbl, 4)

        table.insert(state.buttons, {
            isRosterBtn = true,
            rect = cc.rect(x, cardY, cardW, cardH),
            onClick = function()
                Radar_Dashboard.SelectSlot(idx)
            end,
        })
    end
end

function Radar_Dashboard.SelectTeam(tIdx)
    if state.teamIdx == tIdx and state.viewMode == "radar" then return end
    state.viewMode = "radar"
    state.teamIdx = clamp(tIdx, 1, 9)
    state.slotIdx = 1
    rebuildTopTabs()
    rebuildRightStage()
    local hero = getCurrentHero()
    setupTargets(hero, true)
end

function Radar_Dashboard.SelectSlot(sIdx)
    if state.slotIdx == sIdx and state.viewMode == "radar" then return end
    state.viewMode = "radar"
    state.slotIdx = sIdx
    rebuildRightStage()
    local hero = getCurrentHero()
    setupTargets(hero, false)
end

function Radar_Dashboard.SetViewMode(mode)
    state.viewMode = mode
    rebuildTopTabs()
    rebuildRightStage()
end

function Radar_Dashboard.OnPayload(decoded)
    if type(decoded) ~= "table" then return end
    state.payload = decoded
    buildHeroLookup(decoded)
    if not state.layer or tolua.isnull(state.layer) then return end
    if state.statusLbl then
        if decoded.simulated then
            state.statusLbl:setString("已汇总：8 支战队 × 每队 2 局 × 10 回合轮替赛（全 43 名角色）")
            state.statusLbl:setColor(cc.c3b(120, 232, 168))
        else
            state.statusLbl:setString("初始空数据状态（0 局比赛 · 点击右上「开赛模拟」即可生成）")
            state.statusLbl:setColor(cc.c3b(245, 210, 110))
        end
    end
    rebuildTopTabs()
    rebuildRightStage()
    local hero = getCurrentHero()
    setupTargets(hero, true)
end

_G.OnRadarDataReceived = function(decoded)
    Radar_Dashboard.OnPayload(decoded)
end

local function onUpdate(dt)
    if not state.layer or tolua.isnull(state.layer) then return end
    state.pulsePhase = state.pulsePhase + dt

    if state.animActive then
        state.animElapsed = state.animElapsed + dt
        local p = clamp(state.animElapsed / state.animDuration, 0, 1)

        if state.expandFromClose then
            if p < 0.18 then
                local tp = p / 0.18
                local et = easeInOutCubic(tp)
                state.gridScale = math.max(0.05, 1.0 - 0.95 * et)
                state.gridAlpha = math.max(0.0, 1.0 - tp * 1.15)
                state.labelAlpha = math.max(0.0, 1.0 - tp * 1.6)
                state.bestBounce = 1.0
                for i = 1, 6 do
                    state.curRadii[i] = (state.startRadii[i] or 0) * (1.0 - et)
                    state.curVals[i] = state.startVals[i] or 0
                end
                state.curSwing = (state.startSwing or 0) * (1.0 - et)
            else
                local gp = clamp((p - 0.18) / 0.72, 0, 1)
                local dp = clamp((p - 0.28) / 0.72, 0, 1)
                local gs = easeRadarSpring(gp)
                local ds = easeRadarSpring(dp)
                local smoothDp = easeInOutCubic(dp)

                state.gridScale = 0.05 + 0.95 * gs
                state.gridAlpha = clamp(gp * 1.35, 0, 1)
                state.labelAlpha = clamp((p - 0.42) / 0.42, 0, 1)
                state.bestBounce = 1.0 + 0.34 * math.sin(dp * math.pi) * (1.0 - dp * 0.65)
                for i = 1, 6 do
                    state.curRadii[i] = (state.tgtRadii[i] or 0) * ds
                    state.curVals[i] = (state.tgtVals[i] or 0) * smoothDp
                end
                state.curSwing = (state.tgtSwing or 0) * ds
                for c = 1, 3 do
                    state.curRgb[c] = state.startRgb[c] + (state.tgtRgb[c] - state.startRgb[c]) * smoothDp
                end
            end
        else
            local smooth = easeInOutCubic(p)
            local spring = easeRadarSpring(p)
            state.gridScale = 1.0
            state.gridAlpha = 1.0
            state.labelAlpha = 1.0
            state.bestBounce = 1.0 + 0.28 * math.sin(p * math.pi) * (1.0 - p * 0.6)
            for i = 1, 6 do
                state.curRadii[i] = state.startRadii[i] + (state.tgtRadii[i] - state.startRadii[i]) * spring
                state.curVals[i] = state.startVals[i] + (state.tgtVals[i] - state.startVals[i]) * smooth
            end
            state.curSwing = state.startSwing + (state.tgtSwing - state.startSwing) * spring
            for c = 1, 3 do
                state.curRgb[c] = state.startRgb[c] + (state.tgtRgb[c] - state.startRgb[c]) * smooth
            end
        end

        if p >= 1.0 then
            state.animActive = false
            state.gridScale = 1.0
            state.gridAlpha = 1.0
            state.labelAlpha = 1.0
            state.bestBounce = 1.0
            for i = 1, 6 do
                state.curRadii[i] = state.tgtRadii[i]
                state.curVals[i] = state.tgtVals[i]
            end
            state.curSwing = state.tgtSwing
            state.curRgb = { state.tgtRgb[1], state.tgtRgb[2], state.tgtRgb[3] }
        end
        redrawRadar()
    else
        local hero = getCurrentHero()
        if not hero or not hero.has_data then
            redrawRadar()
        end
    end
end

function Radar_Dashboard.Close()
    if state.layer and not tolua.isnull(state.layer) then
        state.layer:unscheduleUpdate()
        state.layer:removeFromParent()
    end
    state.layer = nil
    state.stageNode = nil
    state.radarDraw = nil
    state.barDraw = nil
    state.rightHolder = nil
    state.topBarHolder = nil
    state.buttons = {}
    state.axisNodes = {}
end

function Radar_Dashboard.Open()
    if state.layer and not tolua.isnull(state.layer) then return end
    local scene = cc.Director:getInstance():getRunningScene()
    if not scene then return end

    local winSize = cc.Director:getInstance():getWinSize()
    local layer = cc.Layer:create()
    state.layer = layer
    state.buttons = {}
    state.axisNodes = {}

    local bgCover = cc.LayerColor:create(cc.c4b(6, 8, 18, 240), winSize.width, winSize.height)
    layer:addChild(bgCover, 0)

    local stage = cc.Node:create()
    stage:setContentSize(cc.size(DESIGN_W, DESIGN_H))
    stage:setAnchorPoint(cc.p(0.5, 0.5))
    stage:setPosition(winSize.width / 2, winSize.height / 2)
    local fitScale = math.min(winSize.width / DESIGN_W, winSize.height / DESIGN_H)
    stage:setScale(fitScale)
    layer:addChild(stage, 1)
    state.stageNode = stage

    -- Nano Banana 3 Ultra-Clean Dark Aurora Fluid Glassmorphism Background
    local bgSp = cc.Sprite:create(UI_TEX.bg)
    if bgSp then
        bgSp:setPosition(DESIGN_W / 2, DESIGN_H / 2)
        stage:addChild(bgSp, 0)
    end

    -- Top Header Title (minimalist, clean)
    local titleLbl = makeLabel("数据雷达图", 21, cc.c3b(244, 248, 255), cc.p(0, 0.5), 2)
    titleLbl:setPosition(28, 718)
    stage:addChild(titleLbl, 10)

    local subTitle = makeLabel("RATING 3.0", 11, cc.c3b(136, 198, 255), cc.p(0, 0.5), 1)
    subTitle:setPosition(28, 696)
    stage:addChild(subTitle, 10)

    local tbHolder = cc.Node:create()
    stage:addChild(tbHolder, 10)
    state.topBarHolder = tbHolder

    -- 3 Right Action Buttons — 100% AI-generated frosted glass PNG textures!
    local actionDefs = {
        { x = 988,  w = 132, h = 36, tex = UI_TEX.btnSim,   text = "开赛模拟(8队)", cb = function() Radar_Dashboard.SendRpc("run") end },
        { x = 1128, w = 96,  h = 36, tex = UI_TEX.btnReset, text = "清空重测",     cb = function() Radar_Dashboard.SendRpc("reset") end },
        { x = 1232, w = 68,  h = 36, tex = UI_TEX.btnClose, text = "关闭",         cb = function() Radar_Dashboard.Close() end },
    }
    for _, ad in ipairs(actionDefs) do
        local sp = makeAssetSprite(ad.tex, ad.w + 4, ad.h + 4)
        if sp then
            sp:setPosition(ad.x + ad.w / 2, 713)
            stage:addChild(sp, 10)
        end
        local lbl = makeLabel(ad.text, 15, cc.c3b(255, 255, 255), cc.p(0.5, 0.5), 2)
        lbl:setPosition(ad.x + ad.w / 2, 713)
        stage:addChild(lbl, 12)
        table.insert(state.buttons, {
            rect = cc.rect(ad.x, 695, ad.w, ad.h),
            onClick = ad.cb,
        })
    end

    local stLbl = makeLabel("正在同步云端联赛数据...", 13, cc.c3b(156, 174, 202), cc.p(0.5, 0.5), 1)
    stLbl:setPosition(RADAR_CX, 42)
    stage:addChild(stLbl, 10)
    state.statusLbl = stLbl

    local rDraw = cc.DrawNode:create()
    stage:addChild(rDraw, 6)
    state.radarDraw = rDraw

    local bDraw = cc.DrawNode:create()
    stage:addChild(bDraw, 6)
    state.barDraw = bDraw

    -- 6 Axis Typography Anchors tightly hugging the magnified 308px-diameter hexagon inside [82..645, 70..608]
    local axisLayout = {
        { dx = 0,    dy = 192, inline = true  }, -- 1. Top: KPR 0.85 (single-line header like reference!)
        { dx = 204,  dy = 96,  inline = false }, -- 2. Top-Right: Surviving
        { dx = 204,  dy = -86, inline = false }, -- 3. Bot-Right: ADR
        { dx = 0,    dy = -182,inline = true  }, -- 4. Bottom: KAST 80.0% (single-line footer like reference!)
        { dx = -204, dy = -86, inline = false }, -- 5. Bot-Left: Multi-kill
        { dx = -204, dy = 96,  inline = false }, -- 6. Top-Left: Rating
    }
    for i = 1, 6 do
        local ax = AXES[i]
        local lo = axisLayout[i]
        local lx = RADAR_CX + lo.dx
        local ly = RADAR_CY + lo.dy
        local tLbl, vLbl, cLbl, bNode

        if lo.inline then
            tLbl = makeLabel(ax.en, 18, cc.c3b(214, 226, 245), cc.p(1, 0.5), 1)
            tLbl:setPosition(lx - 8, ly + 4)
            stage:addChild(tLbl, 8)

            vLbl = makeLabel("--", 28, cc.c3b(255, 255, 255), cc.p(0, 0.5), 2)
            vLbl:setPosition(lx + 4, ly + 4)
            stage:addChild(vLbl, 8)

            cLbl = makeLabel("(" .. ax.cn .. ")", 13, cc.c3b(154, 172, 200), cc.p(0.5, 0.5), 1)
            cLbl:setPosition(lx, ly - 17)
            stage:addChild(cLbl, 8)

            bNode = cc.Node:create()
            bNode:setPosition(lx + 114, ly + 4)
        else
            tLbl = makeLabel(ax.en, 16, cc.c3b(214, 226, 245), cc.p(0.5, 0.5), 1)
            tLbl:setPosition(lx, ly + 22)
            stage:addChild(tLbl, 8)

            vLbl = makeLabel("--", 27, cc.c3b(255, 255, 255), cc.p(0.5, 0.5), 2)
            vLbl:setPosition(lx, ly - 2)
            stage:addChild(vLbl, 8)

            cLbl = makeLabel("(" .. ax.cn .. ")", 13, cc.c3b(154, 172, 200), cc.p(0.5, 0.5), 1)
            cLbl:setPosition(lx, ly - 23)
            stage:addChild(cLbl, 8)

            -- Place BEST cleanly below subtitle (never clipping outside glass edge!)
            bNode = cc.Node:create()
            bNode:setPosition(lx, ly - 44)
        end

        local bSp = makeAssetSprite(UI_TEX.tabActive, 58, 22)
        if bSp then bNode:addChild(bSp, 0) end
        local bTxt = makeLabel("BEST", 11, cc.c3b(255, 236, 130), cc.p(0.5, 0.5), 1)
        bNode:addChild(bTxt, 1)
        bNode:setVisible(false)
        stage:addChild(bNode, 9)

        state.axisNodes[i] = {
            titleLbl = tLbl,
            valLbl = vLbl,
            cnLbl = cLbl,
            bestPill = bNode,
        }
    end

    -- Bottom Horizontal Diverging Bar Chart Labels (Round Swing)
    local swTitle = makeLabel("Round Swing", 16, cc.c3b(226, 234, 248), cc.p(1, 0.5), 2)
    swTitle:setPosition(RADAR_CX - 14, 92)
    stage:addChild(swTitle, 8)

    local swVal = makeLabel("-- %", 21, cc.c3b(148, 163, 184), cc.p(0, 0.5), 2)
    swVal:setPosition(RADAR_CX - 2, 92)
    stage:addChild(swVal, 8)
    state.swingValLbl = swVal

    local swHint = makeLabel("(回合影响 · 胜率净贡献)", 12, cc.c3b(162, 178, 206), cc.p(0.5, 0.5), 1)
    swHint:setPosition(RADAR_CX, 146)
    stage:addChild(swHint, 8)
    state.swingHintLbl = swHint

    -- Empty State Glass Pill using AI-generated glass texture
    local eb = cc.Node:create()
    eb:setPosition(RADAR_CX, RADAR_CY)
    local ebSp = makeAssetSprite(UI_TEX.tabActive, 360, 48)
    if ebSp then eb:addChild(ebSp, 0) end
    local ebTxt = makeLabel("暂无战斗积累 · 点击右上「开赛模拟」", 15, cc.c3b(255, 238, 140), cc.p(0.5, 0.5), 2)
    eb:addChild(ebTxt, 1)
    stage:addChild(eb, 11)
    state.emptyBanner = eb

    local rh = cc.Node:create()
    stage:addChild(rh, 7)
    state.rightHolder = rh

    local listener = cc.EventListenerTouchOneByOne:create()
    listener:setSwallowTouches(true)
    listener:registerScriptHandler(function(touch, event)
        if not state.stageNode or tolua.isnull(state.stageNode) then return true end
        local pt = state.stageNode:convertToNodeSpace(touch:getLocation())
        state.pressedBtn = nil
        for _, b in ipairs(state.buttons) do
            if cc.rectContainsPoint(b.rect, pt) then
                state.pressedBtn = b
                break
            end
        end
        return true
    end, cc.Handler.EVENT_TOUCH_BEGAN)

    listener:registerScriptHandler(function(touch, event)
        if not state.stageNode or tolua.isnull(state.stageNode) then return end
        local pt = state.stageNode:convertToNodeSpace(touch:getLocation())
        if state.pressedBtn and cc.rectContainsPoint(state.pressedBtn.rect, pt) then
            local fn = state.pressedBtn.onClick
            state.pressedBtn = nil
            if fn then pcall(fn) end
        else
            state.pressedBtn = nil
        end
    end, cc.Handler.EVENT_TOUCH_ENDED)

    layer:getEventDispatcher():addEventListenerWithSceneGraphPriority(listener, layer)
    layer:scheduleUpdateWithPriorityLua(onUpdate, 0)

    scene:addChild(layer, 9999)

    if _G.RadarLeagueData then
        Radar_Dashboard.OnPayload(_G.RadarLeagueData)
    else
        rebuildTopTabs()
        redrawRadar()
    end
    Radar_Dashboard.SendRpc("get")
end

return Radar_Dashboard
