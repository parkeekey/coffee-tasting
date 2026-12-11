# AI brain hub

This project is connected to the central AI brain hub at `C:/Users/wwwpa/Downloads/AI brain`.

OpenCode with the global config already loads the core hub files automatically. This file is a portable fallback for projects or tools that do not load that config.

## Always consider

- `knowledge/about-me.md` — user profile
- `knowledge/preferences.md` — working preferences
- `knowledge/current-focus.md` — current priorities
- `knowledge/hub.md` — hub map and linked projects

## Read on demand

- `knowledge/project-notes/` — one file per connected project
- `knowledge/projects.md`
- `knowledge/decisions.md`
- `knowledge/glossary.md`
- `knowledge/playbook.md`

## Rules

- In OpenCode, use `@brain` to read any hub file; otherwise read directly from the hub path above.
- Before answering about the user, projects, or past decisions, read the relevant hub file first.
- If this project has a note in `knowledge/project-notes/`, read it at session start.
- When new durable context is shared, update the matching hub file, not a project-local copy.
- Keep project-specific notes in `knowledge/project-notes/<project>.md`.
- Use `/brain <note>`, `/brain recall <topic>`, or `/brain link <path> [name]` in OpenCode to manage the hub.
- Never invent facts or store secrets, passwords, tokens, or private personal data in the hub.

## Last updated

2026-11-26
