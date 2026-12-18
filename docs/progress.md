# Progress

Plan: https://claude.ai/artifact/VL99q5Cw1kFcMzFXnsvQbv

| Milestone | Status |
| --- | --- |
| M0 Tools and repository | In progress (install Flutter on your PC) |
| M1 App skeleton | Done (2026-12-18) |
| M2 Onboarding and local storage | Next |
| M3 XP and levels engine | Not started |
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
- **Not yet tested:** running on a real Android phone or emulator (needs your PC).
- **Known limitations:** the chosen language resets when the app restarts
  (saved from M2); screens are placeholders; no custom fonts; no light theme.
- **Next:** M2, onboarding (welcome, profile, safety check) and the local database.
