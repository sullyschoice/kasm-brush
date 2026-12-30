#!/usr/bin/env bash
# Claude Code in a terminal, in ~/Splatting. Leaves a shell open when Claude exits.
mkdir -p "$HOME/Splatting"
cp -r --update=none /opt/splat/project/. "$HOME/Splatting/"

# LichtFeld Studio has its own MCP server while it's open. An existing choice (persistent profiles) is kept.
CONFIG=$HOME/.claude.json
[ -s "$CONFIG" ] || (umask 077; echo '{}' > "$CONFIG")
if MERGED=$(jq '.mcpServers = ({"lichtfeld": {"type": "http", "url": "http://127.0.0.1:45677/mcp"}}
        + (.mcpServers // {}))' "$CONFIG"); then
    printf '%s\n' "$MERGED" > "$CONFIG"
fi
exec xfce4-terminal --title="Claude Code" --working-directory="$HOME/Splatting" -x bash -c 'claude; exec bash'
