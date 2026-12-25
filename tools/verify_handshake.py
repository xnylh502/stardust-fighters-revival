#!/usr/bin/env python3
"""Verify live XCDS server connectivity via authentic RC4 + LoginByNameReqBody handshake.

Usage:
    python tools/verify_handshake.py --host 127.0.0.1 --port 9000
"""

from __future__ import annotations

import argparse
import socket
import struct
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT))

from server.protocol import ProtocolRegistry, RC4Stream, derive_rc4_key


def verify_handshake(host: str, port: int, role_name: str = "tester") -> bool:
    reg = ProtocolRegistry(ROOT / "extracted")
    key = derive_rc4_key()
    rc4_out = RC4Stream(key)
    rc4_in = RC4Stream(key)

    body = reg.encode_struct("LoginByNameReqBody", {"roleName": role_name})
    cmd_id = reg.name_to_id["LoginByNameReqBody"]
    total_len = 24 + len(body)
    frame = struct.pack("<IIIIII", total_len, cmd_id, 1, 0, 0, 0) + body

    with socket.create_connection((host, port), timeout=10) as s:
        s.settimeout(10)
        s.sendall(rc4_out.update(frame))
        enc_hdr = b""
        while len(enc_hdr) < 4:
            chunk = s.recv(4 - len(enc_hdr))
            if not chunk:
                raise ConnectionError("EOF before response length")
            enc_hdr += chunk
        dec_hdr = rc4_in.update(enc_hdr)
        (resp_len,) = struct.unpack("<I", dec_hdr)
        rem = resp_len - 4
        enc_rest = b""
        while len(enc_rest) < rem:
            chunk = s.recv(min(65536, rem - len(enc_rest)))
            if not chunk:
                raise ConnectionError("EOF during response body")
            enc_rest += chunk
        dec_rest = rc4_in.update(enc_rest)
        full = dec_hdr + dec_rest
        r_len, r_cmd, r_cseq, r_res = struct.unpack("<IIII", full[:16])
        resp_name = reg.id_to_name.get(r_cmd, str(r_cmd))
        print(f"[VERIFY] {host}:{port} -> resp={r_cmd} ({resp_name}) res={r_res} bytes={r_len}")
        return r_res == 0 and r_cmd == cmd_id + 1


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--host", default="127.0.0.1")
    parser.add_argument("--port", type=int, default=9000)
    parser.add_argument("--role", default="tester")
    args = parser.parse_args()
    ok = verify_handshake(args.host, args.port, args.role)
    sys.exit(0 if ok else 1)


if __name__ == "__main__":
    main()
