# nfs-ha-monitor

Tiny NFS connectivity monitor that **pushes** a Home Assistant `binary_sensor` via REST.

## Features
- Detects mount presence and I/O responsiveness (timeouts catch stale NFS).
- Heartbeat every `HEARTBEAT_SECS` (default 300s) even if state unchanged.
- Systemd templated units support **multiple monitors per host** (instances).

## Quick install

```bash
sudo env INSTANCE="media-nfs" \
HA_URL="http://homeassistant.local:8123" \
HA_TOKEN="YOUR_LONG_LIVED_TOKEN" \
ENTITY_ID="binary_sensor.nfs_online" \
MOUNTPOINT="/mnt/media_nfs" \
bash -c "$(curl -fsSL https://raw.githubusercontent.com/zacs/nfs-ha-monitor/main/scripts/install.sh)"
```

> Optional: `TEST_PATH`, `PROBE_TIMEOUT` (default 5), `HEARTBEAT_SECS` (default 300), `CURL_INSECURE=true`

```
TEST_PATH="/mnt/media_nfs"
PROBE_TIMEOUT=5
HEARTBEAT_SECS=300
CURL_INSECURE=false
```

## Multiple mounts

```bash
INSTANCE=photos-nfs ENTITY_ID="binary_sensor.photos_nfs_online" MOUNTPOINT="/mnt/photos" \
HA_URL="http://homeassistant.local:8123" HA_TOKEN="REDACTED" \
curl -fsSL https://raw.githubusercontent.com/zacs/nfs-ha-monitor/main/scripts/install.sh | sudo bash
```

## Uninstall

```bash
curl -fsSL https://raw.githubusercontent.com/zacs/nfs-ha-monitor/main/scripts/uninstall.sh | sudo INSTANCE=media-nfs bash
```
