# Design Plan: Real-Time Wages MVP

## MVP Promise

The MVP must be a usable native macOS menu bar app, not just a calculation library. A user should be able to:

1. Launch the app as a menu bar utility without a Dock icon.
2. Configure income used for calculation.
3. See today's earned amount update in the menu bar.
4. Switch between natural-time and work-time display modes.
5. Configure display compactness, precision, refresh interval, and currencies.
6. Configure normal work hours and lunch break.
7. Create at least one goal.
8. Have the app evaluate goal progress locally.
9. Automatically create a Reminders item when a configured goal is reached and permission is available.
10. See local history for goal triggers and Reminder creation results.

## Product Shape

### Always-On Surface

The menu bar is the primary surface. It should stay short:

- Default: `今日已赚 ¥128`
- Compact: `¥128`

The value updates according to user-selected refresh frequency.

### Popover/Menu Surface

For the MVP SwiftPM app skeleton, use a native status menu rather than a custom popover first. The menu must expose:

- Precise today's earned amount.
- Hourly equivalent.
- Active goal progress summary.
- Settings.
- Quit.

This is acceptable for MVP because the status menu is native, lightweight, and validates the menu bar product loop. A richer SwiftUI popover can replace it after the domain modules stabilize.

### Settings Window

Use a native SwiftUI settings window hosted from AppKit. It should include sections for:

- Income.
- Display.
- Work schedule.
- Goal.
- History and permissions.

The first version can support one active goal. The data model should support multiple goals so the next iteration does not require redesign.

## Technical Shape

### Deep Modules

1. Earnings Engine
   - Calculates earned amounts and rates.
   - Owns calendar and work-time math.

2. Currency Engine
   - Converts display amounts.
   - Uses cache and provider abstraction.
   - Does not send salary amounts to providers.

3. Goal Engine
   - Evaluates one-time and repeating goals.
   - Generates deterministic trigger IDs.
   - Handles startup backfill.

4. Local Store
   - Persists settings and history as JSON.
   - Keeps data local.

5. Reminder Service
   - Wraps EventKit behind a protocol.
   - Allows fake testing.

6. App Model
   - Coordinates timer, settings, calculations, goals, reminders, history, and UI.

## Data Plan

Persist one app state document in Application Support:

- settings
- exchangeRateSnapshot
- history

Settings include:

- incomeProfile
- displaySettings
- workSchedule
- currencySettings
- goals
- loginLaunchPreferred
- quietMode

History includes:

- goalTriggerRecords
- reminderCreationRecords
- dailySnapshots
- lastProcessedAt

## MVP Scope

### Included

- Swift native menu bar app.
- No Dock icon when bundled.
- Local JSON persistence.
- Natural calendar, fixed average, and workday accrual.
- Natural-time and work-time display modes.
- Workdays, work hours, lunch break.
- Salary and display currencies.
- Daily cached exchange-rate provider abstraction.
- One or more goals in data model.
- One editable goal in MVP UI.
- One-time and repeating goal logic in core.
- Daily, weekly, monthly, cumulative goal periods.
- Merged, complete, recent-only backfill policies in core.
- EventKit Reminders integration.
- Restrained overlay effect for goal completion.
- Unit tests for core behavior.
- Manual checklist.
- Independent subagent test review before completion.

### Deferred

- Rich SwiftUI popover replacement for status menu.
- Multiple-goal management UI.
- Advanced effect editor.
- iCloud sync.
- Tax calculations.
- Real money transfer.
- Shortcut integration.
- Full analytics dashboard.
- Mac App Store hardening and notarization.

## Loop Engineering Execution

Use a tight loop:

1. Define a behavior.
2. Add or update tests where the behavior is core logic.
3. Implement the smallest vertical slice.
4. Run tests/build.
5. Integrate into app UI.
6. Run the checklist.
7. Ask an independent subagent to test-review the result.
8. Fix findings.

## Completion Checklist

- [ ] Git repository initialized.
- [ ] Design Plan written.
- [ ] MVP app builds.
- [ ] Unit tests pass.
- [ ] `.app` bundle builds.
- [ ] Bundle Info.plist has `LSUIElement = true`.
- [ ] Menu bar title renders earned amount.
- [ ] Settings can edit income and display options.
- [ ] Settings can edit work schedule.
- [ ] Goal engine evaluates one-time and repeating goals.
- [ ] Goal trigger can request Reminder creation through protocol.
- [ ] EventKit implementation exists behind protocol.
- [ ] History records trigger and reminder results.
- [ ] Exchange-rate provider abstraction exists and is tested with fake data.
- [ ] No salary amount is sent to exchange-rate provider.
- [ ] Subagent test review completed.
- [ ] Findings from subagent review resolved or explicitly accepted with reason.
