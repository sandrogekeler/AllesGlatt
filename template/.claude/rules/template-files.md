---
paths:
  - ".copier-answers.yml"
  - ".mcp.json"
  - ".claude/settings.json"
  - ".claude/rules/*.md"
---

# Files that come from AllesGlatt

This project was created from sandrogekeler/AllesGlatt (`.copier-answers.yml`
records the version). Two kinds of file:

- **Locked** (re-applied on every template update): `.mcp.json`,
  `.claude/settings.json` and `.claude/rules/*.md`. Change them in AllesGlatt,
  never here. A local edit is kept but shows as a merge conflict on the next
  update. Settings for this project alone go in `.claude/settings.local.json`.
- **Seeded** (created once, owned by this project): everything else.

Never edit `.copier-answers.yml` by hand: Copier uses it to compute the next
update.

## Updating

Commit first, so `git status` is clean, then run
`copier update --skip-answered --defaults` in the project root. A file this
project changed where the template also changed arrives with conflict markers:

```
  <<<<<<< before updating
  (this project's version)
  =======
  (the template's new version)
  >>>>>>> after updating
```

(indented here; real markers start at column 0). Keep one side or combine
them, delete every marker line, then commit.
