# Technical decisions

Each entry: what we chose, why, and what we did not choose.

## 1. Feature-first folders with layers (milestone 1)
Code is grouped by feature (`study`, `workout`, `knowledge`...), and each feature
is split into `presentation`, `application`, `domain` and `data`. Screens never
talk to storage directly, so local storage can later be replaced by Supabase in
one place. Rejected: one folder per type (all screens together, all models
together), which gets hard to navigate as features grow.

## 2. Riverpod for state (flutter_riverpod 3.x)
App state (like the chosen language) lives in providers that any screen can read,
and that tests can replace. Rejected: only `setState`, which cannot share state
between screens cleanly.

## 3. go_router for navigation (18.x)
Each screen has an address (`/today`, `/settings`). `StatefulShellRoute` keeps
each tab's history when switching tabs. Rejected: plain `Navigator`, which is
harder with bottom tabs and deep links.

## 4. Official localization (intl + gen-l10n)
All visible text lives in `lib/core/l10n/app_en.arb` and `app_ar.arb`. Flutter
generates `AppLocalizations` from them. Arabic automatically switches the layout
to right-to-left. Rejected: hard-coded strings.

## 5. material_ui package
Since Flutter 3.47, Material widgets come from the `material_ui` package instead
of `package:flutter/material.dart`, which is deprecated. New code imports
`package:material_ui/material_ui.dart`. This also provides the built-in Arabic
translations for Material widgets, so `flutter_localizations` is not needed.

## 6. System fonts for now
Milestone 1 uses the phone's fonts (Roboto plus Noto for Arabic on Android) to
avoid extra packages and downloads. A custom font (for example Inter and IBM Plex
Sans Arabic) can be added later in `core/theme/app_typography.dart` only.

## 7. Dark theme only for now
All colors are defined once in `core/theme/app_colors.dart`. A light theme will be
a second method in `app_theme.dart`. A test checks text contrast meets WCAG AA.
