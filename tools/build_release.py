#!/usr/bin/env python3
"""Rebuild and sign a standalone rootless XCDS Android APK from any clean base APK.

Usage:
    python tools/build_release.py --base-apk base.apk --host 127.0.0.1 --port 9000 --out dist/StardustFighters.apk
"""

from __future__ import annotations

import argparse
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile
import zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(Path(__file__).resolve().parent))

from smsp_codec import smsp_decrypt, smsp_encrypt

PATCHED_LUA_SCRIPTS = [
    ("client_patches/stage/StageSceneCity.lua", "assets/scripts/stage/StageSceneCity.lua"),
    ("client_patches/ui/Common_Trans.lua", "assets/scripts/ui/Common_Trans.lua"),
    ("client_patches/ui/Activity_SpecialMain.lua", "assets/scripts/ui/Activity_SpecialMain.lua"),
    ("client_patches/ui/Award_Sign.lua", "assets/scripts/ui/Award_Sign.lua"),
    ("client_patches/ui/Activity_Main.lua", "assets/scripts/ui/Activity_Main.lua"),
    ("client_patches/module/database/db_other.lua", "assets/scripts/module/database/db_other.lua"),
    ("client_patches/net/ExecutePro.lua", "assets/scripts/net/ExecutePro.lua"),
    ("client_patches/ui/HXH_MainCity.lua", "assets/scripts/ui/HXH_MainCity.lua"),
    ("client_patches/ui/Radar_Dashboard.lua", "assets/scripts/ui/Radar_Dashboard.lua"),
]

PATCHED_TABLES = [
    "table_base_general.lua",
    "table_general_star.lua",
    "table_general_quality.lua",
    "table_general_break.lua",
    "table_hunter_awake.lua",
    "table_general_aptitude.lua",
    "table_general_transfer.lua",
    "table_general_skill.lua",
    "table_general_talent_effect.lua",
    "table_skill_buff.lua",
]

CUSTOM_RADAR_PNGS = [
    "radar_bg.png",
    "radar_btn.png",
    "btn_tab_idle.png",
    "btn_tab_active.png",
    "btn_sim.png",
    "btn_reset.png",
    "btn_close.png",
    "card_idle.png",
    "card_active.png",
]


def find_sdk_tool(name: str) -> str:
    found = shutil.which(name)
    if found:
        return found
    sdk_roots = [
        os.environ.get("ANDROID_HOME"),
        os.environ.get("ANDROID_SDK_ROOT"),
        str(Path.home() / "AppData/Local/Android/Sdk"),
        str(Path.home() / "Android/Sdk"),
    ]
    for sr in sdk_roots:
        if not sr:
            continue
        bt = Path(sr) / "build-tools"
        if bt.exists():
            for ver in sorted(bt.iterdir(), reverse=True):
                for ext in (".bat", ".exe", ""):
                    cand = ver / f"{name}{ext}"
                    if cand.exists():
                        return str(cand)
    raise FileNotFoundError(f"Android build-tool '{name}' not found. Install Android SDK build-tools and add to PATH.")


def ensure_keystore(keystore: Path) -> None:
    if keystore.exists():
        return
    keystore.parent.mkdir(parents=True, exist_ok=True)
    subprocess.run(
        [
            "keytool", "-genkeypair", "-v",
            "-keystore", str(keystore),
            "-alias", "xcdsdebug",
            "-keyalg", "RSA", "-keysize", "2048", "-validity", "10000",
            "-storepass", "android", "-keypass", "android",
            "-dname", "CN=XCDS Revival,O=OpenSource,C=CN",
        ],
        check=True,
    )


def build_apk(base_apk: Path, host: str, port: int, out_apk: Path, keystore: Path) -> None:
    zipalign = find_sdk_tool("zipalign")
    apksigner = find_sdk_tool("apksigner")
    ensure_keystore(keystore)

    # Inject target server host:port into StageSceneLogin.lua
    login_src = (ROOT / "client_patches/stage/StageSceneLogin.lua").read_text(encoding="utf-8")
    login_src = re.sub(r'local SERVER_IP = "[^"]*"', f'local SERVER_IP = "{host}"', login_src, count=1)
    login_src = re.sub(r'local SERVER_PORT = "[^"]*"', f'local SERVER_PORT = "{port}"', login_src, count=1)
    login_bytes = login_src.encode("utf-8")
    enc_login = smsp_encrypt(login_bytes)
    assert smsp_decrypt(enc_login) == login_bytes

    replacements: dict[str, bytes] = {
        "assets/scripts/stage/StageSceneLogin.lua": enc_login,
    }

    for src_rel, apk_rel in PATCHED_LUA_SCRIPTS:
        sp = ROOT / src_rel
        raw = sp.read_bytes()
        enc = smsp_encrypt(raw)
        assert smsp_decrypt(enc) == raw, f"SMSP round-trip failed for {src_rel}"
        replacements[apk_rel] = enc

    for tname in PATCHED_TABLES:
        tp = ROOT / "extracted/res_ch/table" / tname
        if tp.exists():
            raw = tp.read_bytes()
            enc = smsp_encrypt(raw)
            assert smsp_decrypt(enc) == raw, f"SMSP round-trip failed for {tname}"
            replacements[f"assets/res_ch/table/{tname}"] = enc

    for png in CUSTOM_RADAR_PNGS:
        ap = ROOT / "custom_assets/custom_radar" / png
        if ap.exists():
            replacements[f"assets/ccbResources/custom_radar/{png}"] = ap.read_bytes()

    out_apk.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(prefix="xcds_build_") as tmpdir:
        unsigned_apk = Path(tmpdir) / "unsigned.apk"
        aligned_apk = Path(tmpdir) / "aligned.apk"

        with zipfile.ZipFile(base_apk, "r") as zin, zipfile.ZipFile(unsigned_apk, "w") as zout:
            # Point defunct AoneSDK to localhost so startup does not stall 20+ seconds
            if "assets/aonesdk.json" in zin.namelist():
                sdk_cfg = json.loads(zin.read("assets/aonesdk.json").decode("utf-8"))
                sdk_cfg["host"] = "127.0.0.1"
                sdk_cfg["port"] = "7050"
                sdk_cfg["http_port"] = "8020"
                replacements["assets/aonesdk.json"] = json.dumps(sdk_cfg, ensure_ascii=False, indent=4).encode("utf-8")

            written: set[str] = set()
            for item in zin.infolist():
                name = item.filename
                if name.startswith("META-INF/") and (
                    name == "META-INF/MANIFEST.MF" or name.endswith((".SF", ".RSA", ".DSA", ".EC"))
                ):
                    continue
                written.add(name)
                data = replacements.get(name)
                if data is None:
                    data = zin.read(name)
                new_info = zipfile.ZipInfo(filename=name, date_time=item.date_time)
                new_info.compress_type = item.compress_type
                new_info.external_attr = item.external_attr
                zout.writestr(new_info, data, compress_type=item.compress_type)

            for extra_name, extra_data in replacements.items():
                if extra_name not in written:
                    zout.writestr(extra_name, extra_data, compress_type=zipfile.ZIP_DEFLATED)

        subprocess.run([zipalign, "-p", "-f", "4", str(unsigned_apk), str(aligned_apk)], check=True)
        subprocess.run(
            [
                apksigner, "sign",
                "--ks", str(keystore),
                "--ks-pass", "pass:android",
                "--key-pass", "pass:android",
                "--v1-signing-enabled", "true",
                "--v2-signing-enabled", "true",
                "--v3-signing-enabled", "true",
                "--out", str(out_apk),
                str(aligned_apk),
            ],
            check=True,
        )
        subprocess.run([apksigner, "verify", "--verbose", str(out_apk)], check=True)
    print(f"[DONE] Signed APK ready: {out_apk} ({out_apk.stat().st_size / 1048576:.1f} MB)")


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--base-apk", required=True, type=Path, help="Original XCDS APK path")
    parser.add_argument("--host", default="127.0.0.1", help="Game server host/IP")
    parser.add_argument("--port", default=9000, type=int, help="Game server TCP port")
    parser.add_argument("--out", default=Path("dist/StardustFighters_custom.apk"), type=Path)
    parser.add_argument("--keystore", default=Path("dist/debug.keystore"), type=Path)
    args = parser.parse_args()
    build_apk(args.base_apk, args.host, args.port, args.out, args.keystore)


if __name__ == "__main__":
    main()
