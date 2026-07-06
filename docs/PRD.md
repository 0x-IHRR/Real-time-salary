# PRD: Real-Time Wages macOS Menu Bar App

## Problem Statement

Knowledge workers and salaried employees often understand their salary only as a monthly or annual number. That number is too abstract to create daily motivation, emotional reward, or useful small saving actions. Existing salary calculators are static, and personal finance tools are usually too heavy for the simple feeling of "I am earning money right now."

The user wants a native macOS menu bar app that turns salary into a lightweight, always-visible, real-time earning signal. The app should feel like a tasteful countdown or progress indicator in the menu bar, not like a full finance dashboard. It should help users feel today's earned money accumulating, celebrate meaningful thresholds, and turn selected thresholds into automatic Reminders for saving or reward actions.

## Solution

Build a native macOS menu bar utility that shows today's earned amount as a live menu bar value. Users configure an income amount used for calculation, choose an income period, choose salary and display currencies, and select whether the primary calculation uses natural time or work time.

The app runs without a Dock icon. Clicking the menu bar item opens a compact popover with the current earned amount, precision details, goal progress, and quick actions. More complex configuration happens in a Settings window.

The MVP supports user-defined goals. A goal can be one-time or repeating, can use a daily, weekly, monthly, or cumulative trigger period, can show a chosen effect style when reached, and can automatically create a macOS Reminder based on user-authored content. The app does not transfer money, compute tax, upload salary data, or require an account.

## User Stories

1. As a salaried Mac user, I want to enter my monthly income, so that I can see how much I have earned today.
2. As a salaried Mac user, I want to enter my annual income, so that I can use the app even if I think in yearly compensation.
3. As a user, I want the app to describe the amount as "income used for calculation," so that I can choose whether to enter gross pay, net pay, or another personal estimate.
4. As a user, I want today's earned amount to appear in the menu bar, so that I can glance at it without opening a full app.
5. As a user, I want the app to hide its Dock icon, so that it behaves like a lightweight menu bar utility.
6. As a user, I want the menu bar text to optionally include "今日已赚," so that I can choose between clarity and compactness.
7. As a user with limited menu bar space, I want a compact mode that shows only the amount, so that the app does not crowd my menu bar.
8. As a user, I want to choose the number of decimal places in the menu bar amount, so that the display can be calm or precise.
9. As a user, I want the menu bar amount to update live, so that it feels like money is accumulating in real time.
10. As a user, I want to choose the refresh frequency, so that I can balance real-time feeling and visual calmness.
11. As a user, I want the default menu bar value to show an integer amount refreshed every second, so that it feels alive without visual noise.
12. As a user, I want the popover to show a more precise value, so that I can inspect the exact calculation when I care.
13. As a user, I want to see per-second, per-minute, and per-hour values in the popover, so that I can understand my income rate.
14. As a user, I want the default calculation to use natural time, so that my monthly or yearly salary feels like it accrues continuously.
15. As a user, I want to switch the primary display to work-time mode, so that I can understand what my active work time is worth.
16. As a user, I want to define workdays, start time, end time, and lunch break, so that work-time mode fits a normal schedule.
17. As a user, I want to keep natural-time mode as the default, so that the app stays focused on salary accrual rather than time tracking.
18. As a user, I want advanced accrual rules, so that I can choose natural calendar allocation, fixed average allocation, or workday allocation.
19. As a user, I want natural calendar allocation to be the default, so that each calendar month and year is handled realistically.
20. As a user, I want to choose my salary currency, so that the app understands what currency my income is in.
21. As a user, I want to choose my display currency, so that I can view earnings in a currency that feels meaningful to me.
22. As a user, I want exchange rates to update automatically at a low frequency, so that cross-currency display works without constant network calls.
23. As a privacy-conscious user, I want exchange-rate requests to avoid sending salary or goal amounts, so that my income stays private.
24. As a user, I want the app to work offline using cached exchange rates, so that the menu bar value remains available without network access.
25. As a user, I want to manually refresh exchange rates, so that I can update the cache when I need to.
26. As a user, I want to create a saving goal, so that earning a threshold can trigger a useful action.
27. As a user, I want a saving goal template like "赚到 ¥500 后，提醒我存 ¥100 到旅行基金," so that configuration feels natural.
28. As a user, I want reward and achievement goal templates as alternatives, so that the app can also support fun or celebratory use cases.
29. As a user, I want saving goals to be the default template, so that the app nudges useful behavior rather than only consumption.
30. As a user, I want a goal to be one-time by default, so that the app does not create repeated reminders unexpectedly.
31. As a user, I want to mark a goal as repeating, so that the app can support recurring saving rules.
32. As a user, I want repeating goals to use daily, weekly, monthly, or cumulative periods, so that the rule matches my habit.
33. As a user, I want repeated goal backfill to merge missed triggers by default, so that I do not get flooded with reminders after the app was closed.
34. As a user, I want to choose the backfill behavior for repeated goals, so that I can prefer full accuracy, merged reminders, or recent-only reminders.
35. As a user, I want a goal to automatically create a macOS Reminder when reached, so that the app turns earning into action.
36. As a user, I want to write the reminder title and note myself, so that automatic reminder creation executes my own intent.
37. As a user, I want to choose when the Reminder should notify me, so that goal completion does not interrupt me at a bad time.
38. As a user, I want the default reminder notification time to be evening, so that money actions happen outside focused work time.
39. As a user, I want an option to create a reminder without a notification, so that it appears in Reminders without interrupting me.
40. As a user, I want the app to request Reminders permission only when needed, so that permission prompts feel understandable.
41. As a user, I want the app to handle denied Reminders permission gracefully, so that goal completion still shows a local notification or in-app state.
42. As a user, I want the app to record when a Reminder was created, so that I can verify what the app did.
43. As a user, I want the app to avoid duplicate Reminder creation, so that a calculation bug or restart does not spam Reminders.
44. As a user, I want the app to support login launch, so that the menu bar value is available after restart.
45. As a user, I want the app to check missed goals at startup, so that goals are not lost when my Mac was asleep or the app was closed.
46. As a user, I want the app to store my salary and goal data locally for MVP, so that I do not need an account and my income remains private.
47. As a user, I want the data model to allow future iCloud sync, so that multi-Mac support can be added later.
48. As a user, I want a compact popover after clicking the menu bar item, so that I can inspect today's progress quickly.
49. As a user, I want a Settings window for income, currency, goals, work time, display, effects, privacy, and login launch, so that complex settings do not crowd the popover.
50. As a user, I want a restrained default visual style, so that the app feels native and safe to keep open.
51. As a user, I want optional playful effect styles, so that selected goals can feel celebratory.
52. As a user, I want an extreme-minimal effect style, so that the app can stay quiet during meetings or screen sharing.
53. As a user, I want to choose effect strength per goal, so that some goals are quiet and some are celebratory.
54. As a user, I want the default effect to be tasteful and short, so that it does not embarrass me during normal work.
55. As a user, I want a quick pause or quiet option, so that I can temporarily stop visible feedback when needed.
56. As a user, I want lightweight history for daily snapshots, goal triggers, and Reminder creation, so that I can see what happened without entering a finance dashboard.
57. As a user, I want full analytics and reports to be out of the MVP, so that the app remains light.
58. As a user, I want the popover to show my work-time hourly equivalent, so that I can understand time value without using a separate timer.
59. As a user, I do not want meeting-cost or distraction-cost timers in the MVP, so that the product stays focused.
60. As an early tester, I want a packaged Mac app outside the App Store first, so that I can try the experience quickly.
61. As a future App Store user, I want the architecture to respect macOS privacy and sandbox expectations, so that the product can later move toward Mac App Store distribution.
62. As a developer, I want a pure Swift native implementation, so that the app stays low-memory and integrates cleanly with macOS.
63. As a developer, I want the earning calculation to be isolated in a testable module, so that calendar and work-time logic can be verified without UI.
64. As a developer, I want goal trigger evaluation to be isolated in a testable module, so that duplicate prevention and backfill behavior can be tested.
65. As a developer, I want exchange-rate fetching behind an interface, so that API providers can be swapped without changing product logic.
66. As a developer, I want Reminder creation behind an interface, so that permission handling and duplicate protection can be tested without writing real reminders.

## Implementation Decisions

- Build a native macOS app in Swift.
- Use a menu bar-first architecture with no Dock icon.
- Use a compact popover for glanceable status and quick actions.
- Use a separate Settings window for detailed configuration.
- Use local storage for MVP salary, display, goal, exchange-rate cache, and history data.
- Model salary input as "income used for calculation" with monthly and yearly periods.
- Model salary currency and display currency separately.
- Update exchange rates at low frequency and cache them locally.
- Never send salary or goal amounts to an exchange-rate provider.
- Default the primary display to today's earned amount.
- Default accrual to natural calendar allocation.
- Provide advanced accrual modes for fixed average and workday allocation.
- Support natural-time and work-time primary display modes.
- Support workday, daily start/end time, and lunch break settings.
- Default menu bar display to integer amount with one-second refresh.
- Allow user-configurable refresh frequency and decimal precision.
- Support one-time and repeating goals.
- Support goal periods: daily, weekly, monthly, and cumulative.
- Default goal template to saving goals.
- Support reward and achievement templates without making them the primary behavior.
- Automatically create macOS Reminders for reached goals when configured.
- Prevent duplicate Reminder creation by recording trigger identities.
- Support configurable reminder notification timing.
- Default Reminder notification timing to evening.
- Support startup backfill of missed goals.
- Default repeated-goal backfill to merged reminders.
- Support configurable effect styles, with restrained system-like effects as the default.
- Keep full gamification, badges, and streak systems out of MVP while preserving event history for future use.
- Support login launch as a user-controlled setting.
- Design the app for small-scale distribution first while avoiding choices that would block later Mac App Store work.

## Testing Decisions

- Tests should focus on external behavior and stable contracts, not implementation details.
- The earning calculation module should be heavily tested with fixed clocks, fixed calendars, monthly and yearly input, natural calendar allocation, fixed average allocation, workday allocation, lunch breaks, and display precision.
- The work schedule module should be tested for weekdays, lunch periods, outside-work periods, and boundary times.
- The currency conversion module should be tested for same-currency display, cross-currency conversion, stale cache behavior, offline fallback, and provider failure.
- The goal evaluation module should be tested for one-time goals, repeating goals, daily/weekly/monthly/cumulative periods, duplicate prevention, and backfill policies.
- The Reminder integration should be wrapped by a protocol so that tests can verify requested reminder content without writing real Reminders.
- The history module should be tested for idempotent event recording and query behavior.
- UI tests are lower priority for MVP, but smoke tests should cover menu bar launch, settings persistence, and no-Dock behavior where practical.
- Manual QA should include denied Reminders permission, missing network, Mac sleep/restart, login launch, compact menu bar mode, and screen-sharing-safe effect settings.

## Out of Scope

- Real bank transfer, payment API integration, or automatic movement of money.
- Tax, benefits, social security, retirement, bonus, or payroll compliance calculations.
- Account system, backend, or custom cloud sync.
- iCloud sync in MVP.
- Full financial planning, budgeting, analytics, and reporting.
- Complex shift scheduling, holidays, leave, overtime, and rotating schedules.
- Meeting-cost timer, distraction-cost timer, or standalone time tracker.
- Full gamification system with badges, levels, streaks, leaderboards, or rankings.
- Mobile apps, web app, or non-macOS platforms.
- Real-time FX trading data or financial-grade exchange-rate guarantees.

## Further Notes

- The product should feel like "a native menu bar utility with moments of delight," not like a financial spreadsheet.
- The most important MVP quality is trust: local salary data, clear permissions, low resource usage, and predictable automation.
- The default experience should be restrained enough for work, with playful effects only when the user explicitly opts in.
- Future v1.1 candidates include macOS Shortcuts integration, achievements generated from event history, iCloud sync, richer effect packs, and a lightweight meeting-cost mode.
