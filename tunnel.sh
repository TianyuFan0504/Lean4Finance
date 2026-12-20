#!/usr/bin/env bash
set -euo pipefail
# Run on the Mac. Keep this process running while the server needs downloads.
# Authentication uses SSH's normal keys/password prompt; no password is stored.
local_port=${LEAN_LOCAL_PROXY_PORT:-1082}
remote_port=${LEAN_REMOTE_PROXY_PORT:-18765}
if [[ -f "$HOME/.config/finlean/ssh_config" ]]; then
  set -- -F "$HOME/.config/finlean/ssh_config"
else
  set --
fi
exec ssh "$@" -N -T \
  -o StrictHostKeyChecking=yes \
  -o ExitOnForwardFailure=yes \
  -o ServerAliveInterval=30 \
  -o ServerAliveCountMax=3 \
  -R "127.0.0.1:${remote_port}:127.0.0.1:${local_port}" \
  "${FINLEAN_SSH_HOST:-finlean-nas}"
