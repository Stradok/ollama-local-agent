# Local coding agent: Ollama + opencode

Run a coding agent on your own machine, with no GPU and no API key.

| Part  | Choice |
|-------|--------|
| Runtime | Ollama, installed under `~/.local` (no sudo) |
| Model | `mimo-v2.6` (9B, 6.6 GB download) |
| Agent | [opencode](https://opencode.ai) |

## Requirements

- Linux x86_64 with systemd
- `curl`, `tar`, `zstd`
- About 16 GB of RAM or more (chosen for a 32 GB laptop; 16 GB is untested)
- About 15 GB of free disk

CPU-only inference is slow compared with cloud agents. On an i7-1185G7 laptop with
30 GB of RAM, a first request to read a one-line file took about 7 minutes, including
one automatic retry after a timeout.

## Install

```bash
./setup.sh
```

Then install opencode if you do not have it (see its docs), and start it here:

```bash
cd /path/to/this/folder
opencode
```

`opencode.json` in this folder selects the local model. To use it everywhere,
copy it to `~/.config/opencode/opencode.json` (do not overwrite one you already have).

To try another model: `MODEL=<name> ./setup.sh`, then edit `opencode.json`.

## Copy and paste

| Action | How |
|--------|-----|
| Copy | Select text with the mouse (copies on release) |
| Paste into the prompt | `Ctrl+Shift+V`, or `Ctrl+V` |

On Wayland, install `wl-clipboard`; on X11, `xclip`.

## MCP servers, skills, plugins

```bash
opencode mcp add context7 --url https://mcp.context7.com/mcp
opencode mcp list
```

- **Skills:** read from `.opencode/skills/`, `.claude/skills/` and `~/.claude/skills/`.
- **Plugins:** list them under `"plugins"` in `opencode.json`. opencode plugins
  are not the same as Claude Code plugins.

Each MCP server and skill adds to the prompt, which makes a CPU model slower.
Add only what you use. Never commit API keys; use `{env:NAME}` in the config.

## Manage

```bash
systemctl --user status ollama
journalctl --user -u ollama -f
ollama list
```

## Uninstall

```bash
systemctl --user disable --now ollama
rm -rf ~/.local/ollama ~/.local/bin/ollama ~/.config/systemd/user/ollama.service
rm -rf ~/.ollama   # deletes downloaded models
```
