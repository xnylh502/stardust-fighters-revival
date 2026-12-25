# 《星尘斗士》停服复活与 Rating 3.0 数据雷达图开源归档

> 本项目完整归档了已停服手游 **《星尘斗士》**（`com.xcds.jshy.mi`，Cocos2d-x + Lua）的逆向分析、纯 Python 离线/云端服务端重建、客户端最小补丁集、AI 生图极简玻璃 UI、**Rating 3.0 数据雷达图系统**及自动化打包运维工具。

---

## 下载可直接运行的手机 / 模拟器安装包

直接前往本仓库 **[Releases → v1.0.0](https://github.com/xnylh502/stardust-fighters-revival/releases/tag/v1.0.0)** 下载已签名的免 Root 安装包：

- 文件名：`StardustFighters_v1.0_cloud.apk`（从逍遥模拟器实机完整拉取归档）
- 体积：`836,722,687` 字节（约 `798.0 MB`）
- MD5：`4d3da032edbfc16f4ec27f5d04a0b059`
- 特性：免 Root、免电脑、免 ADB，内置绕过停服 AoneSDK（启动瞬连）、18 位主城人机、签到/活动修复、80% 平衡版数值表与全新「数据雷达图」面板。
- 说明：Release 预编译包默认直连作者测试云服（已隐去公网地址）；仓库源码 [`client_patches/stage/StageSceneLogin.lua`](client_patches/stage/StageSceneLogin.lua) 默认为 `127.0.0.1:9000`，可用 [`tools/build_release.py`](tools/build_release.py) 随时改为任意自建服务器 IP 重打签名 APK。

---

## 复活效果与实机截图

### 1. 主城火车站大厅（18 位自主逛街 JOJO 人机 + 顶栏「数据雷达图」入口）
![主城大厅与数据雷达图按钮](docs/screenshots/01_maincity.png)

### 2. 数据雷达图（Rating 3.0 · 6 维发光六边形 + 独立 Round Swing 条 + 原生 Spine 活体舞台）
| 白金远征队（阿雷西） | 九荣神团（艾西迪西 · `BEST` + 负影响红条） |
| :---: | :---: |
| ![白金队雷达图](docs/screenshots/02_radar_team1.png) | ![艾西迪西BEST与红条](docs/screenshots/03_radar_best_neg.png) |

| MVP 视角（诅咒的迪波 · `2ND PODIUM`） | 替补 3 轮换席（伊奇 Spine 骨骼） |
| :---: | :---: |
| ![诅咒的迪波MVP](docs/screenshots/04_radar_mvp.png) | ![替补席伊奇](docs/screenshots/05_radar_bench.png) |

### 3. 8 支战队 × 每队 2 局 × 10 回合战绩总览
![8队10回合赛程总览](docs/screenshots/06_radar_matches.png)

---

## 仓库目录拆解（看懂怎么复活的）

```text
stardust-fighters-revival/
├── docs/
│   ├── REVERSE_ENGINEERING.md      # 逆向工程与复活全流程（SMSP XXTEA、RC4 密钥、帧头、脏补丁清理）
│   ├── GAMEPLAY_AND_SYSTEMS.md     # 游戏整体玩法、已复活系统、Rating 3.0 七项指标公式、GM 指令
│   ├── HERO_STATS_AND_BALANCE.md   # 全 43 位角色真实面板与倍率表 + 20 人 80% 削弱 + 16 强锦标赛战报
│   ├── MAINTENANCE_AND_DEPLOY.md   # 本地/云服部署、修改 IP 重打 APK、二次开发与隐藏角色说明
│   └── screenshots/                # 实机验证截图
├── server/                         # 纯 Python 3 asyncio 服务端（0 第三方依赖）
│   ├── main.py                     # TCP 长连接入口（默认 0.0.0.0:9000，RC4 流加密）
│   ├── protocol.py                 # 协议自动加载、二进制编解码、RC4 与 zlib
│   ├── lua_parser.py               # Lua 配置表解析器
│   ├── gamedata.py                 # 43 位正式角色、3,668 条技能、261 个模型加载器
│   ├── stats.py                    # 角色属性、技能、被动、觉醒、装备与战力计算
│   ├── state.py                    # 玩家 JSON 存档、福利签到与活动历史记录
│   ├── handlers.py                 # 全模块协议处理器 + GM 指令 + 杜王町人机 + 雷达 RPC
│   └── radar_league.py             # 43 人 8 队 × 2 局 × 10 回合轮替首攻与 Rating 3.0 引擎
├── client_patches/                 # 客户端最小精简补丁集（明文 Lua）
│   ├── stage/
│   │   ├── StageSceneLogin.lua     # 跳过停服 AoneSDK，支持配置服务器地址（默认 127.0.0.1:9000）
│   │   └── StageSceneCity.lua      # 主城火车站大厅 18 位自主逛街 JOJO 人机
│   ├── ui/
│   │   ├── Common_Trans.lua        # 跳过失效热更 CDN
│   │   ├── HXH_MainCity.lua        # 主城顶栏「数据雷达图」入口
│   │   ├── Radar_Dashboard.lua     # Rating 3.0 雷达图 + 弹簧绽放动效 + 原生 Spine 舞台
│   │   ├── Award_Sign.lua          # 每日签到时序白屏修复
│   │   ├── Activity_SpecialMain.lua# 福利页签修复
│   │   └── Activity_Main.lua       # 活动中心渲染修复
│   ├── net/
│   │   └── ExecutePro.lua          # 15002/22010 静默雷达数据通道拦截
│   └── module/database/
│       └── db_other.lua            # 活动记录解析兼容修复
├── custom_assets/custom_radar/     # 9 张 AI 生图极简磨砂玻璃 UI 透明贴图 PNG
├── extracted/
│   ├── scripts/protocol/           # 53 个原版协议 schema Lua（1,311 结构体 / 1,815 操作码）
│   └── res_ch/table/               # 242 个配置表 Lua（含当前 80% 平衡版数值）
├── tools/
│   ├── smsp_codec.py               # SMSP XXTEA 逐字节一致加解密 CLI 工具
│   ├── build_release.py            # 重打包并执行 V1+V2+V3 签名的 APK 构建脚本
│   └── verify_handshake.py         # RC4 + LoginByNameReqBody 连通性校验脚本
└── deploy/
    └── install_cloud_service.sh    # Linux systemd 一键安装与 UFW 放行脚本
```

---

## 快速上手（自建私服）

```bash
# 1. 启动纯 Python 服务端（无需 pip install）
python3 -u -m server.main

# 2. 新终端验证 RC4 登录握手
python3 tools/verify_handshake.py --host 127.0.0.1 --port 9000
```

如需重打连接自己 IP 的客户端 APK、部署 Linux 云端服务或调整数值/新增角色，请查看：
- [逆向工程与复活拆解文档](docs/REVERSE_ENGINEERING.md)
- [游戏整体玩法与系统介绍](docs/GAMEPLAY_AND_SYSTEMS.md)
- [角色面板数值、平衡调整与锦标赛战报](docs/HERO_STATS_AND_BALANCE.md)
- [维护、自建部署与二次开发指南](docs/MAINTENANCE_AND_DEPLOY.md)

---

## 免责声明

本项目仅供老游戏数据保存、逆向工程学习与技术研究交流使用；原游戏名称、角色形象、美术与音频素材版权均归原权利人所有。请勿用于任何商业用途。
