# Progress

Plan: https://claude.ai/artifact/VL99q5Cw1kFcMzFXnsvQbv

| Milestone | Status |
| --- | --- |
| M0 Tools and repository | Done (Flutter 3.50.3 on your PC, repo amjed-x1u/as1) |
| M1 App skeleton | Done (2026-12-18) |
| M2 Onboarding and local storage | Done (2026-12-19) |
| M3 XP and levels engine | Done (2026-12-19) |
| M4 Study and focus timer | Done (2026-12-19), in review |
| M5 Knowledge-to-Action | Next |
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

## M3 XP, levels and attributes

- **Objective:** a fair XP engine that every later feature uses to reward
  real effort, plus level and attributes on screen.
- **Built:**
    - `XpRules`: XP amounts per activity (focus minutes, self-test, workout by
      level, Knowledge Card action, reflection, card review, daily quest),
      minimums (10-minute focus, 10-character reflection) and daily limits
      (4 focus sessions, 1 workout, 3 quests).
    - XP ledger table `xp_events` with a unique key on source + source id, so
      the database itself refuses a second reward for the same activity.
      Database schema version 2, with a migration from version 1.
    - `ProgressionService.award()`: the only way to give XP; applies limits.
    - Levels: level n needs 100 x n squared XP (level 2 at 400, level 5 at
      2,500). Attributes are the XP earned in each; Consistency adds 10 per
      active day and never goes down.
    - Level card on Today; Progress tab shows level, active days, the six
      attributes and how XP works.
- **Tested:** `flutter analyze` (no issues), `flutter test` (37 tests pass):
  rules, level maths, summary, once-per-activity, daily limits and next-day
  reset, database duplicate refusal, upgrade from a milestone 2 database, and
  the Progress screen updating live when XP is given. Web build checked in
  Chrome.
- **Known limitations:** nothing in the app awards XP yet; milestones 4 to 6
  connect study, Knowledge Cards and workouts to `ProgressionService`. Ranks
  and achievements come later.
- **Next:** M4, subjects, the focus timer and self-tests.

## M4 Study tab: subjects, focus timer, self-test

- **Objective:** the first feature that earns XP. Study with a focus timer,
  then practise recall, the best-supported study technique.
- **Built:**
    - Tables `subjects` and `study_sessions` (schema version 3, with
      migration; foreign keys switched on).
    - Study tab: today's focused minutes and sessions, subject list, add and
      edit subjects (name and one of 6 colors).
    - Focus session screen: choose 25 or 50 minutes, countdown ring, pause and
      resume, finish early, cancel (asks first, saves nothing).
    - Check-out: write what you remember without notes (retrieval practice),
      rate understanding 1 to 5, save.
    - XP: 1 per focused minute (at least 10, at most 50, 4 sessions a day) and
      10 for a self-test of at least 10 characters on a session that counted.
      The result screen explains when no XP was given and why.
    - `clockProvider`: all features read the time from one place, so tests
      can move time forward.
- **Tested:** `flutter analyze` (no issues), `flutter test` (45 tests pass):
  pauses not counted, time capped at the planned length, XP for focus and
  self-test, short sessions saved without XP, blank recall, daily limit, the
  whole flow on screen with a fake clock, cancel asks first and saves nothing.
  Web build clicked through in Chrome: add subject, timer, finish, check-out,
  result.
- **Known limitations:** the timer only runs while the app is open (no
  background timer or notification yet); subjects cannot be deleted yet.
- **Next:** M5, Knowledge Cards and the Knowledge-to-Action flow.
