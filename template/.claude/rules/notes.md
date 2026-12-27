---
paths:
  - "notes/**"
---

# Notes

Every session reads `LOG.md`, which stays under 12 KB and has two parts:

- **Still true:** the dated decisions, settings and open problems that still
  apply. Change or remove a line once it no longer does.
- **Sessions:** one line per session, newest last: date, versions made, what
  changed, what was not checked. A longer finding gets its own file in `notes/`,
  named in the line.

When `LOG.md` is over 12 KB:

1. Add what still applies from the oldest sessions to "Still true".
2. Move those sessions to `notes/log/<year>.md`, by the year of each line, until
   about 6 KB is left. Move them with a command, never retyped or shortened.

Search `notes/log/` by asset or node name for older work. Never read an archive
or a render log whole.
