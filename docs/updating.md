# Updating projects from AllesGlatt

## Releasing a template change

1. Change `template/` or `copier.yml` in a pull request. CI renders each kind
   of project and simulates an update.
2. After merge, run Actions > Tag > Run workflow with the version, such as
   `0.2.0`. It tags `main` without a release. A removed question or a renamed
   locked file bumps the major version.

Copier updates to the newest tag, so an untagged change reaches no project.

## Updating a project

No bot does this: projects have no remote. In the project root, with a clean
`git status`:

```sh
copier update --skip-answered --defaults
git add -A && git commit -m "Update AllesGlatt to vX.Y.Z"
```

Run it in each project that should move. Pinned MCP versions in `.mcp.json`
move with it, so check [machine-setup.md](machine-setup.md) for a new add-on to
install.

A locked file this project changed arrives with conflict markers where the
template also changed it. Keep one side or combine them, delete the marker
lines, then commit. When the same conflict comes back on every update, move the
change into AllesGlatt behind a question, or make that file seeded.
