#!/usr/bin/env python3
"""SMSP XXTEA cipher used by XCDS (星尘斗士) client scripts and config tables.

Matches libbladeflurry.so byte-for-byte.
Usage:
    python tools/smsp_codec.py decrypt input.lua output.lua
    python tools/smsp_codec.py encrypt input.lua output.lua
    python tools/smsp_codec.py verify  input_encrypted.lua
"""

from __future__ import annotations

import struct
import sys
from pathlib import Path

SMSP_SIGN = b"SMSP"
_KEY_BYTES = bytearray(16)
for _i in range(4):
    _KEY_BYTES[_i] = (SMSP_SIGN[_i] << 3) & 0xFF
for _i in range(4, 16):
    _KEY_BYTES[_i] = (int(_i * 1.3) ^ 0x5A) & 0xFF
SMSP_KEY = struct.unpack("<4I", bytes(_KEY_BYTES))
SMSP_DELTA = 0xB9379E79


def smsp_encrypt(plain: bytes) -> bytes:
    """Encrypt raw Lua bytes into SMSP-prefixed XXTEA payload."""
    orig_len = len(plain)
    pad = (4 - (orig_len % 4)) % 4
    buf = plain + (b"\x00" * pad) + struct.pack("<I", orig_len)
    n = len(buf) // 4
    v = list(struct.unpack(f"<{n}I", buf))
    rounds = 6 + 52 // n
    s = 0
    z = v[n - 1]
    for _ in range(rounds):
        s = (s + SMSP_DELTA) & 0xFFFFFFFF
        e = (s >> 2) & 3
        for p in range(n - 1):
            y = v[p + 1]
            mx = (
                (((z >> 3) ^ (y << 2)) + ((y >> 3) ^ (z << 3)))
                ^ ((s ^ y) + (SMSP_KEY[(p & 3) ^ e] ^ z))
            ) & 0xFFFFFFFF
            v[p] = (v[p] + mx) & 0xFFFFFFFF
            z = v[p]
        y = v[0]
        mx = (
            (((z >> 3) ^ (y << 2)) + ((y >> 3) ^ (z << 3)))
            ^ ((s ^ y) + (SMSP_KEY[((n - 1) & 3) ^ e] ^ z))
        ) & 0xFFFFFFFF
        v[n - 1] = (v[n - 1] + mx) & 0xFFFFFFFF
        z = v[n - 1]
    return SMSP_SIGN + struct.pack(f"<{n}I", *v)


def smsp_decrypt(data: bytes) -> bytes:
    """Decrypt SMSP-prefixed XXTEA payload back to original Lua bytes."""
    if data[:4] != SMSP_SIGN:
        raise ValueError(f"Expected SMSP header, got {data[:4]!r}")
    body = data[4:]
    n = len(body) // 4
    v = list(struct.unpack(f"<{n}I", body))
    rounds = 6 + 52 // n
    s = (rounds * SMSP_DELTA) & 0xFFFFFFFF
    y = v[0]
    while s != 0:
        e = (s >> 2) & 3
        for p in range(n - 1, 0, -1):
            z = v[p - 1]
            mx = (
                (((z >> 3) ^ (y << 2)) + ((y >> 3) ^ (z << 3)))
                ^ ((s ^ y) + (SMSP_KEY[(p & 3) ^ e] ^ z))
            ) & 0xFFFFFFFF
            v[p] = (v[p] - mx) & 0xFFFFFFFF
            y = v[p]
        z = v[n - 1]
        mx = (
            (((z >> 3) ^ (y << 2)) + ((y >> 3) ^ (z << 3)))
            ^ ((s ^ y) + (SMSP_KEY[(0 & 3) ^ e] ^ z))
        ) & 0xFFFFFFFF
        v[0] = (v[0] - mx) & 0xFFFFFFFF
        y = v[0]
        s = (s - SMSP_DELTA) & 0xFFFFFFFF
    out = struct.pack(f"<{n}I", *v)
    orig_len = struct.unpack("<I", out[-4:])[0]
    return out[:orig_len]


def main() -> None:
    if len(sys.argv) < 3:
        print(__doc__.strip())
        sys.exit(1)
    mode = sys.argv[1].lower()
    src = Path(sys.argv[2])
    if mode == "verify":
        raw = src.read_bytes()
        dec = smsp_decrypt(raw)
        assert smsp_encrypt(dec) == raw, "Round-trip mismatch!"
        print(f"[PASS] {src} ({len(raw)} -> {len(dec)} bytes, byte-for-byte round-trip OK)")
    elif mode in ("decrypt", "encrypt") and len(sys.argv) >= 4:
        dst = Path(sys.argv[3])
        raw = src.read_bytes()
        out = smsp_decrypt(raw) if mode == "decrypt" else smsp_encrypt(raw)
        dst.parent.mkdir(parents=True, exist_ok=True)
        dst.write_bytes(out)
        print(f"[OK] {mode}: {src} ({len(raw)}B) -> {dst} ({len(out)}B)")
    else:
        print(__doc__.strip())
        sys.exit(1)


if __name__ == "__main__":
    main()
