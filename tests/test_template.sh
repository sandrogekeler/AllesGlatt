#!/usr/bin/env bash
# Renders the template for each kind of project and checks the output, then
# simulates a template update over a locally edited project and checks that a
# locked file conflicts and a seeded file is left alone.
#
# Needs: copier, python3, git. Run from the repo root: tests/test_template.sh
set -euo pipefail

ROOT=$(cd "$(dirname "$0")/.." && pwd)
WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT
export GIT_AUTHOR_NAME=test GIT_AUTHOR_EMAIL=test@example.com
export GIT_COMMITTER_NAME=test GIT_COMMITTER_EMAIL=test@example.com

fail() { echo "FAIL: $*" >&2; exit 1; }

# Copier renders what is committed, so test a clone that can be tagged freely.
git clone -q "$ROOT" "$WORK/tpl"
git -C "$WORK/tpl" checkout -q "$(git -C "$ROOT" rev-parse HEAD)"
if ! git -C "$ROOT" diff --quiet HEAD -- . ; then
  echo "note: uncommitted changes in $ROOT are not tested (copier renders from git)"
fi
git -C "$WORK/tpl" tag -f v0.0.1 >/dev/null

render() { # name, extra -d args...
  local name=$1; shift
  copier copy -q --trust --defaults --vcs-ref v0.0.1 -d owner=Tester -d project_name="Test $name" "$@" "$WORK/tpl" "$WORK/out/$name" >/dev/null
}

check_project() { # dir
  local d=$1
  python3 "$ROOT/tests/check_project.py" "$d" || fail "$d"
}

echo "== prism, every app, reMarkable"
render prism -d 'apps=[houdini, maya, blender, resolve, comfyui]' -d remarkable_path=/Work/Projects/MyProject -d storage_path=E:/Projects/MyProject
check_project "$WORK/out/prism"
for s in houdini blender comfyui remarkable; do grep -q "\"$s\":" "$WORK/out/prism/.mcp.json" || fail "no $s server"; done
for d in scenes cache render; do [ ! -e "$WORK/out/prism/$d" ] || fail "prism project has $d/"; done
grep -q 'Prism finds files' "$WORK/out/prism/.claude/rules/working.md" || fail "prism rules missing"
grep -q "E:/Projects/MyProject" "$WORK/out/prism/AGENTS.md" || fail "storage path missing"
grep -q "Tester.s yes" "$WORK/out/prism/.claude/rules/working.md" || fail "owner name missing"
for r in scripting comfyui notes; do
  head -1 "$WORK/out/prism/.claude/rules/$r.md" | grep -q "^---$" || fail "$r rule is not path-scoped"
done
grep -q 'rules/comfyui.md' "$WORK/out/prism/.claude/rules/working.md" || fail "no pointer to comfyui.md"
grep -q '02_Designs' "$WORK/out/prism/.claude/rules/comfyui.md" || fail "comfyui rule lacks Prism folders"
for r in 'Bash(git push *)' 'Bash(gh *)' 'mcp__claude_ai_*' DISABLE_FEEDBACK_COMMAND; do
  grep -qF "\"$r\"" "$WORK/out/prism/.claude/settings.json" || fail "settings lack $r"
done
echo "ok  prism"

echo "== plain folders, no MCP"
render plain -d pipeline=none -d 'apps=[maya, resolve]' -d remarkable_path=
check_project "$WORK/out/plain"
[ ! -e "$WORK/out/plain/.mcp.json" ] || fail "plain has .mcp.json"
for d in ref assets scenes scripts cache render export; do [ -d "$WORK/out/plain/$d" ] || fail "plain has no $d/"; done
if grep -q 'Prism' "$WORK/out/plain/.claude/rules/working.md"; then fail "plain names Prism"; fi
if grep -q '"mcp__[a-z]*__' "$WORK/out/plain/.claude/settings.json"; then fail "plain has MCP server rules"; fi
echo "ok  plain"

echo "== houdini alone"
render houdini -d 'apps=[houdini]' -d remarkable_path= -d houdini_licence=commercial
check_project "$WORK/out/houdini"
if grep -q 'blender\|comfyui\|remarkable' "$WORK/out/houdini/.mcp.json"; then fail "houdini project has other servers"; fi
[ ! -e "$WORK/out/houdini/.claude/rules/comfyui.md" ] || fail "houdini project has the comfyui rule"
if grep -q 'ComfyUI' "$WORK/out/houdini/.claude/rules/working.md"; then fail "houdini rules name ComfyUI"; fi
grep -q "Houdini FX or Core" "$WORK/out/houdini/AGENTS.md" || fail "licence not rendered"
echo "ok  houdini"

echo "== allowlist .gitignore tracks text only"
P="$WORK/out/plain"
mkdir -p "$P/scenes/maya" "$P/00_Pipeline" "$P/a/Scenefiles"
touch "$P/scenes/maya/x_v0001.ma" "$P/cache/x.bgeo.sc" "$P/render/x.1001.exr" "$P/scripts/tool.py" \
  "$P/a/Scenefiles/x_v0001versioninfo.json" "$P/.claude/settings.local.json" "$P/00_Pipeline/pipeline.json"
git -C "$P" init -q && git -C "$P" add -A
tracked=$(git -C "$P" ls-files)
for f in scripts/tool.py a/Scenefiles/x_v0001versioninfo.json 00_Pipeline/pipeline.json notes/LOG.md AGENTS.md .copier-answers.yml .claude/settings.json; do
  grep -qx "$f" <<<"$tracked" || fail "$f is not tracked"
done
for f in scenes/maya/x_v0001.ma cache/x.bgeo.sc render/x.1001.exr .claude/settings.local.json; do
  if grep -qx "$f" <<<"$tracked"; then fail "$f is tracked"; fi
done
echo "ok  gitignore"

echo "== the log check speaks up only over the limit"
P="$WORK/out/prism"
check=$(python3 -c 'import json, sys; print(json.load(open(sys.argv[1]))["hooks"]["SessionStart"][0]["hooks"][0]["command"])' "$P/.claude/settings.json")
log_check() { CLAUDE_PROJECT_DIR="$1" sh -c "$check"; }
[ -z "$(log_check "$P")" ] || fail "log check complains about a fresh log"
[ -z "$(log_check "$WORK/nowhere")" ] || fail "log check complains without a log"
mkdir -p "$WORK/a project/notes"
head -c 12001 /dev/zero | tr '\0' x > "$WORK/a project/notes/LOG.md"
log_check "$WORK/a project" | grep -q 'over its 12 KB limit' || fail "log check misses a long log"
echo "ok  log check"

echo "== pins agree with the setup docs"
pin=$(grep -o 'mcp-for-blender==[0-9.]*' "$WORK/out/prism/.mcp.json")
grep -q "$pin" "$ROOT/docs/machine-setup.md" || fail "docs do not install $pin"
pin=$(grep -o 'fxhoudinimcp==[0-9.]*' "$WORK/out/prism/.mcp.json")
grep -q "$pin" "$ROOT/docs/machine-setup.md" || fail "docs do not install $pin"
pin=$(grep -o 'comfy-mcp==[0-9.]*' "$WORK/out/prism/.mcp.json")
grep -q "comfy-mcp ${pin##*==}" "$ROOT/docs/machine-setup.md" || fail "docs do not name $pin"
image=$(grep -o 'localhost/remarkable-mcp:[0-9.]*' "$WORK/out/prism/.mcp.json")
grep -q "ARG REMARKABLE_MCP_VERSION=${image##*:}$" "$ROOT/containers/remarkable-mcp/Containerfile" || fail "Containerfile does not build $image"
echo "ok  pins"

echo "== update: locked conflicts, seeded untouched"
P="$WORK/out/prism"
git -C "$P" init -q && git -C "$P" add -A && git -C "$P" commit -qm init
sed -i 's/^- Run code in small steps.*/- Local edit./' "$P/.claude/rules/working.md"
echo "local note" >> "$P/AGENTS.md"
git -C "$P" commit -qam local
sed -i 's/^- Run code in small steps.*/- Template edit./' "$WORK/tpl/template/.claude/rules/working.md.jinja"
echo "template-only line" >> "$WORK/tpl/template/AGENTS.md.jinja"
git -C "$WORK/tpl" commit -qam "test change" && git -C "$WORK/tpl" tag v0.0.2
(cd "$P" && copier update -q --skip-answered --defaults --vcs-ref v0.0.2 >/dev/null 2>&1) || true
grep -q '^<<<<<<< before updating$' "$P/.claude/rules/working.md" || fail "locked edit did not conflict"
grep -q 'local note' "$P/AGENTS.md" || fail "seeded file lost its local edit"
if grep -q 'template-only line' "$P/AGENTS.md"; then fail "seeded file was updated"; fi
grep -q '_commit: v0.0.2' "$P/.copier-answers.yml" || fail "answers not bumped"
echo "ok  update"

echo "all template tests passed"
