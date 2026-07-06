# MVP QA Checklist

## Automated

- [x] `swift test`
- [x] `swift build`
- [x] `./scripts/build-app.sh`
- [x] `plutil -p .build/app/RealTimeWages.app/Contents/Info.plist`

## Bundle

- [x] `.app` bundle is created at `.build/app/RealTimeWages.app`.
- [x] `LSUIElement` is `true`.
- [x] `NSRemindersUsageDescription` is present.
- [x] `.build/` artifacts are ignored by git.

## Core Behavior

- [x] Natural calendar monthly accrual uses real month length.
- [x] Fixed average monthly accrual uses 30 days.
- [x] Work-time mode excludes lunch break.
- [x] Same-currency display does not need exchange-rate data.
- [x] Cross-currency conversion uses cached rates.
- [x] Missing exchange rate fails explicitly.
- [x] Exchange-rate provider interface requests currencies only, not salary amount.
- [x] One-time goals trigger once.
- [x] Repeating goals can merge missed thresholds.
- [x] Merged repeating goals do not repeat after represented IDs are recorded.
- [x] Recent-only backfill does not repeat after the latest represented ID is recorded.
- [x] Reminder request templates render user-authored content.
- [x] Disabled Reminder action creates no request.
- [x] Local store saves and loads app document.

## App Behavior

- [x] Menu bar title renders today's earned amount.
- [x] Status menu shows precise summary and first-goal summary.
- [x] Settings window opens from the status menu.
- [x] Settings can edit income profile.
- [x] Settings can edit display options.
- [x] Settings can edit work schedule days, hours, and lunch break.
- [x] Settings can edit first goal.
- [x] Settings can save local data.
- [x] Login launch preference has an explicit apply action.
- [x] Goal evaluation can request Reminder creation through protocol.

## UI Redesign

- [x] Menu bar interaction opens a SwiftUI dashboard popover instead of a plain text menu.
- [x] Menu bar title defaults to compact amount-only display.
- [x] Dashboard popover uses a compact control-center layout with top icon, horizontal tabs, single active panel, and footer actions.
- [x] Dashboard uses icon rail controls for earnings, goals, reminders, settings, and quit.
- [x] Dashboard uses metric cards for earned amount, goal progress, reminder state, and mode state.
- [x] Settings uses an icon-first sidebar instead of a long single form.
- [x] Icon-only controls include help/accessibility labels in code.
- [x] Redesign uses local SwiftUI/AppKit components and no new heavy UI dependency.

## Independent Review

- [x] Subagent test review completed.
- [x] High-severity findings resolved before completion.
