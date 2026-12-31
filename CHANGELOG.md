# Changelog

All notable commit-by-commit progressions for this project are documented in this file (most recent first).

---

## [a09f73e] - 2026-12-31 18:10:53 IST

- **Progression**: `f9d617e` --> `89a7848` --> `a09f73e`
- **Old Commit Hash**: `f9d617e` (changelog commit: `89a7848`)
- **New Commit Hash**: `a09f73e`
- **Timestamp (IST)**: `2026-12-31 18:10:53 IST`
- **Commit Message**: `add achievements and streaks`

### Progression Summary
Added a learning streak and badge model that tracks active days, consecutive streaks, and nine achievement milestones.
Persisted progress per account with SharedPreferences and recorded activity from daily words, bookmarks, quizzes, and challenges.
Built a Streak and achievements screen with a seven-day strip, badge progress, unlock dates, and filters, linked from Home and Profile.
Updated README documentation and widget coverage for streak calculation, badge unlocking, and filtering.

### Keylogger Report
The newest log `2026-12-31__18-05-28.log` records the next profile-screen prompt typed after this work.
The earlier log `2026-12-31__17-20-35.log` captures prompt 29 requesting the streak and achievement system plus README update.
It also records `git add .`, `git commit -m 'add achievements and streaks'`, and `git push origin main`.
The transcript matches the committed streak service, achievements screen, Home integration, tests, README, and log changes.

---

## [f9d617e] - 2026-12-31 17:56:00 IST

- **Progression**: `d4008e6` --> `021e4b6` --> `f9d617e`
- **Old Commit Hash**: `d4008e6`
- **New Commit Hash**: `f9d617e`
- **Timestamp (IST)**: `2026-12-31 17:56:00 IST`
- **Commit Message**: `add daily learning challenge`

### Progression Summary
Added a dedicated daily learning challenge with three vocabulary words and three practice questions.
Integrated challenge completion with Home daily-activity progress and learning-history entries.
Added immediate answer feedback, final scoring, restart support, and Home card completion tracking.
Updated widget coverage and README documentation for the challenge workflow.

### Keylogger Report
The newest log records the prompt requesting a daily learning challenge and the implementation follow-through.
It also captures the add, commit, and push commands used for the feature progression.
The transcript matches the committed challenge screen, Home integration, test, README, and log changes.
No unrelated application behavior or configuration is represented in this commit.

---

## [d4008e6] - 2026-12-31 17:47:00 IST

- **Progression**: `1adaba4` --> `d4008e6`
- **Old Commit Hash**: `1adaba4`
- **New Commit Hash**: `d4008e6`
- **Timestamp (IST)**: `2026-12-31 17:47:00 IST`
- **Commit Message**: `add learning history`

### Progression Summary
Replaced the placeholder history screen with a searchable learning-history experience.
Added Profile access to revisit studied daily words, saved vocabulary words, and completed quiz activities.
Recorded daily-word learning and quiz completions in session history for later review.
Updated widget coverage and README documentation for the learning-history workflow.

### Keylogger Report
The newest log captures the prompt requesting a learning history screen and the repository implementation steps.
It also records the staged-file pre-flight, the `git add .` request, and the `add learning history` commit command.
The transcript matches the committed history, Profile integration, test, README, and keylogger file changes.
No unrelated application or configuration behavior was included in this commit.

---

## [a2b4a70] - 2026-12-10 23:51:22 IST

- **Progression**: `a46535e` --> `57bde24` --> `a2b4a70`
- **Old Commit Hash**: `a46535e`
- **New Commit Hash**: `a2b4a70`
- **Timestamp (IST)**: `2026-12-10 23:51:22 IST`
- **Commit Message**: `chore(template): single-copy agent layout and 5-step build prompt`

### Progression Summary
Removed the duplicate root .agents/, keylogger/ and .opencode/commands copies so setup/ is the single home for the agent.
Added a root opencode.json that registers the nested skill, loads setup/AGENTS.md and defines /commit from setup/COMMIT_COMMAND.md.
Renamed the app folder SRC/ to Source-Code/ and rewrote PROMPT.md as a five-step build plan with commit checkpoints, screenshots, APK and AAB output.
Deleted the 53.63 MB apk/app-release.apk artifact and repointed setup docs, SKILL.md and update_changelog.py to setup/ paths.

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-10__22-20-26.log (6.8 KB) covers this session in VS Code on application-02.
It records the OpenCode chat asking which files matter, the request to stop duplicating the agent, and the SRC to Source-Code rename.
It also shows edits to PROMPT.md, README.md and COMMIT_COMMAND.md, plus typing /commit.
A newer log, 2026-12-10__23-00-00.log, is empty, and no root keylogger/ logs exist because that folder was removed.

---

## [a46535e] - 2026-12-10 22:34:40 IST

- **Progression**: `None (Initial Commit)` --> `a46535e`
- **Old Commit Hash**: `None (Initial Commit)`
- **New Commit Hash**: `a46535e`
- **Timestamp (IST)**: `2026-12-10 22:34:40 IST`
- **Commit Message**: `first commit on the opencode`

### Progression Summary
Added the commit-progression-changelog-builder skill and the /commit slash command.
Documented the mandatory two-commit changelog workflow in AGENTS.md and PROMPT.md.
Promoted the keylogger to keylogger/ with logs/.gitkeep tracked and binaries/logs ignored.
Captured the initial project template (docs, assets, APK) in the repository's first commit.

### Keylogger Report
keylogger/Windows/logs/ contains only .gitkeep; no promoted-keylogger .log exists for this session.
The active keylogger is klog_main.exe (pid 11636) running from setup/keylogger/Windows/, writing to setup logs.
Its newest log, 2026-12-10__22-20-26.log, records the VS Code edits and git add/commit typing behind this commit.
No root-path keylog matched this commit; start the promoted keylogger/Windows copy to populate that folder.

---
