# Grill: macOS Real-Time Wages Menu Bar App
Date: 2026-07-06

## Intent
Design a native macOS menu bar app that gives users a lightweight, delightful "real-time wage" feeling. The core product is a work-reward dashboard: users see today's earned amount ticking in the menu bar, configure income and currency display, set money goals, trigger tasteful full-screen effects, and automatically create Reminders when configured goals are reached.

## Constraints
- Must be macOS native.
- Must not show a Dock icon; the primary surface is the menu bar.
- Must stay lightweight and avoid memory-heavy stacks such as Electron.
- Must support monthly and yearly income inputs.
- Must support daily, weekly, monthly, yearly, and cumulative views/rules where appropriate.
- Must support multiple currencies and currency conversion without sending salary amounts to a third party.
- Must support automatic Reminders creation for user-defined money goals.
- Must keep salary and goal data local for MVP.
- Must be suitable for small-scale distribution first, while not blocking a future Mac App Store path.

## Key decisions
- Decision: Use the "work-reward dashboard" positioning. Reason: the strongest first-use feeling is watching money accumulate in the menu bar. Alternative considered: a full financial planner or time-management app.
- Decision: Default the menu bar display to today's earned amount. Reason: it resets daily, grows visibly, and fits the "countdown-like" mental model. Alternative considered: monthly earned, per-second wage, or target progress.
- Decision: Default to natural-time accrual, while allowing work-time mode. Reason: monthly and yearly salary psychologically accrues even outside working hours, but work-time mode is useful for time value. Alternative considered: only work-time calculation.
- Decision: Let users input "income used for calculation" rather than computing tax. Reason: tax, benefits, and withholding rules vary too much and would make the app heavy. Alternative considered: tax calculator.
- Decision: Support salary currency and display currency separately. Reason: some users earn in one currency and think in another. Alternative considered: currency symbol only.
- Decision: Use low-frequency exchange-rate refresh with local cache. Reason: the app needs salary ticking, not live FX trading. Alternative considered: real-time API calls.
- Decision: Use automatic Reminders creation for user-defined goals. Reason: the user has already defined the action, amount, and destination; automatic creation executes that intent without touching money. Alternative considered: manual confirmation or real transfer.
- Decision: Support one-time and repeating goals, with repeating as an advanced option. Reason: one-time goals are easy to understand; repeating goals are powerful but can become noisy. Alternative considered: one-time only.
- Decision: Make repeated-goal periods configurable: daily, weekly, monthly, or cumulative. Reason: saving habits vary by user. Alternative considered: always daily.
- Decision: Make full-screen effects configurable, defaulting to restrained system-like effects. Reason: celebration creates delight, but default behavior must be meeting-safe. Alternative considered: always playful effects.
- Decision: Use Swift native macOS implementation. Reason: menu bar, Reminders permission, no Dock icon, login item, low memory, and future App Store compatibility are all better served by Apple-native APIs. Alternative considered: Electron, Tauri, or web UI inside a native shell.
- Decision: Use menu bar + popover + Settings window. Reason: the menu bar is for quick glance and action; settings need more space. Alternative considered: popover-only UI.
- Decision: Store MVP data locally, with a model that does not block future iCloud sync. Reason: salary data is sensitive and trust matters. Alternative considered: account-based cloud sync.
- Decision: Store lightweight history only. Reason: goals and reminders need traceability, but full analytics would turn the product into a finance dashboard. Alternative considered: no history or complete historical reports.
- Decision: Keep time-value and meeting-cost modes out of MVP. Reason: they split the product into time tracking. Alternative considered: standalone timer modes.
- Decision: Default goal templates around saving. Reason: saving creates a useful behavior loop beyond entertainment. Alternative considered: consumption or achievement-only goals.
- Decision: Recommend login launch and startup backfill. Reason: a menu bar utility should be present reliably, but missed goal triggers should be recoverable. Alternative considered: only trigger while running.
- Decision: Backfill repeated goals with a merged reminder by default. Reason: strict backfill can flood Reminders after downtime. Alternative considered: complete backfill or last-only backfill.

## Surfaced assumptions
- "Real-time wages" is primarily an emotional feedback product, not a payroll-accuracy product.
- The user wants the first version to feel native, restrained, and trustworthy, with playful moments available by explicit choice.
- "Automatic saving" should mean automatic creation of a reminder, not movement of money.
- Currency conversion is a display convenience, not a financial-grade quote system.
- Work-time mode is valuable, but natural-time accrual should remain the default because the product starts from monthly/yearly salary.

## Open questions
- Exact app name and branding.
- Minimum supported macOS version.
- Whether the first skeleton should be Swift Package based or Xcode project based.
- Which exchange-rate provider should be the production default after terms and reliability review.
- Whether future Mac App Store distribution is a hard requirement or just a design guardrail.

## Out of scope
- Real bank transfer or payment API integration.
- Tax, social security, retirement, bonus, or benefits calculation.
- Full financial planning dashboard.
- Complete gamification system with badges, rankings, or levels.
- Complex shift scheduling, holidays, leave, and overtime management.
- Account-based cloud sync or custom backend.
