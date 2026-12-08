#!/usr/bin/env bash
# Removes the systemd user units and the build folder. Switch T3 Code back first:
# View → Restore Bundled Frontend.
set -euo pipefail
UNITS=${XDG_CONFIG_HOME:-$HOME/.config}/systemd/user
STATE=${QUIET_DETAILS_HOME:-${XDG_DATA_HOME:-$HOME/.local/share}/quiet-details}
systemctl --user disable --now quiet-details.path quiet-details.timer 2>/dev/null || true
rm -f "$UNITS"/quiet-details.{service,path,timer}
systemctl --user daemon-reload
rm -rf "$STATE"
echo "Removed. If T3 Code still points at the custom frontend, use View → Restore Bundled Frontend."
