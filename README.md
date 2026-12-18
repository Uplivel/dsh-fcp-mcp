# DSH Final Cut Pro MCP bridge

A local DeepSeek Harness (DSH) plugin that connects Final Cut Pro Creator Studio / Final Cut Pro to an agent through the Model Context Protocol. It registers as a managed MCP server row, so it appears under **Plugins → Connectors → Custom MCP servers** with server name `fcp`.

## Features

- 15 grouped tools / 111 operations via [`fcp-mcp-server`](https://github.com/DareDev256/fcp-mcp-server): inspect, diagnose, edit, mark, generate, deliver, preview, view, scenes, organize, find, transcript, watch, index, and gen.
- Read open Final Cut libraries, events, and projects through Final Cut’s scripting dictionary.
- Generate, validate, and modify FCPXML timelines; preview rendered proxies and frames inline.
- Import finished timelines into Final Cut through the official Open Document event and verify the project actually landed.
- Native DeepSeek Harness bundle metadata, Chinese/English locale strings, and an original icon.

## Requirements

- macOS with Final Cut Pro Creator Studio or Final Cut Pro installed (tested with Final Cut Pro Creator Studio 12.3).
- DeepSeek Harness 0.3.0-rc.4 or a compatible version with MCP manager and custom MCP servers support.
- Python 3.10+ for setup. If DSH’s bundled Python is found at `~/.dsh/dsh-runtimes/dsh-primary-runtime/dependencies/python`, setup reuses a local copy and ad-hoc signs it to avoid hardened-runtime library validation conflicts.
- Optional but recommended: `ffmpeg` and `ffprobe` on `PATH` for proxy rendering, frame/sheet previews, media clock reading, silence detection, scene detection, and footage duration lookup. Without them, the core FCPXML and library tools still work and the affected actions report what is missing.

## Install

```bash
git clone https://github.com/Uplivel/dsh-fcp-mcp.git
cd dsh-fcp-mcp
./setup.sh
```

`setup.sh` does three things:

1. Creates an isolated `.venv` and installs `fcp-mcp-server==0.41.1` from PyPI.
2. Links `ffmpeg` / `ffprobe` into `./bin` when found on `PATH` (or keeps binaries already present there).
3. Generates `cordis.patch.yml` with this checkout’s absolute paths. The generated file and local runtimes are git-ignored.

In DeepSeek Harness, open **Plugins → Add plugin**, choose this directory, and enable it. The managed server row appears under **Plugins → Connectors → Custom MCP servers** as `fcp`. If you change the plugin files later, reload the row from the plugin manager.

For an existing DSH installation where this checkout is already linked, run `./setup.sh` after cloning so the generated configuration points at the checkout. The DSH plugin is a local link; no copy is made.

## Using it

Ask naturally, for example:

- “Show me the Final Cut libraries currently open.”
- “Inspect this FCPXML for gaps, flash frames, duplicate clips, and missing media.”
- “Add a marker at every cut, render a preview, then push the cut into Final Cut.”
- “Build a 4-second 1080p timeline from these media ranges and import it.”
- “Export this timeline to DaVinci Resolve XML or CSV.”

MCP tools are exposed as `mcp__fcp__*` with the shape `{ "action": "...", "args": {...} }`.

## Files

| File | Purpose |
|---|---|
| `cordis.patch.yml.template` | Portable DSH MCP manager server-row template |
| `setup.sh` | Installs the Python server, optional media tools, and renders the local config |
| `package.json` / `locale/*.json` / `icon.svg` | DSH bundle manifest and display metadata |
| `README.md` | This guide |

## How it works and limits

- The plugin does not modify the signed Final Cut application bundle.
- Live library listing uses AppleScript; timeline edits are performed as FCPXML and imported with the Open Document event. Final Cut’s XML export remains a manual menu action (`File → Export XML…`) so the `watch` group can pick it up.
- The server runs locally over stdio and is started by DSH. `FCP_MCP_AUTOPUSH=0` by default; generated edits are only imported when `push_to_fcp` is called.
- Generative fill requires provider API keys and an explicit quote/confirmation; it is off unless configured.
- Tested on macOS with Final Cut Pro Creator Studio 12.3 and DSH desktop 0.3.0-rc.4: FCPXML generation, validation, marker editing, rendered proxy/frame preview, push into a live library, catalog readback, and cleanup.

## Upstream

The FCPXML/MCP engine is the third-party [`fcp-mcp-server`](https://github.com/DareDev256/fcp-mcp-server) project pinned at `0.41.1`. This repository contains only the DSH packaging, runtime setup, and configuration layer.
