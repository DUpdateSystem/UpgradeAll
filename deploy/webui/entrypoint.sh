#!/bin/sh
set -eu
exec /opt/upgradeall/upgradeall-webui \
  --data-dir "${UPA_WEBUI_DATA_DIR:-/data}" \
  --bind "${UPA_WEBUI_BIND:-0.0.0.0}" \
  --web-dir /opt/upgradeall/web \
  --no-open \
  "$@"
