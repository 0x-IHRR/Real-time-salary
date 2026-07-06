# Technical Design: Real-Time Wages macOS Menu Bar App

## Goals

- Build a native macOS menu bar utility.
- Keep memory and CPU usage low enough for a constantly running app.
- Keep salary data local in MVP.
- Isolate calculation and automation rules into testable modules.
- Avoid architecture choices that would block future Mac App Store distribution.

## Platform Direction

Use Swift with AppKit and SwiftUI.

Rationale:
- AppKit provides mature menu bar support through `NSStatusItem`.
- SwiftUI is suitable for Settings and popover content where native controls are useful.
- `LSUIElement` can make the app behave as an agent app without Dock presence.
- `EventKit` can create Reminders with user permission.
- `SMAppService` supports login-item registration on modern macOS.

Primary references:
- Apple `NSStatusItem`: https://developer.apple.com/documentation/AppKit/NSStatusItem
- Apple `LSUIElement`: https://developer.apple.com/library/archive/documentation/General/Reference/InfoPlistKeyReference/Articles/LaunchServicesKeys.html
- Apple EventKit reminders guide: https://developer.apple.com/documentation/eventkit/creating-events-and-reminders
- Apple `EKReminder`: https://developer.apple.com/documentation/eventkit/ekreminder
- Apple `SMAppService`: https://developer.apple.com/documentation/servicemanagement/smappservice
- Frankfurter exchange-rate API: https://frankfurter.dev/

## Minimum macOS Target

Recommended MVP target: macOS 13+.

Reason:
- Keeps compatibility reasonably broad.
- Allows modern ServiceManagement login-item APIs.
- Avoids spending MVP time on legacy launch-item handling.

If future distribution requires older macOS support, the login-start module should be the first place to revisit.

## Architecture Overview

Use a small native app shell around deep, testable domain modules.

```mermaid
flowchart TD
    MenuBar["Menu Bar Status Item"] --> AppState["App State"]
    Popover["Popover UI"] --> AppState
    Settings["Settings Window"] --> AppState
    AppState --> Earnings["Earnings Engine"]
    AppState --> Goals["Goal Engine"]
    AppState --> Currency["Currency Engine"]
    AppState --> Store["Local Store"]
    Goals --> Reminders["Reminder Service"]
    Currency --> Rates["Exchange Rate Provider"]
    AppState --> Effects["Effect Presenter"]
    AppState --> Login["Login Item Service"]
```

## Deep Modules

### 1. Earnings Engine

Purpose:
Calculate earned amount for a point in time.

Inputs:
- Income amount.
- Income period: monthly or yearly.
- Salary currency.
- Display currency.
- Accrual mode: natural calendar, fixed average, workday.
- Display mode: natural time or work time.
- Work schedule.
- Clock and calendar.
- Exchange rate snapshot.

Outputs:
- Earned amount for today.
- Earned amount for current week, month, year, and cumulative period where needed.
- Per-second, per-minute, and per-hour rates.
- Display-ready values after currency conversion.

Why this is a deep module:
It hides calendar math, work schedule math, precision choices, and currency conversion behind a simple calculation interface. This should be one of the most tested modules.

### 2. Work Schedule Module

Purpose:
Represent normal work time without becoming a shift scheduler.

Inputs:
- Workdays.
- Start time.
- End time.
- Optional lunch break start/end.

Outputs:
- Whether a time is inside configured work time.
- Number of work seconds elapsed in a day.
- Total work seconds in a day or period.

Explicit non-goals:
- Holidays.
- Leave.
- Overtime.
- Rotating shifts.
- Country-specific calendars.

### 3. Currency Engine

Purpose:
Convert between salary currency and display currency without leaking salary amounts.

Inputs:
- Source currency.
- Target currency.
- Amount.
- Cached rate table.

Behavior:
- Same-currency conversion returns the input amount.
- Cross-currency conversion uses the latest valid cached rate.
- If the cache is stale but available, show converted values with stale-rate metadata.
- If no rate is available, fall back to salary currency and surface a non-blocking warning.

Exchange-rate strategy:
- Use a provider interface.
- MVP provider can use Frankfurter because it is public, open-source, and requires no API key at time of review.
- Refresh at most daily by default.
- Never send user salary or target amounts to the provider. Request only currency-pair rate data.

### 4. Goal Engine

Purpose:
Evaluate one-time and repeating goals, create trigger events, and prevent duplicates.

Goal fields:
- Goal type: saving, reward, achievement.
- Trigger amount.
- Trigger period: daily, weekly, monthly, cumulative.
- Repeat mode: one-time or repeating.
- Reminder action configuration.
- Effect style configuration.
- Backfill policy.
- Enabled/disabled.

Outputs:
- Trigger events.
- Backfill summaries.
- Display progress for active goals.

Duplicate prevention:
- Each trigger receives a deterministic trigger identity derived from goal ID, period, threshold index, and trigger window.
- The history store records trigger identities.
- A trigger is processed only once.

Backfill policies:
- Merged summary, default.
- Complete backfill.
- Recent-only backfill.

### 5. Reminder Service

Purpose:
Create macOS Reminders for goal actions while containing permission and system integration details.

Behavior:
- Request Reminders access only when the user enables a Reminder action or when the first Reminder needs to be created.
- Use default Reminders list unless the user later selects a specific list.
- Write user-authored reminder title and notes.
- Support due timing: immediate, today later, fixed time, or no notification.
- Return structured success/failure results for history.

Implementation note:
Wrap EventKit behind a protocol so tests can verify intended reminder content without writing real system reminders.

### 6. Effect Presenter

Purpose:
Show goal-completion feedback without entangling visual effects with goal rules.

Effect styles:
- Restrained system style, default.
- Celebration style.
- Goal ritual style.
- Minimal silent style.
- Custom style settings.

MVP implementation:
- Start with a lightweight overlay window or centered panel effect.
- Avoid GPU-heavy or long-running animations in default mode.
- Include a "quiet mode" path for meetings and screen sharing.

### 7. Local Store

Purpose:
Persist local-only app state.

Data categories:
- User settings.
- Income profile.
- Currency settings and cached rates.
- Work schedule.
- Goals.
- Trigger history.
- Reminder creation history.
- Lightweight daily snapshots.

Recommended MVP persistence:
- Use `Codable` JSON or SQLite-backed storage for early velocity.
- Keep a repository interface so the persistence mechanism can later move to SwiftData or CloudKit-backed sync.

Decision:
Start with JSON files in Application Support for the skeleton and early MVP. Move to SwiftData only if data relationships become complex enough to justify it.

### 8. App State and Timer Loop

Purpose:
Coordinate time updates and UI refresh.

Behavior:
- Maintain a central observable app model.
- Use a timer based on user refresh settings.
- Default to one-second refresh for menu bar integer display.
- Avoid network calls or disk writes on every tick.
- Compute display state in memory.
- Write history on meaningful events, not every second.

### 9. Menu Bar and Settings UI

Menu bar:
- Shows `今日已赚 ¥128` by default.
- Compact mode can show only `¥128`.
- Uses short strings to avoid menu bar crowding.

Popover:
- Current earned value.
- Precise value.
- Income rate details.
- Active goal progress.
- Quick pause or quiet controls.
- Settings entry.

Settings:
- Income.
- Display and currency.
- Work time.
- Goals.
- Effects.
- Reminders and permissions.
- Privacy.
- Login launch.

## Data Model Sketch

### IncomeProfile

- amount
- period: monthly or yearly
- salaryCurrency
- accrualMode
- displayMode

### DisplaySettings

- showLabel
- labelText
- decimalPlaces
- refreshInterval
- compactMode
- displayCurrency

### WorkSchedule

- enabledWeekdays
- startTime
- endTime
- lunchBreakEnabled
- lunchStart
- lunchEnd

### Goal

- id
- name
- kind
- triggerAmount
- period
- isRepeating
- reminderAction
- effectStyle
- backfillPolicy
- enabled

### ReminderAction

- enabled
- titleTemplate
- noteTemplate
- timing
- fixedTime
- listIdentifier

### GoalTriggerRecord

- triggerId
- goalId
- triggeredAt
- periodStart
- periodEnd
- thresholdIndex
- reminderResult

### ExchangeRateSnapshot

- baseCurrency
- rates
- fetchedAt
- provider
- staleAfter

## Privacy and Security

- Store salary and goal data locally.
- Do not create an account system in MVP.
- Do not upload salary amount, target amount, history, or goal text.
- Exchange-rate requests should include currencies only.
- Clearly explain Reminders permission before requesting it.
- Keep logs free of salary amounts unless the user explicitly exports diagnostics.

## Reliability Rules

- App should recommend login launch.
- On startup, evaluate missed goals since the last processed timestamp.
- Repeating goals default to merged backfill.
- Duplicate trigger IDs prevent Reminder spam.
- Denied Reminders permission should not break earning display.
- Network failures should not break same-currency calculation.
- Stale exchange rates should not block the app.

## Distribution

MVP:
- Small-scale direct distribution.
- Package as a `.app` or DMG.
- Hardened runtime and notarization should be added before external testers.

Future:
- Mac App Store path remains possible if sandbox, permission prompts, and local storage are kept clean.

## Testing Strategy

Unit tests:
- Earnings Engine.
- Work Schedule Module.
- Currency Engine.
- Goal Engine.
- Backfill and duplicate prevention.
- Reminder Service protocol behavior with fake store.
- Local Store read/write migrations once persistence stabilizes.

Integration tests:
- Startup backfill from stored settings and history.
- Exchange-rate stale cache flow.
- Goal reached to Reminder request flow using a fake Reminder service.

Manual QA:
- Menu bar display length and compact mode.
- No Dock icon behavior.
- Reminders permission allowed, denied, and revoked.
- Sleep/restart backfill.
- Offline launch.
- Exchange-rate provider failure.
- Login launch toggle.
- Effects in normal, quiet, and screen-sharing-safe settings.

## Risks

- Calendar math can produce subtle off-by-one and timezone bugs.
- Reminder permission behavior can vary by macOS version and user settings.
- Exchange-rate providers can change terms, rate limits, or availability.
- Full-screen effects can feel intrusive if defaults are too loud.
- Work-time mode can become a scheduling product if scope expands.

## Reversal Conditions

- If users primarily ask for tax accuracy, reconsider the "user-provided calculation income" decision.
- If many users want real saving automation, consider Shortcuts integration before any financial API.
- If users need multiple Macs early, prioritize iCloud sync after the local MVP is stable.
- If menu bar space becomes the top complaint, make compact mode default.
- If Reminders automation feels too intrusive, shift default behavior to confirmation before creation.
