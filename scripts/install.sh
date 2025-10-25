#!/usr/bin/env bash
set -euo pipefail

INSTANCE="${INSTANCE:-}"
if [[ -z "${INSTANCE}" ]]; then
  echo "ERROR: INSTANCE is required (e.g., INSTANCE=media-nfs)"; exit 2
fi

REPO_BASE="${REPO_BASE:-https://raw.githubusercontent.com/zacs/nfs-ha-monitor/main}"
BIN_URL="${REPO_BASE}/bin/nfs_monitor.sh"
SVC_URL="${REPO_BASE}/systemd/nfs-monitor@.service"
TMR_URL="${REPO_BASE}/systemd/nfs-monitor@.timer"

if ! pidof systemd >/dev/null 2>&1; then
  echo "ERROR: systemd not detected."; exit 3
fi

if ! command -v jq >/dev/null 2>&1; then
  if command -v apt-get >/dev/null 2>&1; then apt-get update -y && apt-get install -y jq curl; fi
fi

install -d /usr/local/bin
curl -fsSL "$BIN_URL" -o /usr/local/bin/nfs_monitor.sh
chmod +x /usr/local/bin/nfs_monitor.sh

curl -fsSL "$SVC_URL" -o /etc/systemd/system/nfs-monitor@.service
curl -fsSL "$TMR_URL" -o /etc/systemd/system/nfs-monitor@.timer

install -d /etc/nfs-monitor
ENV_FILE="/etc/nfs-monitor/${INSTANCE}.env"

: "${HA_URL:?HA_URL required}"
: "${HA_TOKEN:?HA_TOKEN required}"
: "${ENTITY_ID:?ENTITY_ID required}"
: "${MOUNTPOINT:?MOUNTPOINT required}"

cat > "$ENV_FILE" <<EOF
HA_URL="${HA_URL}"
HA_TOKEN="${HA_TOKEN}"
ENTITY_ID="${ENTITY_ID}"
MOUNTPOINT="${MOUNTPOINT}"
TEST_PATH="${TEST_PATH:-$MOUNTPOINT}"
PROBE_TIMEOUT=${PROBE_TIMEOUT:-5}
HEARTBEAT_SECS=${HEARTBEAT_SECS:-300}
CURL_INSECURE=${CURL_INSECURE:-false}
EOF
chmod 600 "$ENV_FILE"

systemctl daemon-reload
systemctl enable --now "nfs-monitor@${INSTANCE}.timer"

echo "✅ Installed nfs-monitor instance '${INSTANCE}'"
