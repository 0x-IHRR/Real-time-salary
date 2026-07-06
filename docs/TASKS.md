# Development Tasks: Real-Time Wages macOS Menu Bar App

## Milestone 0: Project Foundation

1. Create native Swift macOS app skeleton.
2. Configure app as menu bar utility with no Dock icon.
3. Add basic package/build script or Xcode project structure.
4. Add unit test target.
5. Add app metadata placeholders: bundle identifier, app name, version.
6. Add lightweight developer README with build and run commands.

Acceptance criteria:
- Project builds locally.
- Unit test target runs.
- App can launch as a macOS process.
- App metadata can be packaged into an `.app` bundle.

## Milestone 1: Earnings Engine

1. Define money and currency value types.
2. Define income period: monthly, yearly.
3. Define accrual mode: natural calendar, fixed average, workday.
4. Define display mode: natural time, work time.
5. Implement natural calendar accrual.
6. Implement fixed average accrual.
7. Implement workday accrual using work schedule.
8. Implement per-second, per-minute, and per-hour rate calculation.
9. Implement display rounding and precision rules.
10. Write unit tests with fixed dates and calendars.

Acceptance criteria:
- Given a fixed monthly income and fixed time, the engine returns deterministic earned values.
- February and 31-day months behave differently in natural calendar mode.
- Work-time mode respects configured workdays and lunch break.
- Tests cover day start, day end, lunch boundary, outside work hours, month boundary, and yearly input.

## Milestone 2: Local Settings and Store

1. Define income profile model.
2. Define display settings model.
3. Define work schedule model.
4. Define local app settings aggregate.
5. Implement JSON-backed local store in Application Support.
6. Add default settings.
7. Add load, save, and reset operations.
8. Add unit tests for persistence round trips.

Acceptance criteria:
- First launch creates usable defaults.
- Changes persist after restart.
- Corrupt settings fail gracefully and preserve a recoverable backup when practical.

## Milestone 3: Menu Bar Shell

1. Implement AppKit app delegate.
2. Create `NSStatusItem`.
3. Render menu bar title from app state.
4. Add compact and labeled title formats.
5. Add timer loop using display refresh settings.
6. Ensure no Dock icon through app metadata.
7. Add simple menu/popover action to open Settings or quit.

Acceptance criteria:
- Menu bar displays today's earned amount.
- Compact mode removes the Chinese label.
- Integer default display updates every second.
- App does not show a Dock icon when launched as bundled app.

## Milestone 4: Popover and Settings

1. Build popover summary UI.
2. Show precise earned amount and rate details.
3. Show active goal summary placeholder.
4. Add Settings window.
5. Implement income settings.
6. Implement display settings.
7. Implement work schedule settings.
8. Persist settings changes.

Acceptance criteria:
- User can change income amount and period.
- User can switch labeled/compact menu bar text.
- User can change decimal precision and refresh frequency.
- User can switch natural-time and work-time modes.
- User can configure workdays, work hours, and lunch break.

## Milestone 5: Currency Engine

1. Define exchange-rate provider interface.
2. Implement same-currency conversion.
3. Implement cached exchange-rate snapshot model.
4. Implement Frankfurter provider behind interface.
5. Add daily refresh policy.
6. Add offline/stale cache behavior.
7. Add currency settings UI.
8. Add tests using fake provider.

Acceptance criteria:
- Salary currency and display currency can differ.
- Same-currency mode works without network.
- Cross-currency mode uses cached rates.
- Provider failure does not crash or block salary display.
- Salary amount is never sent to exchange-rate provider.

## Milestone 6: Goal Engine

1. Define goal model.
2. Define goal periods: daily, weekly, monthly, cumulative.
3. Define one-time and repeating goal behavior.
4. Define backfill policies: merged, complete, recent-only.
5. Implement deterministic trigger identity.
6. Implement trigger evaluation.
7. Implement duplicate prevention against history.
8. Implement startup backfill evaluator.
9. Add tests for one-time, repeating, period boundaries, and backfill.

Acceptance criteria:
- A one-time goal triggers once.
- A repeating daily goal triggers once per threshold index.
- Startup backfill can merge missed repeated triggers.
- Duplicate trigger IDs prevent repeated Reminder creation.

## Milestone 7: Reminders Integration

1. Define Reminder service protocol.
2. Implement EventKit Reminder service.
3. Request permission only when needed.
4. Create Reminder title and notes from user-defined action.
5. Support reminder timing: immediate, today later, fixed time, no notification.
6. Record Reminder creation success or failure.
7. Add settings UI for Reminder action.
8. Add tests with fake Reminder service.

Acceptance criteria:
- Goal trigger can create a macOS Reminder after authorization.
- Permission denial is handled gracefully.
- Reminder content matches user-authored configuration.
- Duplicate goal trigger does not create duplicate Reminder.

## Milestone 8: Effects and Quiet Mode

1. Define effect style model.
2. Implement restrained default effect.
3. Implement minimal silent effect.
4. Add placeholder architecture for celebration and ritual styles.
5. Add goal-level effect selection.
6. Add global quiet mode.
7. Ensure effects do not block core calculation.

Acceptance criteria:
- Goal completion can show a restrained effect.
- User can disable or minimize effects.
- Quiet mode prevents intrusive visual feedback.

## Milestone 9: History and Startup Reliability

1. Store daily snapshots.
2. Store goal trigger records.
3. Store Reminder creation records.
4. Add last-processed timestamp.
5. Run startup backfill after settings load.
6. Add login launch toggle.
7. Add manual "process missed goals" diagnostic action for development.

Acceptance criteria:
- App records meaningful events without writing every second.
- Restart does not lose missed goal processing.
- Default backfill creates merged reminders for repeated goals.
- Login launch setting can be toggled where supported.

## Milestone 10: Packaging and QA

1. Add app bundle build script if using Swift Package skeleton.
2. Add release build command.
3. Add app icon placeholder.
4. Add permissions usage descriptions.
5. Add manual QA checklist.
6. Test fresh install.
7. Test offline launch.
8. Test denied Reminders permission.
9. Test compact menu bar mode.
10. Test sleep/restart backfill.

Acceptance criteria:
- A tester can run the packaged app.
- The app behaves as a menu bar utility.
- Core calculation and goal tests pass.
- Known MVP limitations are documented.

## v1.1 Candidates

1. macOS Shortcuts integration.
2. iCloud sync.
3. Achievement badges generated from event history.
4. Richer effect packs.
5. Lightweight meeting-cost mode.
6. More advanced work schedules.
7. Specific Reminders list selection.
8. Mac App Store submission hardening.
