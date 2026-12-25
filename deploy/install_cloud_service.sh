#!/usr/bin/env bash
set -euo pipefail

APP_DIR="/opt/xcds-server"
SERVICE_FILE="/etc/systemd/system/xcds-server.service"

echo "[1/4] Checking Python 3..."
PYTHON_BIN="$(command -v python3)"
"$PYTHON_BIN" --version

echo "[2/4] Setting ownership on $APP_DIR ..."
mkdir -p "$APP_DIR/server/saves"
RUN_USER="${SUDO_USER:-$(whoami)}"
chown -R "$RUN_USER:$RUN_USER" "$APP_DIR"

echo "[3/4] Installing systemd service xcds-server.service ..."
cat > "$SERVICE_FILE" <<EOF
[Unit]
Description=XCDS (Stardust Crusaders) Private Game Server
After=network-online.target
Wants=network-online.target

[Service]
Type=simple
User=$RUN_USER
WorkingDirectory=$APP_DIR
Environment=PYTHONUNBUFFERED=1
Environment=XCDS_HOST=0.0.0.0
Environment=XCDS_PORT=9000
ExecStart=$PYTHON_BIN -u -m server.main
Restart=always
RestartSec=3
LimitNOFILE=65535

[Install]
WantedBy=multi-user.target
EOF

systemctl daemon-reload
systemctl enable xcds-server.service
systemctl restart xcds-server.service

echo "[4/4] Opening UFW port 9000/tcp if UFW is active ..."
if command -v ufw >/dev/null 2>&1; then
    if ufw status | grep -qi "Status: active"; then
        ufw allow 9000/tcp
    fi
fi

sleep 2
systemctl --no-pager --full status xcds-server.service | head -n 25
ss -tlnp | grep ':9000' || true
echo "[DONE] xcds-server is running on TCP 9000!"
