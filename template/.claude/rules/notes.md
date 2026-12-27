---
paths:
  - "notes/**"
---

# Notes

- Every session reads `LOG.md` whole, so it stays under 12 KB. A hook in
  `.claude/settings.json` says at the start of a session when it is over.
- "Still true" in `LOG.md` holds the decisions, settings and open problems that
  still apply, each with its date. Change or remove a line once it no longer
  holds.
- "Sessions" in `LOG.md` holds one line per session, newest last, in one or two
  sentences. A longer finding gets its own file in `notes/`, named in the line.
- When `LOG.md` is over its limit, move the oldest sessions to
  `notes/log/<year>.md`, by the year of each line, until about 6 KB is left.
  First add what still applies from them to "Still true". Move the lines with a
  command, never retyped, shortened or summarised.
- Search `notes/log/` by asset or node name for older work. Never read an
  archive or a render log whole: search it, or read its end.
