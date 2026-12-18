#!/bin/sh
set -eu

runtime="${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"
mkdir -p "$runtime/podman" 2>/dev/null || runtime="$HOME/.run"
sock="$runtime/podman/podman.sock"
log="$runtime/podman/podman.log"
export XDG_RUNTIME_DIR="$runtime"
export DOCKER_HOST="unix://$sock"

mkdir -p "$runtime/podman" \
  "${XDG_CONFIG_HOME:-$HOME/.config}/containers" \
  "${XDG_DATA_HOME:-$HOME/.local/share}/containers"
chmod 700 "$runtime" "$runtime/podman"

ping() { curl -sf --max-time 1 --unix-socket "$sock" http://d/_ping >/dev/null 2>&1; }

if ! ping; then
  rm -f "$sock"
  podman system service --time=0 "unix://$sock" >"$log" 2>&1 &
  pid=$!
  for _ in $(seq 1 40); do
    ping && break
    kill -0 "$pid" 2>/dev/null || break
    sleep 0.25
  done
  if ! ping; then
    cat "$log" >&2
    exit 1
  fi
fi

[ "$#" -eq 0 ] && set -- sleep infinity
exec "$@"
