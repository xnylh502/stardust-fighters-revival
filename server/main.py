"""Asyncio TCP server for XCDS (星尘斗士) offline / cloud revival on port 9000."""

from __future__ import annotations

import asyncio
import os
import socket
import struct
import sys
import traceback
from pathlib import Path

from .gamedata import GameData
from .handlers import GameSession
from .protocol import ProtocolRegistry, RC4Stream, derive_rc4_key
from .state import PlayerState

HOST = os.environ.get("XCDS_HOST", "0.0.0.0")
PORT = int(os.environ.get("XCDS_PORT", "9000"))
MAX_PACKET_LEN = 4 * 1024 * 1024
FIRST_PACKET_TIMEOUT = 30.0
IDLE_TIMEOUT = 300.0


class XCDSServer:
    def __init__(self, project_root: Path):
        self.root = project_root
        extracted = project_root / "extracted"
        env_save = os.environ.get("XCDS_SAVE_DIR")
        self.save_dir = Path(env_save) if env_save else (project_root / "server" / "saves")
        self.player_store: dict[str, PlayerState] = {}
        print("[BOOT] Loading protocol schemas from extracted/scripts/protocol ...")
        self.reg = ProtocolRegistry(extracted)
        print(f"[BOOT] Loaded {len(self.reg.defs)} structs, {len(self.reg.id_to_name)} opcodes.")
        print("[BOOT] Loading authentic JoJo game tables from extracted/res_ch/table ...")
        self.gd = GameData(extracted)
        print(f"[BOOT] Loaded {len(self.gd.generals)} heroes, {len(self.gd.general_skill)} skills, {len(self.gd.instances)} stages, {len(self.gd.map_role)} models.")
        self.rc4_key = derive_rc4_key()

    async def handle_client(self, reader: asyncio.StreamReader, writer: asyncio.StreamWriter) -> None:
        peer = writer.get_extra_info("peername")
        sock = writer.get_extra_info("socket")
        if sock is not None:
            try:
                sock.setsockopt(socket.IPPROTO_TCP, socket.TCP_NODELAY, 1)
                sock.setsockopt(socket.SOL_SOCKET, socket.SO_KEEPALIVE, 1)
            except OSError:
                pass
        print(f"[CONN] Client connected from {peer}")
        rc4_in = RC4Stream(self.rc4_key)
        rc4_out = RC4Stream(self.rc4_key)
        session = GameSession(self.reg, self.gd, self.save_dir, self.player_store)
        first_packet = True

        try:
            while True:
                timeout = FIRST_PACKET_TIMEOUT if first_packet else IDLE_TIMEOUT
                enc_len = await asyncio.wait_for(reader.readexactly(4), timeout=timeout)
                dec_len = rc4_in.update(enc_len)
                (total_len,) = struct.unpack("<I", dec_len)
                if total_len < 24 or total_len > MAX_PACKET_LEN:
                    print(f"[CONN] Invalid packet length {total_len} from {peer}, closing.")
                    break
                enc_rest = await asyncio.wait_for(reader.readexactly(total_len - 4), timeout=30.0)
                dec_rest = rc4_in.update(enc_rest)
                frame = dec_len + dec_rest
                first_packet = False

                cmd_id, cseq, sess_id, player_id, body = self.reg.unpack_request(frame)
                op_name = self.reg.id_to_name.get(cmd_id, "UNKNOWN")
                if cmd_id != 10000:  # Don't spam HeartBeat
                    print(f"[RECV] cmd={cmd_id} ({op_name}) cseq={cseq} len={len(body)}")

                try:
                    resp_id, result_code, resp_body, notices = session.dispatch(cmd_id, cseq, body)
                except Exception as exc:
                    print(f"[ERROR] Handler failed for cmd={cmd_id} ({op_name}): {exc}")
                    traceback.print_exc()
                    resp_id = cmd_id + 1
                    result_code = 0
                    resp_name = self.reg.id_to_name.get(resp_id)
                    resp_body = self.reg.encode_struct(resp_name, {}) if (resp_name and resp_name in self.reg.defs) else b"\x04\x00\x00\x00"
                    notices = []

                pkt = self.reg.pack_response(resp_id, cseq, result_code, resp_body)
                writer.write(rc4_out.update(pkt))
                for n_id, n_body in notices:
                    npkt = self.reg.pack_response(n_id, 0, 0, n_body)
                    writer.write(rc4_out.update(npkt))
                await writer.drain()

                if cmd_id != 10000:
                    print(f"[SEND] resp={resp_id} ({self.reg.id_to_name.get(resp_id, '?')}) res={result_code} len={len(resp_body)}")
        except asyncio.TimeoutError:
            print(f"[CONN] Timeout closing {peer}")
        except asyncio.IncompleteReadError:
            print(f"[CONN] Client disconnected: {peer}")
        except ConnectionResetError:
            print(f"[CONN] Connection reset: {peer}")
        except Exception as exc:
            print(f"[CONN] Error on {peer}: {exc}")
            traceback.print_exc()
        finally:
            if session.player:
                session.player.save()
            writer.close()
            try:
                await writer.wait_closed()
            except Exception:
                pass

    async def serve(self, host: str = HOST, port: int = PORT) -> None:
        server = await asyncio.start_server(self.handle_client, host, port)
        print(f"[READY] XCDS Server listening on {host}:{port}")
        sys.stdout.flush()
        async with server:
            await server.serve_forever()


def main() -> None:
    project_root = Path(__file__).resolve().parent.parent
    srv = XCDSServer(project_root)
    asyncio.run(srv.serve())


if __name__ == "__main__":
    main()
