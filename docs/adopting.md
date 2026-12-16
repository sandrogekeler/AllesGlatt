# Adopting AllesGlatt

Needs [Copier](https://copier.readthedocs.io) 9.4 or later
(`uv tool install copier`) and git.

## A new project

1. Create the project folder, outside any folder OneDrive, Dropbox or Google
   Drive syncs. For a Prism project, create it in Prism first.
2. In the folder, run
   `copier copy https://github.com/sandrogekeler/AllesGlatt.git .` and answer
   the questions. Use the full URL: Copier records it for later updates.
3. Start git and commit:
   `git init && git add -A && git commit -m "Set up from AllesGlatt"`.
   The `.gitignore` lets only text in.
4. Fill in the TODO lines in `AGENTS.md`.
5. Open Claude Code in the project root and trust the folder.

The computer needs the one-time setup in [machine-setup.md](machine-setup.md).

## An existing project

Run step 2 in the existing folder. Copier asks before overwriting a file that
is already there. For an `AGENTS.md` you already have, keep yours and move its
rules across by hand: drop any list of assets, versions or departments, since
the folders and `pipeline.json` hold them. Then continue from step 3.
