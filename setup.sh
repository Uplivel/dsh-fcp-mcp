#!/bin/zsh
set -euo pipefail

ROOT="${0:A:h}"
FCP_MCP_VERSION="0.41.1"
MODE="${1:-all}"

if [[ "$MODE" != "--config-only" ]]; then
  if [[ ! -x "$ROOT/.venv/bin/fcp-mcp-server" ]]; then
    SRC=""
    for candidate in \
      "${FCP_PYTHON_SOURCE:-}" \
      "$HOME/.dsh/dsh-runtimes/dsh-primary-runtime/dependencies/python/bin/python3.12" \
      "$(command -v python3.12 2>/dev/null || true)" \
      "$(command -v python3 2>/dev/null || true)"; do
      if [[ -n "$candidate" && -x "$candidate" ]]; then SRC="$candidate"; break; fi
    done
    if [[ -z "$SRC" ]]; then
      echo "Python 3.10+ was not found. Install Python 3.12 (or set FCP_PYTHON_SOURCE), then rerun." >&2
      exit 1
    fi
    echo "Using Python source: $SRC"
    if [[ "$SRC" == *"/dsh-runtimes/"* ]]; then
      PYHOME="$(cd "$SRC/../.." && pwd)"
      rm -rf "$ROOT/.python-runtime"
      /usr/bin/ditto "$PYHOME" "$ROOT/.python-runtime"
      /usr/bin/codesign --force --deep --sign - "$ROOT/.python-runtime/bin/python3.12" >/dev/null 2>&1 || true
      "$ROOT/.python-runtime/bin/python3.12" -m venv "$ROOT/.venv"
    else
      "$SRC" -m venv "$ROOT/.venv"
    fi
    PIP_INDEX="${FCP_PIP_INDEX:-https://pypi.org/simple}"
    "$ROOT/.venv/bin/python" -m pip install --disable-pip-version-check --no-input -i "$PIP_INDEX" "fcp-mcp-server==$FCP_MCP_VERSION"
  fi
  mkdir -p "$ROOT/bin"
  for tool in ffmpeg ffprobe; do
    if [[ ! -x "$ROOT/bin/$tool" ]]; then
      SYS="$(command -v "$tool" 2>/dev/null || true)"
      if [[ -n "$SYS" ]]; then ln -s "$SYS" "$ROOT/bin/$tool"; else echo "Optional tool not found: $tool (install with: brew install ffmpeg)"; fi
    fi
  done
fi

mkdir -p "$ROOT/exports" "$ROOT/cache" "$ROOT/journal" "$ROOT/generated"
CONFIG_PY="$ROOT/.venv/bin/python"
[[ -x "$CONFIG_PY" ]] || CONFIG_PY="$(command -v python3)"
"$CONFIG_PY" - "$ROOT" <<'PY'
import pathlib, sys
root = pathlib.Path(sys.argv[1]).resolve()
template = (root / "cordis.patch.yml.template").read_text(encoding="utf-8")
values = {
    "{{ROOT}}": str(root),
    "{{HOME}}": str(pathlib.Path.home()),
    "{{PROJECTS_DIR}}": str(root.parent),
}
for key, value in values.items():
    template = template.replace(key, value)
(root / "cordis.patch.yml").write_text(template, encoding="utf-8")
print("Wrote", root / "cordis.patch.yml")
PY

echo "FCP MCP plugin is ready."
echo "Install this directory as a local plugin in DSH (Plugins > Add plugin), then open Plugins > Connectors > Custom MCP servers."
