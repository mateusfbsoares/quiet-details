#!/usr/bin/env bash
# Linux: installs systemd user units that rebuild the patched frontend after every
# T3 Code update, and runs the first build. Nothing is installed system-wide.
set -euo pipefail
ROOT=$(cd "$(dirname "$(readlink -f "$0")")" && pwd)
UNITS=${XDG_CONFIG_HOME:-$HOME/.config}/systemd/user
STATE=${QUIET_DETAILS_HOME:-${XDG_DATA_HOME:-$HOME/.local/share}/quiet-details}

command -v systemctl >/dev/null || { echo "systemd not found. Run bin/quiet-details-update by hand after each update instead (see README)."; exit 1; }
command -v node >/dev/null || { echo "node not found on PATH."; exit 1; }
command -v pnpm >/dev/null || command -v corepack >/dev/null || { echo "pnpm (or corepack) not found on PATH."; exit 1; }

# systemd user services do not get your shell PATH, so record where node and pnpm live
# on this machine. This stays in your local unit file only.
path_dirs=$(for t in node pnpm corepack git rsync; do
  command -v "$t" >/dev/null && dirname "$(readlink -f "$(command -v "$t")")" && dirname "$(command -v "$t")"
done | awk '!seen[$0]++' | paste -sd: -)

mkdir -p "$UNITS"
sed -e "s|@BIN@|$ROOT/bin/quiet-details-update|" -e "s|@PATH@|$path_dirs:/usr/local/bin:/usr/bin:/bin|" \
  "$ROOT/systemd/quiet-details.service" >"$UNITS/quiet-details.service"
cp "$ROOT/systemd/quiet-details.path" "$ROOT/systemd/quiet-details.timer" "$UNITS/"
systemctl --user daemon-reload
systemctl --user enable --now quiet-details.path quiet-details.timer
echo "First build (about a minute)..."
systemctl --user start quiet-details.service || true
cat "$STATE/status"
cat <<EOF

Last step, once: in T3 Code choose View → Use Custom Frontend… and pick this folder:
  $STATE/frontend
(The menu bar is hidden: press Alt to show it. If it does not appear, run
  systemd-run --user --collect $ROOT/bin/quiet-details-activate
then quit T3 Code; it sets the folder and reopens the app.)
EOF
