#!/usr/bin/env bash
set -euo pipefail

INSTANCE="${INSTANCE:-}"
if [[ -z "$INSTANCE" ]]; then
  echo "Usage: INSTANCE=<name> sudo bash uninstall.sh"; exit 2
fi

systemctl disable --now "nfs-monitor@${INSTANCE}.timer" || true
systemctl disable --now "nfs-monitor@${INSTANCE}.service" || true
rm -f "/etc/nfs-monitor/${INSTANCE}.env"
systemctl daemon-reload
echo "✅ Uninstalled instance ${INSTANCE}"
