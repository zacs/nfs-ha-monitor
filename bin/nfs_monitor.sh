#!/usr/bin/env bash
set -euo pipefail

: "${HA_URL:?missing HA_URL}"
: "${HA_TOKEN:?missing HA_TOKEN}"
: "${ENTITY_ID:?missing ENTITY_ID}"
: "${MOUNTPOINT:?missing MOUNTPOINT}"

TEST_PATH="${TEST_PATH:-$MOUNTPOINT}"
PROBE_TIMEOUT="${PROBE_TIMEOUT:-5}"
HEARTBEAT_SECS="${HEARTBEAT_SECS:-300}"
STATE_DIR="${STATE_DIR:-/var/lib/nfs_monitor}"
CURL_INSECURE="${CURL_INSECURE:-false}"

mkdir -p "$STATE_DIR"
STATE_FILE="${STATE_DIR}/${ENTITY_ID}.state"

curl_common=(-sS -X POST -H "Authorization: Bearer ${HA_TOKEN}" -H "Content-Type: application/json")
if [[ "$CURL_INSECURE" == "true" ]]; then curl_common+=(--insecure); fi

ha_post_state () {
  local state="$1" reason="$2"
  local payload
  payload=$(jq -nc     --arg st "$state"     --arg reason "$reason"     --arg mp "$MOUNTPOINT"     --arg tp "$TEST_PATH"     --arg tstamp "$(date --iso-8601=seconds)"     '{state: $st, attributes: {friendly_name: "NFS Connection", device_class: "connectivity", mountpoint: $mp, test_path: $tp, last_checked: $tstamp, failure_reason: $reason}}')
  curl "${curl_common[@]}" -d "$payload" "${HA_URL}/api/states/${ENTITY_ID}" >/dev/null
}

publish_with_heartbeat () {
  local new="$1" reason="$2" now old="unknown" last_ts=0
  now=$(date +%s)
  if [[ -f "$STATE_FILE" ]]; then
    read -r old last_ts < "$STATE_FILE" || true
  fi
  local diff=$(( now - last_ts ))
  if [[ "$new" != "$old" || $diff -ge $HEARTBEAT_SECS ]]; then
    echo "$new $now" > "$STATE_FILE"
    ha_post_state "$new" "$reason"
  fi
}

if ! grep -E "^[^ ]+ ${MOUNTPOINT}[[:space:]]+nfs" /proc/mounts >/dev/null 2>&1; then
  publish_with_heartbeat "off" "mountpoint_not_nfs_or_not_mounted"
  exit 0
fi

if ! timeout "${PROBE_TIMEOUT}" stat -t "${TEST_PATH}" >/dev/null 2>&1; then
  if ! timeout "${PROBE_TIMEOUT}" ls -dl "${TEST_PATH}" >/dev/null 2>&1; then
    publish_with_heartbeat "off" "io_timeout_or_stale_nfs_handle"
    exit 0
  fi
fi

publish_with_heartbeat "on" "ok"
