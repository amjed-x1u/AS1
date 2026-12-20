# Progress

Plan: https://claude.ai/artifact/VL99q5Cw1kFcMzFXnsvQbv

| Milestone | Status |
| --- | --- |
| M0 Tools and repository | Done (Flutter 3.50.3 on your PC, repo amjed-x1u/as1) |
| M1 App skeleton | Done (2026-12-18) |
| M2 Onboarding and local storage | Done (2026-12-19) |
| M3 XP and levels engine | Done (2026-12-19) |
| M4 Study and focus timer | Done (2026-12-19) |
| M5 Knowledge-to-Action | Done (2026-12-19) |
| M6 Workouts | Done (2026-12-19) |
| M7 Quests and dashboard | Done (2026-12-19) |
| M8 Progress history | Done (2026-12-19) |
| M9 Polish | Done (2026-12-19); user test still to do |
| M10 Supabase sign-in | Next (needs your decision on hosting and accounts) |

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

## M5 Knowledge Cards and the Knowledge-to-Action loop

- **Objective:** the core idea of the app. Learn one idea, check you
  understood it, do something with it, reflect, and review it later so it
  stays.
- **Built:**
    - 6 Knowledge Cards in English and Arabic (`assets/content/knowledge_cards.json`):
      muscles and recovery, retrieval practice, spacing, sleep and memory,
      heart during exercise, attention and phones. Each has an evidence label,
      3 questions with explanations, one action, a reflection question and
      sources (DOI or official links).
    - Learn tab: card library with status (New, Done, Review due, Mastered),
      evidence label, reading time and attribute.
    - Card screen with 4 steps: Read, Check (feedback after each answer, no
      XP), Act (40 XP once per card; the gentler version and a safety note for
      users whose safety check asked for caution), Reflect (10 XP for at
      least 10 characters).
    - Spaced reviews: 1, 3, 7, 14 and 30 days. A review asks the questions
      again from memory and marks them at the end. All correct: longer gap and
      5 XP. Any mistake: back one step, so it returns sooner. After 5 passed
      reviews the card is mastered.
    - Today shows "N cards to review" when reviews are due.
    - Table `card_progress` (schema version 4, with migration).
- **Tested:** `flutter analyze` (no issues), `flutter test` (57 tests pass):
  content complete in both languages, workout cards have safety notes, review
  schedule, step order, XP for action and reflection, no double pay, reviews
  passing and failing, and the whole flow on screen including a review the
  next day from Today. Web build clicked through in Chrome in English and
  Arabic.
- **Known limitations:** 6 cards only; the user confirms the action
  themselves ("I did it"); a card cannot be restarted.
- **Next:** M6, workouts.

## M6 Workouts

- **Objective:** safe, simple bodyweight-first workouts that fit the user's
  level and equipment, with XP for the effort.
- **Built:**
    - 15 exercises and 8 plans (now 20 and 10, see below) in English and Arabic
      (`assets/content/workouts.json`): 4 beginner (one gentle, one cardio,
      one with a band), 3 intermediate (one with dumbbells), 1 advanced.
      Every exercise has text steps; harder ones have a safety note.
    - Train tab: workouts this week, a suggested plan for the user's level
      and equipment, and the other plans that fit. Users whose safety check
      asked for caution only see gentle plans and a note to ask a
      professional.
    - Workout screen: overview with steps, then one set at a time (reps or
      seconds), rest countdown between sets (skip possible), skip exercise,
      stop early. Leaving without saving asks first.
    - Summary: effort 1 to 10 and notes. XP when at least half the sets are
      done: 30, 45 or 60 by plan level, Strength or Endurance (cardio). One
      workout a day earns XP; more are saved without XP.
    - Table `workout_sessions` (schema version 5, with migration).
- **Tested:** `flutter analyze` (no issues), `flutter test` (69 tests pass):
  content complete in both languages, gentle plans only use gentle
  exercises, plan choice by equipment, gym and caution, set and rest order,
  XP and attribute, too-short workouts, daily limit and next day, and the
  whole workout on screen. Web build checked in Chrome in English and Arabic.
- **Known limitations:** no sound or vibration when rest ends; the rest timer
  only runs while the app is open; no exercise pictures yet; individual sets
  are not stored, only the count.
- **Next:** M7, daily quests and the Today dashboard.

## M7 Daily quests and the Today dashboard

- **Objective:** one screen that tells the user what to do today and shows
  how the day is going.
- **Built:**
    - Three quests a day: learn (complete a new card, or pass a review once
      all cards are done), focus for 25 minutes, and move (finish a workout;
      users without a fitness goal get "test yourself after studying"
      instead, so nobody is pushed to train).
    - A quest is done when the XP ledger shows the real activity today. The
      user then claims +20 XP (once per quest per day, at most 3 a day). A
      quest that is not done cannot be claimed.
    - Today: greeting, level, today's XP, focus minutes and quests done, due
      reviews, the quests with Go (opens the right tab) or Claim, and a
      note that missed quests cost nothing.
- **Tested:** `flutter analyze` (no issues), `flutter test` (77 tests pass):
  quest choice by goals and cards, done rules (25-minute threshold),
  claiming only when done, once only, fresh quests the next day, and
  claiming on the Today screen. Web build checked in Chrome: completing a
  card made its quest claimable, and claiming added 20 XP.
- **Known limitations:** quests are the same three kinds every day; no
  notifications or reminders yet.
- **Next:** M8, progress history and charts, and more settings.

## M8 Progress history

- **Objective:** let users see their effort add up over time.
- **Built:**
    - XP over time: a bar chart for the last 7 or 30 days (empty days
      shown as 0). Screen readers hear one summary sentence.
    - All-time totals: focus time, focus sessions, workouts that counted,
      cards learned, cards mastered, active days.
    - Recent activity: the last 10 rewards with what they were for and when.
    - `xpEventsProvider`: one live copy of the XP ledger shared by the level,
      quests and history.
- **Tested:** `flutter analyze` (no issues), `flutter test` (80 tests pass):
  daily totals with empty days, older events left out, months crossed, and
  the Progress screen with chart, 7/30 switch, totals and recent activity.
  Web build checked in Chrome.
- **Known limitations:** no week-by-week or per-subject charts yet; no data
  export.
- **Next:** M9, polish and a small user test.

## M9 Polish

- **Objective:** fix rough edges found while building M5 to M8.
- **Built:**
    - Settings → Your profile opens **Edit profile**: name, goals, fitness
      level, equipment and "Exercise with caution". Workout suggestions and
      quests follow the new answers right away. Age is not editable.
    - **Delete a subject** from its edit sheet (asks first). Its sessions
      are deleted; XP already earned stays.
    - Arabic: amounts now read "+20 نقطة خبرة" everywhere. Mixing "+20" with
      the Latin "XP" made Arabic show "XP 20+".
    - Fix: after saving the profile, the router re-ran its guard and kept an
      invisible page, so Back needed two taps. The guard now only re-runs
      when a profile appears or disappears.
- **Tested:** `flutter analyze` (no issues), `flutter test` (83 tests pass):
  subject delete keeps XP and other subjects, delete asks first, editing the
  profile saves and changes the suggested workout, and Back works with one tap.
  Today, Progress and the workout screens checked in Arabic in Chrome.
- **Still to do:** a short test with real users (the plan's M9 user test)
  needs you.

## More Knowledge Cards (after M9)

- **Built:** 6 new bilingual cards, 12 in total: mixing your practice
  (interleaving), explaining to yourself, moving helps your brain (emerging
  evidence, gentle version and safety note), protein and training (food
  first, ask a professional with a medical condition), habits take time, and
  if-then plans. Learn now has topic filters: All, Learning, Body, Health,
  Mind.
- **Tested:** `flutter analyze` (no issues), `flutter test` (83 tests pass):
  every card complete in both languages, every icon mapped, a known topic,
  no card trains Consistency (it comes from active days), and the topic
  filter on screen. Web build checked in Arabic.

## Achievements (after M9)

- **Built:** 12 achievements (first card, 5 cards, first mastered card,
  first and 10 focus sessions, 5 self-tests, first and 10 workouts, 5
  reviews, all quests in one day, 7 active days, level 3). Progress shows
  them with progress bars; a message near the top of the screen appears when
  one unlocks. They are worked out from the XP ledger and card progress, so
  nothing new is stored, and they give no XP.
- **Tested:** `flutter test` (89 tests pass): new user has none, counts from
  the ledger, quests on the same day, active days not in a row, unlock
  message and Progress list on screen. Web build checked in Chrome.

## Daily check-in (after M9)

- **Built:** a daily check-in for the mind pillar. On Today, "Check in"
  opens three quick questions (mood, energy, last night's sleep, each from
  "Very low" to "Very good") and an optional note. It earns 5 XP
  (Discipline) once a day; checking in again the same day updates the
  answers without more XP. Progress shows the last 7 days with averages. When
  3 or more days that week had low mood, a gentle note suggests talking to
  someone you trust, and to call the local emergency number if in danger.
  The answers stay on the device and are described as notes, not a health
  test. New table `check_ins` (schema v6), one row per day.
- **Tested:** `flutter analyze` (no issues), `flutter test` (94 tests pass):
  averages and the low-day note, XP once a day with updates on the same day,
  scores outside 1 to 5 refused, and the full flow from Today to Progress on
  screen. In Chrome (Arabic), an existing schema v5 database upgraded
  without losing data, and the check-in, Today card and Progress card show
  correctly from right to left.

## Personal habits (after M9)

- **Built:** "My habits" on Today, for the personal growth pillar. Add up to
  5 small daily habits (for example "Read 10 pages"), tick them off each
  day, and see "N of 7 days this week" under each. Each habit ticked earns
  5 XP (Discipline), for up to 3 habits a day. Unticking keeps the XP and
  ticking again pays nothing more. Habits can be renamed or deleted (asks
  first; XP already earned stays). New tables `habits` and `habit_checks`
  (schema v7).
- **Tested:** `flutter analyze` (no issues), `flutter test` (97 tests pass):
  the 7-day count, XP once per habit per day with the 3-a-day limit, ticks
  kept when the limit is reached, delete keeps XP, and add, tick, rename and
  delete on screen. In Chrome (Arabic), a v6 database upgraded and adding
  and ticking a habit work from right to left.

## Backup and restore (after M9)

- **Built:** Settings has a Backup section. "Copy backup" copies all your
  data as one text (JSON) to the clipboard, to paste somewhere safe.
  "Restore from backup" takes that text and, after a warning, replaces the
  data on this device with it. Every table is included automatically, so
  new features are backed up without extra code. Only known tables and
  columns are read back, a damaged text changes nothing, and a backup from
  a newer app version is refused. Restoring does not show a pile of
  achievement messages.
- **Tested:** `flutter analyze` (no issues), `flutter test` (100 tests
  pass): a backup moves every kind of data to an empty database, the same
  activity still cannot pay XP twice afterwards, bad or too-new text
  changes nothing, and copy then restore from Settings on screen. In Chrome
  (Arabic): copy, paste, warning and restore all work.

## Weekly goals (after M9)

- **Built:** Progress has "Weekly goals" for the last 7 days: focus
  minutes (default 150), workouts (default 3, or none when fitness is not
  one of your goals) and active days (default 5). Each has a bar and a tick
  when met, plus "N of M met". "Edit goals" picks new targets from a few
  choices. Goals give no XP. They are stored as settings, so no new table
  and backups include them. Only workouts that earned XP count.
- **Tested:** `flutter analyze` (no issues), `flutter test` (102 tests
  pass): goals met and bar sizes, sessions older than 7 days left out, and
  editing goals on screen. In Chrome (Arabic) the card reads "0 من 150"
  (Arabic "of" instead of "/", so the numbers keep their order right to
  left).

## Six more Knowledge Cards (18 in total)

- **Built:** worked examples (established), words plus pictures / dual
  coding (established), short breaks (emerging: people feel less tired,
  the effect on performance is smaller), slow breathing (emerging, with a
  "not a treatment" note and a dizziness safety line), a regular sleep
  schedule (emerging: a link, not proof of cause) and how much movement
  (WHO 2020 guidelines, with a gentler version and a safety note). Each
  has 3 questions, an action, a reflection and a source, in English and
  Arabic.
- **Tested:** `flutter analyze` (no issues), `flutter test` (102 tests
  pass): every card complete in both languages, every icon mapped, workout
  actions have safety and gentle versions. Learn tab checked in Arabic in
  Chrome.

## Activity calendar (after M9)

- **Built:** Progress shows the last 5 weeks as a grid of days, shaded by
  XP earned (none, a little, more, a lot), with today outlined and a
  less/more legend. Weeks start on the first day of the week for the app's
  language (Saturday in Arabic, Sunday in English). No streak counter: a
  missed day is just an empty square.
- **Tested:** `flutter test` (104 tests pass): rows start on Sunday,
  Saturday or Monday as asked, future days stay empty, XP lands on the
  right day, and the shade levels. Checked in Arabic in Chrome.

## Break timer (after M9)

- **Built:** after saving a focus session, "Take a 5-minute break" shows a
  countdown with a tip (stand up, stretch, get water, leave the phone), then
  "Break over" and one tap to "Start next session". Breaks give no XP. It
  follows the "Short breaks" Knowledge Card.
- **Tested:** `flutter analyze` (no issues), `flutter test` (105 tests
  pass): the countdown, the "Break over" message and starting the next
  session, with no extra session saved. The web build compiles; the break
  screen itself was checked in the widget test, since reaching it in a
  browser needs a real 10+ minute session.

## Study time per subject (after M9)

- **Built:** each subject on the Study tab shows its focused minutes for
  the last 7 days and a thin bar in the subject's colour, compared with the
  most-studied subject, so it is easy to see which subjects get less time.
  The 7-day window is now one shared provider, used by weekly goals too.
- **Tested:** `flutter analyze` (no issues), `flutter test` (105 tests
  pass): after a 25-minute session the subject shows "25 min in the last 7
  days".

## More gentle workout plans (after M9)

- **Built:** two new no-equipment plans for every level, both marked
  gentle so they also show for people who said exercise is limited for them:
  "Study break moves" (5 minutes, to stand up between study sessions) and
  "Gentle stretching" (10 minutes, for shoulders, back and legs after a lot
  of sitting). Five new gentle exercises with English and Arabic steps and a
  safety note each: shoulder rolls, overhead reach, calf raise, standing
  hamstring stretch and chest opener. The plans make no health claims.
- **Tested:** `flutter analyze` (no issues), `flutter test` (106 tests
  pass): all 10 plans are complete in both languages, gentle plans use only
  gentle exercises, and restricted users get the new plans. Checked in the
  Arabic web build: both plans appear on the Train tab and the study-break
  plan opens with its 5 exercises.

## Study break moves from the break timer (after M9)

- **Built:** while a study break is counting down, a "Do the 5-minute study
  break moves" button opens the new no-equipment "Study break moves" plan.
  Coming back from the plan returns to the running break. The button hides
  once the break is over.
- **Tested:** `flutter analyze` (no issues), `flutter test` (107 tests
  pass): the button opens the plan, back returns to the break, and it is
  gone after the break ends. Like the break screen, it was checked in widget
  tests, since reaching a break in a browser needs a real 10+ minute session.

## Search Knowledge Cards (after M9)

- **Built:** a search box on the Learn tab, under the topic chips. It looks
  for every typed word in each card's title, summary and text, in English
  and Arabic, whatever the app language. It ignores capital letters, Arabic
  short vowels and letter variants (أ/إ/آ as ا, ة as ه, ى as ي). It works
  together with the topic filter, shows "No cards match your search." when
  nothing fits, and has a clear button.
- **Tested:** `flutter analyze` (no issues), `flutter test` (109 tests
  pass): search by English and Arabic words, Arabic spelling variants, the
  empty-result message and the clear button. Checked in the Arabic web
  build: typing "نوم" shows the two sleep cards.

## Loading screen and app icon (web)

- **Built:** `web/index.html` shows the app name and a spinner at once, in
  English or Arabic (browser language), until Flutter draws its first frame.
  After 8 seconds it explains that a first visit can be slow. If the app
  cannot be downloaded it says so and offers "Try again". Own app icon
  (`web/icons/icon.svg`) instead of the Flutter logo.
- **Tested:** in Edge on a simulated 5 Mbps connection, in English and
  Arabic, and with the app file blocked.
- **Good to know:** browsers pause hidden windows, so the app finishes
  opening only when its window is visible.

## Focus session survives a closed app

- **Built:** the open focus session is saved as a small setting, so closing
  the app or reloading the page no longer loses it. Today and Study show
  "Your Math session is still open" with "Keep going". The countdown
  goes on while the app is closed, up to the planned length; a paused
  session stays paused. Only one session can be open at a time. Sessions
  older than 12 hours are forgotten. Notes typed at the check-out are kept
  too (see below).
- **Tested:** `flutter analyze` (no issues), `flutter test` (113 tests
  pass), and a page reload in the middle of a session in Edge.

## Three more Knowledge Cards (21 in total)

- **Built:** "Warm up first" (body, emerging evidence, workout action with
  a gentle version and a safety note), "Put the phone in another room"
  (mind, emerging, says plainly that later studies found weaker or mixed
  results) and "Make goals specific" (mind, established, links to weekly
  goals). Each has English and Arabic text, 3 questions, an action, a
  reflection and a source.
- **Tested:** `flutter analyze` (no issues), `flutter test` (109 tests
  pass): the content test now expects 21 complete cards with real icons.
  Checked in the Arabic web build: the three cards show at the end of the
  Learn tab.

## Check-out notes survive a closed app

- **Built:** what you type from memory at the check-out, and the 1 to 5
  rating, are saved with the open session a moment after you stop typing.
  If the app closes or the page reloads before "Save session", "Keep going"
  brings you back to the check-out with your notes and rating filled in.
  The draft is dropped once the session is saved or cancelled.
- **Tested:** `flutter analyze` (no issues), `flutter test` (118 tests
  pass): notes and rating come back after a restart, are cleared after
  saving, are only kept at the check-out, and a bad saved rating is
  ignored; a widget test shows the restored notes and rating on screen.
  Not tried in a browser, because reaching the check-out there needs a real
  session of 10 minutes or more.

## Filter workout plans (after M9)

- **Built:** buttons above the list of plans on the Train tab: All,
  "15 min or less", Strength, Cardio and Gentle. They only narrow the plans
  that already fit the user's level, equipment and limits; the suggested
  plan stays at the top. A short message shows when no other plan of that
  kind fits yet.
- **Tested:** `flutter analyze` (no issues), `flutter test` (120 tests
  pass): what each filter picks, and a widget test of Cardio and "15 min or
  less" on the Train tab. Checked in the Arabic web build: the Gentle filter
  shows the three gentle plans.
- **Test tip:** a widget test that loads an asset leaves it in the asset
  cache; the next widget test in the same file may wait forever for it, so
  such tests clear `rootBundle` when they end.

## Past sessions for each subject (after M9)

- **Built:** a history button next to each subject on the Study tab opens
  "Past sessions": the latest 100 sessions, newest first, each with its
  date and time, focused minutes, the 1 to 5 understanding rating and the
  notes written from memory at the check-out. A line at the top counts the
  sessions and minutes. Reading old notes back is a quick review.
- **Tested:** `flutter analyze` (no issues), `flutter test` (121 tests
  pass): a widget test with two saved sessions checks the totals, notes,
  rating, "No notes written", the newest-first order and the empty page of
  another subject. Checked in the Arabic web build: the history button and
  the empty page (a real session there takes 10+ minutes).

## "Last done" on workout plans (after M9)

- **Built:** each plan on the Train tab shows when it was last done: "Done
  today", "Done yesterday" or "Last done 3 days ago" (Arabic uses the
  right plural forms). Only workouts with at least half of their sets
  count, and it looks back one year.
- **Tested:** `flutter analyze` (no issues), `flutter test` (124 tests
  pass): which workouts count, calendar days across midnight, the English
  and Arabic wording, and a widget test with a saved workout 3 days ago.
  The web build compiles; the label was checked in widget tests, because a
  browser check needs a finished workout first.

## Fix: "Back to Study" after continuing from Today

- **Fixed:** a session continued with "Keep going" on the Today tab ended
  with "Back to Study" taking you to Today. Both "Back to Study" buttons
  (after saving and on the break screen) now always open the Study tab.
- **Tested:** a new widget test failed before the fix and passes after it;
  `flutter test` (125 tests pass).

## Past workouts (after M9)

- **Built:** a history button on the Train tab's week card opens "Past
  workouts": the latest 100 workouts, newest first, with the plan, date
  and time, sets done of planned, the 1 to 10 effort and any notes. A
  tick marks workouts that counted (at least half the sets).
- **Tested:** `flutter analyze` (no issues), `flutter test` (126 tests
  pass): a widget test with two saved workouts checks notes, sets, effort
  and newest-first order. Checked in the Arabic web build: the button and
  the empty page.

## Flashcards for your subjects (after M9)

- **Built:** a cards button on each subject (Study tab) opens its
  flashcards: write a question and an answer, edit or delete them. New
  cards are due at once; "I knew it" moves the next review to 1, 2, 4, 8
  and then 16 days later; "Not yet" brings it back tomorrow. When cards are
  due, the Study tab shows "N flashcards to review" with "Review now".
  The review shows the question first, then the answer. No XP (see
  decision 37). New table, schema version 8; included in backups; deleting
  a subject deletes its cards.
- **Tested:** `flutter analyze` (no issues), `flutter test` (131 tests
  pass): the schedule, the repository, deleting a subject, backup and
  restore with flashcards, and a widget test that writes a card and reviews
  it from the Study tab (it also caught a card added between clock ticks
  not showing as due; fixed). Checked in the Arabic web build on a profile
  saved with schema 7: it upgraded, and adding, the due card and the review
  all work.

## MVP check against the plan (2026-12-20)

- Compared the plan's 9 MVP modules (onboarding, dashboard, quests, study
  and focus timer, workouts, Knowledge Cards, XP and levels, progress,
  settings) with the app: all are built, plus extras listed above.
- **Fixed:** the "Reset all data" warning only mentioned the profile and
  settings, but reset deletes everything. It now lists what is deleted and
  suggests copying a backup first (English and Arabic).
- **Tested:** `flutter analyze` (no issues), `flutter test` (132 tests
  pass), including a new test that reset leaves every table empty.
- **Still open:** M9 user test (you try it with a friend), M10 Supabase
  sign-in and putting the app online (both need your decisions). Light
  theme is a later phase in the plan.

## Light theme (after M9)

- **Built:** Settings has a new "Theme" section: Dark (default), Light, or
  Same as device. The choice is saved and kept after a restart. Every
  screen now takes its colors from the active theme (decision 38).
- **Tested:** `flutter analyze` (no issues), `flutter test` (138 tests
  pass): contrast of text and accent colors in both themes, the light
  theme's button colors, and switching to Light and back in Settings,
  including after a restart. Checked in the Arabic web build: all 5 tabs,
  a Knowledge Card and Settings in light; dark looks the same as before.
- **Known limitations:** the web loading screen before the app starts is
  always dark.

## Quest variety and dark-mode buttons (after M9)

- **Built:** the third daily quest now alternates: a workout (or a
  self-test) one day, "Check in with yourself" the next (decision 39). Its
  Go button opens the check-in, and Back returns to Today. In dark mode,
  the "Add subject" button and selected chips use the app's deep blue and
  green instead of Material's default lilac and teal.
- **Tested:** `flutter analyze` (no issues), `flutter test` (143 tests
  pass): quests on even and odd days, the quests staying the same all day,
  the check-in quest being done by a check-in, its Go and Back buttons, and
  contrast of the button colors in both themes. Checked in the Arabic web
  build: Today, Study and Learn in dark.

## Weekly report (after M9)

- **Built:** a "This week" card at the top of Progress: XP, focus minutes,
  workouts, cards put into action and active days, each with last week's
  number and an up arrow when this week is higher (decision 40).
- **Tested:** `flutter analyze` (no issues), `flutter test` (146 tests
  pass): splitting 14 days into two weeks at the edges, workouts with too
  few sets not counting, a new user seeing zeros, and the card on Progress
  with the arrow only where this week is higher. Checked in the Arabic web
  build.

## My reflections (after M9)

- **Built:** a "My reflections" button on the Learn tab opens a page with
  every reflection written in a Knowledge Card's Reflect step, newest
  first, with the card's title, the date and the question it answered.
  Tapping one opens the card. Empty reflections are left out. No XP and no
  new table: it reads the saved card progress.
- **Tested:** `flutter analyze` (no issues), `flutter test` (149 tests
  pass): ordering and skipping empty reflections, opening the page from
  Learn with a saved reflection, and the empty message. Checked in the
  Arabic web build (button and empty page).

## Two more Knowledge Cards (23 total, after M9)

- **Built:** "Guess before you learn" (pretesting; Richland, Kornell and Kao
  2009, emerging) and "Learn it as if you will teach it" (Nestojko et al.
  2014, emerging), in English and Arabic, each with 3 questions, a study
  action and a reflection question. Sources checked on PubMed and by DOI.
- **Tested:** `flutter analyze` (no issues), `flutter test` (149 tests
  pass; the content test now expects 23 cards with unique ids and valid
  answers). Checked in the Arabic web build: search finds the card and it
  opens.

## Idea of the day (after M9)

- **Built:** an "Idea of the day" card on Today with one Knowledge Card's
  title and main idea; tapping it opens the card. Cards not done yet come
  first; once all are done, all take turns. It depends only on the date, so
  it stays the same all day. No XP for reading it.
- **Tested:** `flutter analyze` (no issues), `flutter test` (154 tests
  pass): same idea all day and a new one tomorrow, unfinished cards first,
  every card taking a turn once all are done, no cards, and opening the
  card from Today. Checked in the Arabic web build.

## Saved cards (after M9)

- **Built:** a bookmark button on every Knowledge Card saves it; the Learn
  tab has a "Saved (N)" filter that shows only saved cards, with a hint
  when none are saved. Saved ids live in app settings (key `savedCards`),
  so they are in backups and removed by "Reset all data".
- **Fixed:** "Reset all data" and "Restore from backup" now also reload the
  theme choice (before, the old theme stayed until the app restarted).
- **Tested:** `flutter analyze` (no issues), `flutter test` (157 tests
  pass): saving, unsaving and reading back after a restart; reset forgets
  saved cards and the theme (this test failed before the fix); saving from
  a card and filtering on Learn. Checked in the Arabic web build.

## Exam countdowns (after M9)

- **Built:** an "Exams" section on the Study tab: add an exam (name and
  date, 14 days ahead by default), see "Today", "Tomorrow" or "N days",
  soonest first, amber in the last week; delete with a confirmation.
  Past exams are hidden. New table, schema version 9 (decision 41).
- **Tested:** `flutter analyze` (no issues), `flutter test` (162 tests
  pass): days counted by calendar date, sorting and hiding past exams,
  saving/deleting and restoring from a backup, Arabic plural forms, the
  upgrade from version 1 creating the table, and adding and deleting an
  exam on the Study tab. Checked in the Arabic web build on a profile saved
  with schema 8: it upgraded, kept its data, and adding an exam works.
