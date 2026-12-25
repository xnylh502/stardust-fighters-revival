"""Exact wire protocol, RC4 stream cipher, zlib helper, and auto-parsed message schemas.

Matches libbladeflurry.so:
  - CHelpTool::getProtocolKeyGame() = "huntergameserverGprs20170630!@#"
  - aoneclient_xcore::RC4::init(string): d1 = md5(key); swap(d1[7], d1[13]); d2 = md5(d1); RC4(d2)
  - Client -> Server packet: [total_len:4][cmd_id:4][cseq:4][0:4][session_id:4][player_id:4][body]
  - Server -> Client response (cmd_id & 1 == 1): [total_len:4][cmd_id:4][cseq:4][0:4][result:4][body]
  - Server -> Client notice   (cmd_id & 1 == 0): [total_len:4][cmd_id:4][0:16][body]
  - LuaHelp::Uncompress / Compress: [uncomp_len:4 LE] + zlib.compress(raw)
  - msg_serializer.lua + lpack: LE, every struct prefixed by uint32 total byte len (incl. 4B len).
"""

from __future__ import annotations

import hashlib
import re
import struct
import zlib
from pathlib import Path
from typing import Any

from .lua_parser import LuaTableParser, load_csv_lua_table

GAME_PROTOCOL_KEY = b"huntergameserverGprs20170630!@#"

BASIC_TYPES: dict[str, tuple[str, Any]] = {
    "int8": ("<b", 0),
    "uint8": ("<B", 0),
    "int16": ("<h", 0),
    "uint16": ("<H", 0),
    "int32": ("<i", 0),
    "uint32": ("<I", 0),
    "int64": ("<q", 0),
    "bool": ("<B", False),
    "float": ("<f", 0.0),
    "double": ("<d", 0.0),
    "string": ("str", ""),
}


def derive_rc4_key(key: bytes = GAME_PROTOCOL_KEY) -> bytes:
    """Exact replica of aoneclient_xcore::RC4::init(const std::string&)."""
    d1 = bytearray(hashlib.md5(key).digest())
    d1[7], d1[13] = d1[13], d1[7]
    return hashlib.md5(bytes(d1)).digest()


class RC4Stream:
    """Stateful streaming RC4 matching aoneclient_xcore::RC4::init / update."""

    __slots__ = ("s", "i", "j")

    def __init__(self, key_bytes: bytes):
        s = list(range(256))
        j = 0
        klen = len(key_bytes)
        for i in range(256):
            j = (j + s[i] + key_bytes[i % klen]) & 0xFF
            s[i], s[j] = s[j], s[i]
        self.s = s
        self.i = 0
        self.j = 0

    def update(self, data: bytes | bytearray) -> bytes:
        s = self.s
        i = self.i
        j = self.j
        out = bytearray(len(data))
        for idx, b in enumerate(data):
            i = (i + 1) & 0xFF
            si = s[i]
            j = (j + si) & 0xFF
            sj = s[j]
            s[i], s[j] = sj, si
            out[idx] = b ^ s[(si + sj) & 0xFF]
        self.i = i
        self.j = j
        return bytes(out)


def compress_blob(raw: bytes) -> bytes:
    """Exact inverse of LuaHelp::Uncompress: <I uncompressed_len + zlib.compress."""
    return struct.pack("<I", len(raw)) + zlib.compress(raw)


def decompress_blob(blob: bytes) -> bytes:
    if len(blob) < 4:
        return b""
    return zlib.decompress(blob[4:])


class ProtocolRegistry:
    """Auto-loaded registry of all message structs, opcodes, and enums from extracted/scripts/protocol."""

    def __init__(self, extracted_root: str | Path):
        self.root = Path(extracted_root)
        self.defs: dict[str, dict[str, Any]] = {}
        self.id_to_name: dict[int, str] = {}
        self.name_to_id: dict[str, int] = {}
        self.enums: dict[str, dict[str, int]] = {}
        self._load_all()

    def _load_all(self) -> None:
        proto_dir = self.root / "scripts" / "protocol"
        top_assign_re = re.compile(r"^([A-Za-z_][A-Za-z0-9_]*)\s*=\s*\{", re.M)

        for path in sorted(proto_dir.glob("*.lua")):
            text = path.read_text(encoding="utf-8", errors="ignore")
            pos = 0
            while True:
                m = top_assign_re.search(text, pos)
                if not m:
                    break
                var_name = m.group(1)
                parser = LuaTableParser(text)
                parser.i = m.end() - 1
                obj = parser.parse_table()
                pos = parser.i
                if isinstance(obj, dict) and "name" in obj and ("id" in obj or "attribs" in obj):
                    struct_name = obj.get("name") or var_name
                    # Register under both Lua global var_name and internal ["name"]
                    attribs = obj.get("attribs") or []
                    msg_id = int(obj.get("id") or 0)
                    entry = {
                        "var": var_name,
                        "name": struct_name,
                        "id": msg_id,
                        "attribs": attribs,
                    }
                    self.defs[var_name] = entry
                    if struct_name != var_name:
                        self.defs.setdefault(struct_name, entry)
                    if msg_id > 0:
                        self.id_to_name[msg_id] = var_name
                        self.name_to_id[var_name] = msg_id
                elif isinstance(obj, dict):
                    # Enum table
                    enum_map = {k: v for k, v in obj.items() if isinstance(k, str) and isinstance(v, int)}
                    if enum_map:
                        self.enums[var_name] = enum_map

        # Authoritative opcode mapping from client_table_msg.lua (resolves deprecated duplicate IDs)
        msg_tbl_path = self.root / "res_ch" / "table" / "client_table_msg.lua"
        if msg_tbl_path.exists():
            msg_tbl = load_csv_lua_table(msg_tbl_path)
            for k, row in msg_tbl.items():
                if isinstance(row, dict) and "id" in row and "name" in row:
                    op_id = int(row["id"])
                    op_name = str(row["name"])
                    self.id_to_name[op_id] = op_name
                    self.name_to_id[op_name] = op_id
                elif isinstance(row, list) and len(row) >= 2:
                    op_id = int(row[0])
                    op_name = str(row[1])
                    self.id_to_name[op_id] = op_name
                    self.name_to_id[op_name] = op_name

    def get_def(self, name_or_id: str | int) -> dict[str, Any] | None:
        if isinstance(name_or_id, int):
            name = self.id_to_name.get(name_or_id)
            return self.defs.get(name) if name else None
        return self.defs.get(name_or_id)

    def create_default(self, struct_name: str) -> dict[str, Any]:
        defn = self.defs.get(struct_name)
        if not defn:
            return {}
        out: dict[str, Any] = {}
        for attr in defn["attribs"]:
            aname, atype = attr[0], attr[1]
            is_rep = len(attr) >= 3 and attr[2] == "repeat"
            if is_rep:
                out[aname] = []
            elif atype in BASIC_TYPES:
                out[aname] = BASIC_TYPES[atype][1]
            else:
                out[aname] = self.create_default(atype)
        return out

    def encode_struct(self, struct_name: str, data: dict[str, Any] | None) -> bytes:
        defn = self.defs.get(struct_name)
        if not defn:
            raise KeyError(f"Unknown message struct: {struct_name}")
        attribs = defn["attribs"]
        if not attribs:
            return struct.pack("<I", 4)
        obj = data or {}
        parts: list[bytes] = []
        for attr in attribs:
            aname, atype = attr[0], attr[1]
            is_rep = len(attr) >= 3 and attr[2] == "repeat"
            val = obj.get(aname)
            if is_rep:
                items = val if val is not None else []
                parts.append(struct.pack("<I", len(items)))
                for item in items:
                    parts.append(self._encode_field(atype, item))
            else:
                parts.append(self._encode_field(atype, val))
        body = b"".join(parts)
        return struct.pack("<I", 4 + len(body)) + body

    def _encode_field(self, atype: str, val: Any) -> bytes:
        if atype == "string":
            if val is None:
                b = b""
            elif isinstance(val, (bytes, bytearray)):
                b = bytes(val)
            else:
                b = str(val).encode("utf-8")
            return struct.pack("<I", len(b)) + b
        if atype == "bool":
            return struct.pack("<B", 1 if val else 0)
        if atype in BASIC_TYPES:
            fmt, default = BASIC_TYPES[atype]
            v = default if val is None else val
            if fmt in ("<f", "<d"):
                return struct.pack(fmt, float(v))
            iv = int(v)
            if fmt == "<B":
                iv &= 0xFF
            elif fmt == "<H":
                iv &= 0xFFFF
            elif fmt == "<I":
                iv &= 0xFFFFFFFF
            return struct.pack(fmt, iv)
        return self.encode_struct(atype, val if isinstance(val, dict) else None)

    def decode_struct(self, struct_name: str, buf: bytes, pos: int = 0) -> tuple[dict[str, Any], int]:
        defn = self.defs.get(struct_name)
        if not defn:
            return {}, len(buf)
        if pos + 4 > len(buf):
            return {}, len(buf)
        old_pos = pos
        (msglen,) = struct.unpack_from("<I", buf, pos)
        pos += 4
        end_pos = old_pos + msglen
        if msglen < 4 or end_pos > len(buf):
            return {}, len(buf)
        attribs = defn["attribs"]
        if not attribs:
            return {}, end_pos
        out: dict[str, Any] = {}
        for attr in attribs:
            if pos >= end_pos:
                break
            aname, atype = attr[0], attr[1]
            is_rep = len(attr) >= 3 and attr[2] == "repeat"
            if is_rep:
                (cnt,) = struct.unpack_from("<I", buf, pos)
                pos += 4
                arr = []
                for _ in range(cnt):
                    v, pos = self._decode_field(atype, buf, pos)
                    arr.append(v)
                out[aname] = arr
            else:
                v, pos = self._decode_field(atype, buf, pos)
                out[aname] = v
        return out, end_pos

    def _decode_field(self, atype: str, buf: bytes, pos: int) -> tuple[Any, int]:
        if atype == "string":
            (slen,) = struct.unpack_from("<I", buf, pos)
            pos += 4
            raw = buf[pos:pos + slen]
            pos += slen
            try:
                return raw.decode("utf-8"), pos
            except UnicodeDecodeError:
                return raw, pos
        if atype == "bool":
            (b,) = struct.unpack_from("<B", buf, pos)
            return bool(b), pos + 1
        if atype in BASIC_TYPES:
            fmt, _ = BASIC_TYPES[atype]
            sz = struct.calcsize(fmt)
            (v,) = struct.unpack_from(fmt, buf, pos)
            return v, pos + sz
        return self.decode_struct(atype, buf, pos)

    def pack_response(self, resp_id: int, cseq: int, result: int, body: bytes) -> bytes:
        """Build Server -> Client packet (before RC4 encryption)."""
        if resp_id & 1:
            # Response: 20-byte header
            total_len = 20 + len(body)
            hdr = struct.pack("<IIIIi", total_len, resp_id, cseq, 0, result)
            return hdr + body
        # Server -> Client Notice (even ID): 24-byte header
        total_len = 24 + len(body)
        hdr = struct.pack("<IIIIII", total_len, resp_id, 0, 0, 0, 0)
        return hdr + body

    def unpack_request(self, frame: bytes) -> tuple[int, int, int, int, bytes]:
        """Parse Client -> Server decrypted frame: returns (cmd_id, cseq, session_id, player_id, body)."""
        if len(frame) < 24:
            raise ValueError(f"Frame too short: {len(frame)}")
        total_len, cmd_id, cseq, _zero, session_id, player_id = struct.unpack_from("<IIIIII", frame, 0)
        return cmd_id, cseq, session_id, player_id, frame[24:total_len]
