---
paths:
  - "**/*.py"
  - "**/*.vfl"
  - "**/*.mel"
---

# Scripts and tools

- Write for the app version `AGENTS.md` names, in that app's own Python. Check
  each call in that version's API docs (hou, maya.cmds, bpy).
- Project scripts live in `scripts/<app>/`. A tool a second project needs
  moves to its own repo, set up from AllesSandro, and is installed: Houdini by
  a package `.json`, Maya by a module `.mod`, Blender as an extension. Never
  copy tool code between projects.
- A script's changes are one undo step: `hou.undos.group`, Maya
  `undoInfo(openChunk=True)` closed in a `finally`, a Blender operator with
  `'UNDO'` in `bl_options`.
- Importing a module changes nothing. Running a script twice gives the same
  scene: check before creating.
- Standard library and the app's own modules only. Never `pip install` into an
  app's Python; a third-party module is a question.
- Logic that does not need the app sits in its own module with a plain pytest
  test. Code that needs the app is run in the open session and its result
  looked at.
- Headless Houdini and Maya runs (`hython`, `mayapy`) may take a licence: ask
  first. `blender -b` needs no yes.
