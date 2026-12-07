"""Checks one rendered project: valid JSON, nothing left unrendered, the agent
files import each other, every MCP rule names a server the project runs, and
the context every session loads stays small."""

import json
import re
import sys
from pathlib import Path

# https://code.claude.com/docs/en/memory: "target under 200 lines per CLAUDE.md file".
BUDGET = 200

root = Path(sys.argv[1])
errors = []

settings = json.loads((root / ".claude/settings.json").read_text())
mcp = root / ".mcp.json"
servers = set(json.loads(mcp.read_text())["mcpServers"]) if mcp.exists() else set()

rules = [r for rules in settings["permissions"].values() for r in rules]
for rule in rules:
    m = re.match(r"mcp__([^_]+)__", rule)
    if m and m.group(1) not in servers:
        errors.append(f"rule {rule} names no server in .mcp.json")
if set(settings.get("enabledMcpjsonServers", [])) != servers:
    errors.append("enabledMcpjsonServers does not match .mcp.json")

for f in root.rglob("*"):
    if f.is_file() and f.suffix in {".md", ".json", ".yml"} and re.search(r"{{|{%", f.read_text()):
        errors.append(f"{f.relative_to(root)} has unrendered jinja")

if (root / "CLAUDE.md").read_text().strip() != "@AGENTS.md":
    errors.append("CLAUDE.md does not import AGENTS.md")
if "@./AGENTS.md" not in (root / "GEMINI.md").read_text().split():
    errors.append("GEMINI.md does not import AGENTS.md")

# Every session loads AGENTS.md and each rule without `paths:`. HTML comments cost nothing.
always = [root / "AGENTS.md"] + [
    r for r in (root / ".claude/rules").glob("*.md") if not r.read_text().startswith("---")
]
lines = sum(len(re.sub(r"<!--.*?-->", "", f.read_text(), flags=re.S).splitlines()) for f in always)
if lines > BUDGET:
    errors.append(f"always-loaded context is {lines} lines, over {BUDGET}")

for e in errors:
    print(f"{root.name}: {e}", file=sys.stderr)
sys.exit(1 if errors else 0)
