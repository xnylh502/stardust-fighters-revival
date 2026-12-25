# 维护、自建部署与二次开发指南

---

## 一、快速启动服务端（纯 Python 3，零第三方依赖）

本仓库服务端 [`server/`](../server/) 仅依赖 Python 3.10+ 标准库（`asyncio`、`hashlib`、`zlib`、`struct`、`json`）。

### 1. 本地运行

```bash
# 默认监听 0.0.0.0:9000，存档保存在 server/saves/
python3 -u -m server.main

# 可选环境变量
XCDS_HOST=0.0.0.0 XCDS_PORT=9000 XCDS_SAVE_DIR=./my_saves python3 -u -m server.main
```

### 2. 验证连通性（真实 RC4 握手）

```bash
python3 tools/verify_handshake.py --host 127.0.0.1 --port 9000
```

看到 `resp=20011 (LoginByNameRespBody) res=0` 即表示服务端正常工作。

### 3. Linux 云服务器一键部署（`systemd` 开机自启）

将仓库上传至服务器 `/opt/xcds-server` 后执行：

```bash
chmod +x /opt/xcds-server/deploy/install_cloud_service.sh
sudo /opt/xcds-server/deploy/install_cloud_service.sh
```

日常运维命令：

```bash
sudo systemctl status xcds-server
sudo journalctl -u xcds-server -f
sudo systemctl restart xcds-server
```

---

## 二、修改服务器 IP 或二次修改 Lua / 配置表并重打 APK

如果你希望**完全脱离测试云服、连自己的局域网/云服务器**，或修改了 `client_patches/`、`extracted/res_ch/table/`、`custom_assets/`：

1. 准备好原始 `base.apk`（或本仓库 Release 发布的 APK）及 Android SDK `build-tools`（`zipalign` / `apksigner`）与 Java `keytool`。
2. 运行打包脚本：

```bash
python tools/build_release.py \
  --base-apk base.apk \
  --host 192.168.1.10 \
  --port 9000 \
  --out dist/StardustFighters_local.apk
```

脚本会自动完成：
1. 将 `--host` / `--port` 注入 [`StageSceneLogin.lua`](../client_patches/stage/StageSceneLogin.lua) 并做 `SMSP` XXTEA 加密与往返校验；
2. 将全部 `client_patches/` 补丁脚本与 10 张关键数值配置表做 `SMSP` XXTEA 加密；
3. 将 `custom_assets/custom_radar/*.png` 打包进 `assets/ccbResources/custom_radar/`；
4. 将 `assets/aonesdk.json` 指向 `127.0.0.1:7050` 避免停服 SDK 阻塞启动；
5. 执行 `zipalign -p -f 4` 与 `apksigner` V1 + V2 + V3 签名并校验。

> **本地模拟器直连技巧**：使用 `adb reverse tcp:9000 tcp:9000` 并打包 `--host 127.0.0.1 --port 9000`，即可完全不受局域网 IP 变化影响。

---

## 三、二次扩展与魔改指南

1. **调整现有角色数值 / 技能**：
   - 仅改基础属性/掉落/抽卡/商店/GM：直接修改 `server/stats.py`、`server/handlers.py` 或 `server/state.py`，重启服务端即可全端生效（无需重装 APK）。
   - 改技能倍率、段数、CD、Buff 概率与持续时间：同步修改 `extracted/res_ch/table/table_general_skill.lua` / `table_skill_buff.lua` 并重打 APK。
2. **解锁安装包内置的 41 位隐藏角色**：
   - 原包中还保留着 `is_open = 0` 的 41 位隐藏角色（包括虹村亿泰及部分原版联动 14 资角色），其 Spine 骨骼、贴图和技能表均完整存在于原 APK 中；打开开关并同步表即可使用。
3. **增改大厅人机**：
   - 主城火车站大厅 18 位逛街人机列表位于 [`client_patches/stage/StageSceneCity.lua`](../client_patches/stage/StageSceneCity.lua) 顶部 `CITY_BOT_ROSTER`。
   - 杜王町大地图 12 位人机位于 `server/handlers.py`。
4. **重置或重新运行数据雷达图联赛**：
   - 在游戏内「数据雷达图」面板右上角点击 **「清空重测」** 或 **「开赛模拟(8队)」**；或删除服务端 `server/saves/radar_league.json` 后重启。
