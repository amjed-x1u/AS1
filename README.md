# Student System

Learn. Understand. Apply. Evolve.

A Flutter app that connects academic learning, physical fitness, mental
development and personal growth through a Knowledge-to-Action loop.

- How to run it: [docs/how-to-run.md](docs/how-to-run.md)
- What is done and what is next: [docs/progress.md](docs/progress.md)
- Why the code is built this way: [docs/decisions.md](docs/decisions.md)

## Folder map

```
lib/
  main.dart            starts the app
  app/                 app root (theme, languages) and the router
  core/                shared by every feature
    theme/             colors, spacing, text styles, ThemeData
    l10n/              English and Arabic texts (.arb); generated/ is made by Flutter
    widgets/           reusable widgets (tab bar shell, tab frame, placeholders)
  features/<name>/
    presentation/      screens and widgets
    application/       state and logic (Riverpod)
    domain/            models and rules (from milestone 2)
    data/              repositories and storage (from milestone 2)
test/                  automatic tests
docs/                  project documentation
```
