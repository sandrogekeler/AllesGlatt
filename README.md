# AllesGlatt

The base Sandro's local 3D and VFX project folders are set up from and kept in
step with. It gives each project the agent layer: what agents may do in
Houdini, Maya, Blender, DaVinci Resolve and ComfyUI, which MCP servers they
reach, and git for the project's text files. It is a [Copier](https://copier.readthedocs.io)
template. It is the 3D sibling of
[AllesSandro](https://github.com/sandrogekeler/AllesSandro), which sets up code
repos.

A project stays a local folder: no GitHub repo, no CI. Where
[Prism Pipeline](https://prism-pipeline.com) runs the project, Prism owns the
folders, names and versions, and the template adds only the agent layer.

## What a project gets

| File | Tier | What it does |
|---|---|---|
| `.claude/settings.json` | Locked | Asks before deletes, moves, uploads, connector calls, code run inside an app, renders and cooks. Blocks reading scene files as text, the paid tools, git remotes and `gh`. Tells the agent when `notes/LOG.md` is over its limit. |
| `.mcp.json` | Locked | The Houdini, Blender, ComfyUI and reMarkable MCP servers, at pinned versions |
| `.claude/rules/working.md` | Locked | How an agent works in a 3D app: version up, never overwrite, renders only after a yes |
| `.claude/rules/writing.md`, `simplicity.md` | Locked | AllesSandro's copies, unchanged |
| `.claude/rules/scripting.md` | Locked | Scripts and tools in the apps; loads with a script, and `working.md` points to it |
| `.claude/rules/comfyui.md` | Locked | With ComfyUI: where workflows, models and outputs go, seeds, model licences, texture maps |
| `.claude/rules/notes.md` | Locked | Keeps `notes/LOG.md` short and moves its older lines to an archive, unchanged; loads with a file in `notes/` |
| `.claude/rules/template-files.md` | Locked | Which files are locked, and how to update |
| `AGENTS.md`, `CLAUDE.md`, `GEMINI.md` | Seeded | The project's own agent file, and the two that import it |
| `.gitignore` | Seeded | An allowlist: git tracks text only |
| `notes/LOG.md`, `notes/ASSETS.md` | Seeded | What still applies and one line per agent session; the source and licence of every downloaded asset |
| `ref/`, `assets/`, `scenes/`, … | Seeded | The folder layout, only for a project without Prism |

**Locked** files are re-applied on every update; a local edit shows as a merge
conflict. **Seeded** files are written once and then belong to the project. The
seeded list is `_skip_if_exists` in [`copier.yml`](copier.yml).

## Questions

They are in [`copier.yml`](copier.yml): Prism or plain folders, the apps and
their licences, where the full project and the reMarkable notes live. Each
project stores its answers in `.copier-answers.yml`.

## Docs

- [docs/adopting.md](docs/adopting.md): set up a new project, or connect an existing one
- [docs/updating.md](docs/updating.md): release a template change, and update a project
- [docs/machine-setup.md](docs/machine-setup.md): install what the MCP servers connect to, once per computer

## Layout

```
copier.yml       questions, seeded list
template/        what a project receives
containers/      the reMarkable MCP server's image
tests/           render and update tests (run in CI)
```
