#!/usr/bin/env bash
# Install Ollama for the current user (no sudo) and pull a small coding model.
# Linux x86_64 with systemd only.
set -euo pipefail

OLLAMA_VERSION="v0.40.25"
OLLAMA_SHA256="48dae470e2cf4a5d42d36dcf8a9364facef4bd277bf2a7a5e7518a9991d4ef99"
MODEL="${MODEL:-mimo-v2.6:latest}"
CONTEXT_LENGTH="${CONTEXT_LENGTH:-65536}"

INSTALL_DIR="$HOME/.local/ollama"
BIN_DIR="$HOME/.local/bin"
UNIT_FILE="$HOME/.config/systemd/user/ollama.service"
API_URL="http://127.0.0.1:11434/api/version"

die() { echo "error: $*" >&2; exit 1; }

[ "$(uname -s)-$(uname -m)" = "Linux-x86_64" ] || die "this script supports Linux x86_64 only"
for cmd in curl tar zstd sha256sum systemctl; do
  command -v "$cmd" >/dev/null || die "missing command: $cmd"
done

install_ollama() {
  local tmp
  tmp="$(mktemp -d)"
  trap 'rm -rf "$tmp"' RETURN
  curl -fL -o "$tmp/ollama.tar.zst" \
    "https://github.com/ollama/ollama/releases/download/$OLLAMA_VERSION/ollama-linux-amd64.tar.zst"
  echo "$OLLAMA_SHA256  $tmp/ollama.tar.zst" | sha256sum -c -
  mkdir -p "$INSTALL_DIR" "$BIN_DIR"
  tar --zstd -xf "$tmp/ollama.tar.zst" -C "$INSTALL_DIR"
  ln -sfn "$INSTALL_DIR/bin/ollama" "$BIN_DIR/ollama"
}

write_service() {
  mkdir -p "$(dirname "$UNIT_FILE")"
  cat >"$UNIT_FILE" <<EOF
[Unit]
Description=Ollama (user)

[Service]
ExecStart=$INSTALL_DIR/bin/ollama serve
Environment=OLLAMA_CONTEXT_LENGTH=$CONTEXT_LENGTH
Environment=OLLAMA_KEEP_ALIVE=30m
Restart=on-failure

[Install]
WantedBy=default.target
EOF
  systemctl --user daemon-reload
  systemctl --user enable ollama
  systemctl --user restart ollama
}

wait_for_server() {
  for _ in $(seq 1 30); do
    curl -fsS "$API_URL" >/dev/null 2>&1 && return 0
    sleep 1
  done
  die "Ollama did not start. Check: journalctl --user -u ollama"
}

# An Ollama installed some other way is left alone.
if command -v ollama >/dev/null && [ ! -x "$INSTALL_DIR/bin/ollama" ]; then
  echo "Using the existing Ollama. Set its context length to $CONTEXT_LENGTH yourself."
  OLLAMA_BIN="$(command -v ollama)"
else
  [ -x "$INSTALL_DIR/bin/ollama" ] || install_ollama
  write_service
  OLLAMA_BIN="$INSTALL_DIR/bin/ollama"
fi

wait_for_server
"$OLLAMA_BIN" pull "$MODEL"

if command -v opencode >/dev/null || [ -x "$HOME/.opencode/bin/opencode" ]; then
  echo "Done. Run 'opencode' from this folder."
else
  echo "Done. Now install opencode (https://opencode.ai/docs), then run it from this folder."
fi
