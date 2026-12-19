# Progress

Plan: https://claude.ai/artifact/VL99q5Cw1kFcMzFXnsvQbv

| Milestone | Status |
| --- | --- |
| M0 Tools and repository | Done (Flutter 3.50.3 on your PC, repo amjed-x1u/as1) |
| M1 App skeleton | Done (2026-12-18) |
| M2 Onboarding and local storage | Done (2026-12-19), in review |
| M3 XP and levels engine | Next |
| M4 Study and focus timer | Not started |
| M5 Knowledge-to-Action | Not started |
| M6 Workouts | Not started |
| M7 Quests and dashboard | Not started |
| M8 Progress and settings | Not started |
| M9 Polish and user test | Not started |
| M10 Supabase sign-in | Not started |

## M1 App skeleton

- **Objective:** an app that starts with the Student System dark theme, works in
  English and Arabic (right-to-left), and moves between 5 tabs and settings.
- **Built:** theme and design tokens, English and Arabic texts, router with 5
  tabs that keep their own history, settings screen with a language switch,
  placeholder screens that say which milestone builds them.
- **Tested:** `flutter analyze` (no issues) and `flutter test` (6 tests pass):
  app opens on Today, every tab opens its screen, Arabic translates and flips
  the layout to RTL, "Same as device" returns to the phone language, theme is
  dark, text contrast meets WCAG AA.
- **Tested on your PC:** runs in Edge as a web build (2026-12-18).
- **Known limitations:** the chosen language resets when the app restarts
  (saved from M2); screens are placeholders; no custom fonts; no light theme.
- **Next:** M2, onboarding (welcome, profile, safety check) and the local database.

## M2 Onboarding and saved data

- **Objective:** new users go through a short onboarding; their profile and
  language are saved on the device and survive restarts. The app also runs on
  the web.
- **Built:**
    - Web support (`web/` folder), including the two files SQLite needs in the
      browser (`sqlite3.wasm`, `drift_worker.js`).
    - Local database with drift: `profiles` and `app_settings` tables.
    - Repositories (`ProfileRepository`, `SettingsRepository`) so screens never
      touch the database directly.
    - Welcome (3 pages, language picker), About you (name, age, goals, fitness
      level, equipment), Before you exercise (2 safety questions).
    - Age gate: "Under 16" shows a notice and cannot continue; nothing is saved.
    - Router guard: no profile means onboarding; a profile skips it.
    - Language choice is saved. Today greets the user by name.
    - Settings: profile summary, privacy note, "Reset all data" with a
      confirmation dialog.
- **Tested:** `flutter analyze` (no issues), `flutter test` (22 tests pass):
  repositories, onboarding draft rules, full onboarding flow, under-16 block,
  safety "yes" note, Arabic during onboarding, language survives restart,
  reset all data. Also clicked through the web build in Chrome: onboarding
  works in English and Arabic, and the profile is still there after reloading
  the page.
- **Known limitations:** the profile cannot be edited after onboarding yet
  (only reset); no light theme; no custom fonts.
- **Next:** M3, the XP ledger, levels and attributes.
