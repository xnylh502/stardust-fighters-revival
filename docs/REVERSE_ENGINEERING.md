# 逆向工程与复活拆解文档

本文档记录《星尘斗士》（包名 `com.xcds.jshy.mi`，小米渠道版，Cocos2d-x + Lua）从已停服原包到可完整离线/云端运行版本的全部逆向与还原细节。

---

## 一、原包技术栈与结构概览

| 项目 | 详情 |
| :--- | :--- |
| **包名** | `com.xcds.jshy.mi`（小米渠道版，内部 `appId = 2092`，`appName = 热血猎人`） |
| **客户端引擎** | Cocos2d-x + Lua（Spine `3.1.05` 骨骼动画 + CocoStudio `.ExportJson`） |
| **原生库** | `lib/armeabi/libbladeflurry.so`、`libBugly.so`、`libconnectionbase.so`、`libmilinkconnection.so` |
| **资产规模** | 约 `22,252` 个原始条目（`assets/ccbResources/` 12,276、`assets/res_ch/` 7,401、`assets/scripts/` 1,922、`assets/sound/` 372、`assets/shader/` 40、`assets/video/` 2） |
| **加密方式** | 脚本与配置表采用自定义 **`SMSP` 头 + 变种 XXTEA** 加密；图片、音频、Spine `.json/.atlas/.png` 均为明文 |
| **网络协议** | 长连接 TCP + 自定义 **RC4 流加密** + 小端序定长帧头 + `zlib` 压缩块 |

---

## 二、脚本与配置表 `SMSP` XXTEA 加解密还原

所有 `assets/scripts/**/*.lua` 与 `assets/res_ch/table/*.lua` 文件前 4 字节固定为 `b"SMSP"`，核心密钥派生与加密参数已与 `libbladeflurry.so` 实现**逐字节一致验证**（完整工具见 [`tools/smsp_codec.py`](../tools/smsp_codec.py)）：

- **密钥派生（16 字节 `<4I` 小端整数）**：
  - 前 4 字节：`(b"SMSP"[i] << 3) & 0xFF`
  - 后 12 字节：`(int(i * 1.3) ^ 0x5A) & 0xFF`（`i = 4..15`）
- **核心常量**：`DELTA = 0xB9379E79`（与标准 XXTEA 的 `0x9E3779B9` 不同）
- **填充格式**：尾部 `\x00` 对齐至 4 字节边界 + 4 字节小端原始长度 `orig_len`
- **循环轮数**：`rounds = 6 + 52 // n`
- **位移混淆项**：
  ```python
  mx = ((((z >> 3) ^ (y << 2)) + ((y >> 3) ^ (z << 3))) ^ ((s ^ y) + (KEY[(p & 3) ^ e] ^ z))) & 0xFFFFFFFF
  ```

验证命令：

```bash
python tools/smsp_codec.py decrypt encrypted.lua plain.lua
python tools/smsp_codec.py encrypt plain.lua rebuilt.lua
python tools/smsp_codec.py verify  rebuilt.lua
```

---

## 三、网络通信协议栈与 RC4 密钥派生

实现见 [`server/protocol.py`](../server/protocol.py) 与 [`server/main.py`](../server/main.py)，完全对齐 `libbladeflurry.so` 中的 `CHelpTool::getProtocolKeyGame()` 与 `aoneclient_xcore::RC4`：

1. **密钥派生**：
   ```python
   GAME_PROTOCOL_KEY = b"huntergameserverGprs20170630!@#"
   d1 = bytearray(hashlib.md5(GAME_PROTOCOL_KEY).digest())
   d1[7], d1[13] = d1[13], d1[7]
   rc4_key = hashlib.md5(bytes(d1)).digest()
   ```
   收发两个方向各自维护独立的流式 `RC4Stream` 状态。

2. **二进制帧头（小端序 `<I`）**：
   - **客户端 → 服务端请求（24 字节头）**：
     `[total_len:4][cmd_id:4][cseq:4][0:4][session_id:4][player_id:4][body]`
   - **服务端 → 客户端响应（`cmd_id & 1 == 1`，20 字节头）**：
     `[total_len:4][cmd_id:4][cseq:4][0:4][result:4][body]`
   - **服务端 → 客户端推送 Notice（`cmd_id & 1 == 0`，20 字节头）**：
     `[total_len:4][cmd_id:4][0:16][body]`

3. **压缩块格式（对应 `LuaHelp::Uncompress` / `Compress`）**：
   `[uncomp_len:4 LE] + zlib.compress(raw)`

4. **结构体序列化（自动解析 53 个 `msg_cg_*.lua`）**：
   `ProtocolRegistry` 启动时自动解析 `extracted/scripts/protocol/*.lua`，覆盖 **1,311 个结构体** 与 **1,815 个操作码**（每个结构体均以 4 字节自身总长度开头的 LE 字节流编码）。

---

## 四、核心复活过程拆解（从脏补丁到干净还原）

### 阶段 1：清除 16 个旧脏补丁
早期半成品为了掩盖服务端下发字段缺失，在模拟器热更缓存 `/data/data/com.xcds.jshy.mi/files/cache/dlc/scripts/` 塞入了 16 个硬改脚本（删红点系统 `tips.lua`、劫持 `CCBReaderLoad.lua`、硬跳过战斗阶段等待、强开 `instance_skip_team=true`），导致贴图/动画错乱、剧情死锁和技能缺失。

复活方案是**彻底清空脏补丁，将客户端还原至原版**，从服务端补全缺失字段，仅保留最小、可控的补丁集（见 [`client_patches/`](../client_patches/)）。

### 阶段 2：停服 SDK 瞬连绕过（免 Root 关键）
- 在 `assets/aonesdk.json` 中将失效的 `api01.dream-plus.com:7050` 改为 `127.0.0.1:7050`，启动时死 SDK 立即失败并跳过，消除 20+ 秒白屏/转圈卡顿。
- 在 [`client_patches/stage/StageSceneLogin.lua`](../client_patches/stage/StageSceneLogin.lua) 中跳过登录校验，直接构造 `LoginByNameReqBody` 连接目标服务器。
- 在 [`client_patches/ui/Common_Trans.lua`](../client_patches/ui/Common_Trans.lua) 中跳过失效热更 CDN。

### 阶段 3：纯 Python 离线/云端服务端重建
- [`server/lua_parser.py`](../server/lua_parser.py)：直接读取 `extracted/res_ch/table/` 下的 242 张原版 Lua 配置表。
- [`server/gamedata.py`](../server/gamedata.py)：加载 **43 位正式开放 JOJO 角色**（剔除 `大笨蛋` 测试占位及未开放联动废表）、**3,668 条技能**、**261 个 `map_role` 模型**、副本波次、飙马野郎 190 层、试炼场与多语言映射。
- [`server/stats.py`](../server/stats.py)：按原客户端公式补齐角色主动技能、被动、觉醒被动、装备（`step >= 1`）、战力及关卡怪物/BOSS 模型与技能。
- [`server/state.py`](../server/state.py) + [`server/handlers.py`](../server/handlers.py)：持久化 JSON 存档，实现登录、推图、扫荡、抽卡、养成、商店、邮件、签到福利、活动中心、杜王町、飙马野郎、试炼场、格斗场、公会、聊天 GM 指令及数据雷达图 RPC。

### 阶段 4：功能还原与新特性迭代
1. **大厅与大地图人机**：
   - [`client_patches/stage/StageSceneCity.lua`](../client_patches/stage/StageSceneCity.lua)：主城火车站大厅新增 **18 位自主逛街 JOJO 人机**（含称号与随机动作 AI）。
   - [`server/handlers.py`](../server/handlers.py)：杜王町大地图下发 **12 位同屏人机**（含光环、称号与跟随白狐宠）。
2. **80% 核心平衡调整**：对 10 大维度前 2 名共 **20 名角色**在 10 张核心配置表执行全链路 80% 平衡削弱（详表见 [`HERO_STATS_AND_BALANCE.md`](./HERO_STATS_AND_BALANCE.md)）。
3. **福利签到与活动中心修复**：修复 [`Award_Sign.lua`](../client_patches/ui/Award_Sign.lua)、[`Activity_SpecialMain.lua`](../client_patches/ui/Activity_SpecialMain.lua)、[`Activity_Main.lua`](../client_patches/ui/Activity_Main.lua)、[`db_other.lua`](../client_patches/module/database/db_other.lua) 的初始化时序与数据空表白屏问题，并注入完整历史签到与活动记录。
4. **全新「数据雷达图（Rating 3.0）」系统**：
   - 通过现有 `SendChatReqBody (15002)` / `ChatMessageNotice (22010)`（`content_type = "client_radar_json"`）实现**零协议破坏**的静默 JSON RPC 通道（[`ExecutePro.lua`](../client_patches/net/ExecutePro.lua) 拦截，不污染聊天窗与红点）。
   - 新增 [`server/radar_league.py`](../server/radar_league.py)（43 人 8 队 × 2 局 × 10 回合轮替首攻模拟引擎 & 7 项指标计算）。
   - 新增 [`client_patches/ui/Radar_Dashboard.lua`](../client_patches/ui/Radar_Dashboard.lua) 与 [`HXH_MainCity.lua`](../client_patches/ui/HXH_MainCity.lua) 顶栏入口，配合 [`custom_assets/custom_radar/`](../custom_assets/custom_radar/) 的 9 张 AI 生图极简磨砂玻璃资产，呈现 `308px` 大尺寸发光六边形雷达图、双阶段坍缩-弹簧绽放动效（`easeRadarSpring`, `s = 1.15`）及原生 `resdb.HunterSpineX` 活体骨骼角色舞台。
