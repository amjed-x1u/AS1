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

## 6. System fonts, plus a bundled Arabic font
Milestone 1 uses the phone's fonts (Roboto plus Noto for Arabic on Android) to
avoid extra packages and downloads. A custom font (for example Inter and IBM Plex
Sans Arabic) can be added later in `core/theme/app_typography.dart` only.

## 7. Dark theme only for now
All colors are defined once in `core/theme/app_colors.dart`. A light theme will be
a second method in `app_theme.dart`. A test checks text contrast meets WCAG AA.

## 8. drift for local storage (milestone 2)
drift is a typed layer over SQLite. Tables are written as Dart classes
(`lib/core/database/app_database.dart`) and drift generates the code in
`app_database.g.dart` (run `dart run build_runner build` after changing a table).
It works on Android, iOS and the web (in the browser it stores data in
IndexedDB through `web/sqlite3.wasm` and `web/drift_worker.js`). Its tables
look like the PostgreSQL tables Supabase will use later. Rejected:
shared_preferences (no tables or relations) and Hive (no longer maintained).

## 9. Repositories between screens and storage (milestone 2)
Controllers talk to `ProfileRepository` / `SettingsRepository` interfaces, not
to drift. Milestone 10 can add Supabase versions without changing screens.

## 10. Age ranges, 16 and over (milestone 2)
We ask for an age range, not a birth date, to collect as little as possible.
Under-16 users see a notice and nothing is saved, because younger users need
extra legal safeguards (COPPA, GDPR child consent) that are planned for later.

## 11. Safety check, not diagnosis (milestone 2)
Two simplified readiness questions. A "yes" only limits workouts to gentle
activity and suggests talking to a professional. The app never diagnoses.

## 12. XP as a ledger (milestone 3)
XP is never stored as one number. Every reward is a row in `xp_events`, and
level and attributes are calculated from those rows. A unique key on
(source, source_id) means the same activity can never pay twice, even if the
app has a bug. Daily limits are checked in `ProgressionService` before writing.
Nothing removes XP: missed days do not punish the user.

## 13. Database migrations (milestone 3)
`schemaVersion` went from 1 to 2. `AppDatabase.migration` adds the new table
for users who already have version 1, so updating the app never loses data. A
test opens a version 1 database and checks it upgrades correctly.

## 14. Bundled Arabic font (milestone 3 fix)
On the web, Flutter downloads fonts for non-Latin text on demand, so Arabic
could show empty boxes until that download finished. `assets/fonts/NotoSansArabic.ttf`
(SIL Open Font License, `assets/fonts/OFL.txt`) is now bundled and used as the
fallback font in the theme, so Arabic shows at once, even offline.

## 15. Timer measured with the clock, not by counting ticks (milestone 4)
`FocusController` stores when each run started and calculates focus time from
the clock. A once-a-second tick only redraws the screen. If ticks are delayed
(slow device, browser tab in the background), the time is still correct.

## 16. One clock for the whole app (milestone 4)
`clockProvider` returns the current time. Tests replace it with a fake clock to
run a 25-minute session in a second, and to test daily limits across midnight.

## 17. Self-test XP only on sessions that counted (milestone 4)
The 10 self-test XP are given only when the focus session itself earned XP, so
many tiny sessions cannot be used to collect self-test XP.

## 18. Knowledge Cards are bundled content, progress is in the database (milestone 5)
Cards live in a JSON file in the app, written by hand in English and Arabic,
so they work offline and are easy to review. Only the user's progress
(completed, reflection, review step, next review) is stored, in `card_progress`.
Later, Supabase can serve new cards without changing the screens.

## 19. Simple spaced repetition (milestone 5)
Reviews follow fixed gaps of 1, 3, 7, 14 and 30 days (Leitner-style). A failed
review goes back one step instead of to the start, so one mistake does not
erase progress. Reviews are due from the start of the day, not the exact
minute. This is simpler than algorithms like SM-2 and easy to explain.

## 20. XP for doing, not for reading (milestone 5)
Reading and the comprehension check earn nothing; the action (40) and a real
reflection (10) do, once per card. Reviews pay 5 XP once per review step.
This keeps the focus on applying knowledge.

## 21. `nowProvider` (milestone 5)
Screens that depend on the date (reviews due) watch `nowProvider`, which
refreshes every minute, so a review that becomes due at midnight appears
without restarting the app.

## 22. Workouts as bundled content (milestone 6)
Exercises and plans are in `assets/content/workouts.json`, like Knowledge
Cards. Only finished workouts are stored (`workout_sessions`, with sets done,
effort and notes). Storing every single set was left out to keep the first
version simple; it can be added later without losing data.

## 23. Half the sets to count (milestone 6)
A workout earns XP when at least half of its sets are done. Stopping early is
fine and still saved, but a few taps cannot collect workout XP.

## 24. Safety first for workouts (milestone 6)
When the safety check suggested caution, the planner only offers plans marked
gentle, and every gentle plan only uses gentle exercises (a test checks this).
Every workout starts with a warm-up and stop-if-pain note.

## 25. Quests read the XP ledger (milestone 7)
No new table: a quest is done when today's ledger has the matching reward
(for example a card action, or a focus reward of 25 or more). The bonus is
another ledger entry with the id `quest@day`, so it can only be claimed once
a day. This keeps quests consistent with everything else and easy to test.

## 26. Claim instead of automatic bonus (milestone 7)
The user presses "Claim +20 XP". It makes the reward visible and satisfying,
and it means no XP is ever written in the background.

## 27. Bar chart without a chart package (milestone 8)
The plan listed `fl_chart`. For simple daily bars, plain Flutter boxes are
enough, so no package was added (fewer dependencies, smaller web build). If
line charts or touch tooltips are needed later, `fl_chart` can still be added.

## 28. Router guard only on profile appear/disappear (milestone 9)
`refreshListenable` now changes only when the user gains or loses a profile
(onboarding finished, data reset), not on every profile edit.

## 29. Arabic amounts in words (milestone 9)
Arabic strings say "نقطة خبرة" instead of "XP" next to numbers, because a
Latin word after a number breaks the right-to-left order.

## 30. Automatic checks on GitHub (after milestone 9)
`.github/workflows/checks.yml` runs `flutter analyze`, `flutter test` and a
web build on every push and pull request, with the same Flutter version as
your PC (3.50.3). A red cross on a pull request means something broke.

## 31. Workouts must also last half the planned time (after M9)
Tapping "Set done" quickly could finish a plan in seconds and still earn full
XP. A workout now earns XP only when at least half the sets are done and it
lasted at least half the plan's minutes. It is still saved either way.

## 32. Achievements are calculated, not stored, and give no XP (after M9)
They are recalculated from the ledger, so they cannot get out of step with
it, and giving no XP means they cannot be used to farm points. Wording avoids
"streaks": 7 active days do not need to be in a row, so a missed day never
feels like losing.

## 33. Daily check-in: small XP, local only, no health claims (after M9)
The check-in pays only 5 XP once a day, so it rewards the habit of noticing
how you feel without being a way to farm points. One row per day (the date
is the key) keeps it simple: a second check-in edits the first. The app
never interprets the answers as a diagnosis. It only shows averages, and
after several low days it suggests talking to a trusted person, which is
safe advice for anyone. Answers stay in the local database until accounts
(M10) are decided.

## 34. Habits: at most 5, XP for 3 a day (after M9)
A few habits are easier to keep than many, so the app allows 5. XP is
limited to 3 habits a day so adding many tiny habits cannot farm points.
A tick is one row per habit per day; unticking deletes the row but keeps
the XP, following the rule that nothing ever takes XP away.

## 35. Backup as text on the clipboard (after M9)
All data lives on the device (in the browser on the web), so clearing the
browser loses it. Until accounts (M10) exist, a backup the user keeps
themselves is the safest fix. Copying text needs no new package and works
on web, Android and iOS. Saving a file would need a package per platform.
The backup has the raw rows of every table plus the schema version, so
older backups can always be restored into newer versions.

## 36. Weekly goals use the last 7 days and give no XP (after M9)
A rolling 7 days avoids choosing a first day of the week (Saturday, Sunday
or Monday differ by country) and matches check-ins and habits. Goals give
no XP, so setting easy goals cannot farm points. Workouts count only when
they earned XP, so tapping through a plan does not meet the goal.
In Arabic, numbers are joined with "من" ("of"), because "0 / 150" shows as
"150 / 0" in right-to-left text.

## 37. Flashcards use a simple Leitner schedule and give no XP (after M9)
Testing yourself with gaps that grow is the core of the Retrieval and
Spacing cards, so the app lets users write their own question-and-answer
cards per subject. A 5-step Leitner box (1, 2, 4, 8, then 16 days; back to
tomorrow when you don't know it) is easy to explain and to test, unlike
SM-2 style ease factors. Answers are judged by the user ("I knew it" /
"Not yet"), so there is no XP: points for self-judged answers would reward
tapping "I knew it". One new table (schema 8) with a migration step; it is
part of backups, and deleting a subject deletes its cards.

## 38. Light theme through a palette on the theme (after M9)
Screens used to read fixed dark colors (`AppColors.study`). Now they read
`context.colors.study`, which comes from an `AppPalette` stored inside the
`ThemeData` (a Flutter `ThemeExtension`). Dark and light are two palettes
with the same names, so a screen never needs to know which theme is on.
The light accents are darker than the dark-theme ones so text in them keeps
4.5:1 contrast on white; tests check this for both palettes. Dark stays the
default; the choice (Dark, Light, Same as device) is saved in app settings.
No new package.

## 39. The third daily quest alternates with the check-in (after M9)
Quests were the same three every day. Now the third one takes turns: a
workout (or a self-test, for users without a fitness goal) one day, the
daily check-in the next. This gives the mind pillar a quest, as the plan
asked, and leaves every other day free of a workout quest, because rest
days count. The turn is decided by the calendar date (days since
1970-01-01, odd = check-in), so the quests never change during a day and
need no storage. No new XP rule: the check-in still pays its own 5 XP, and
the quest bonus is the usual 20.

## 40. Weekly report compares rolling weeks and never scolds (after M9)
Progress shows "This week": XP, focus minutes, workouts, cards put into
action and active days for the last 7 days, each next to the 7 days before.
Rolling weeks match the weekly goals and never drop to zero on a Monday. A
higher number gets a small green arrow; a lower one gets nothing, because
lighter weeks (rest, exams, illness) are normal and the plan avoids guilt.
It is calculated from stored data; no new table and no XP.

## 41. Exams are their own small table, without a subject link (after M9)
An exam countdown needs a name and a day, nothing more. Linking each exam
to a subject would mean changing the subject editor and deciding what
happens to exams when a subject is deleted; a free name ("Maths final")
covers the same need. One new table (schema 9) with a migration step; it
is part of backups and reset. Past exams are kept but hidden. The add
sheet suggests 14 days ahead, and the countdown turns amber in the last
week. No XP.
