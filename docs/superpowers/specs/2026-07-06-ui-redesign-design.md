# Real-Time Wages UI Redesign Design

Date: 2026-07-06

## Decision

Proceed with **C / Hybrid Icon Dashboard**.

The redesign should borrow the reference image's dense dashboard feeling: a large information card, repeated metric sections, icon-first navigation, and tactile square controls. It should not copy the reference's visual weight directly. The app should still feel like a native macOS utility: restrained materials, SF Symbols, compact numeric hierarchy, native controls, and low resource cost.

## Research Summary

### Apple-Native Direction

Primary design source:

- Apple Human Interface Guidelines for buttons, toolbars, sidebars, and materials.
- SF Symbols for category and action recognition.
- SwiftUI and AppKit for native macOS controls and menu bar behavior.

Relevant Apple ideas:

- Use familiar symbols for navigation and actions.
- Group related controls.
- Prefer controls that communicate state directly.
- Keep persistent utilities calm and glanceable.

### Open-Source Component Direction

Heavy SwiftUI component suites are not a good fit for this product. They add dependency weight and often skew iOS-first. For this menu bar utility, most needs can be handled with SwiftUI/AppKit and a few small custom components.

Candidate library:

- `DSFSparkline`: lightweight sparkline component supporting macOS and SwiftUI.

Decision:

- Do not add `DSFSparkline` in the first redesign pass.
- Build a small native sparkline or mini bar chart first.
- Reconsider `DSFSparkline` only if the native sparkline becomes visually weak or too costly to maintain.

## Design Principles

1. **Icon first, text second**
   - Use SF Symbols to communicate category and action.
   - Keep text for values, captions, accessibility labels, and tooltips.
   - Avoid replacing every word with an icon if the icon would be ambiguous.

2. **Numbers are the main content**
   - Today's earned amount is the largest element.
   - Rates, goals, and reminders become small metric tiles.
   - Settings controls should not compete visually with the main money number.

3. **Controls communicate state**
   - Segmented controls show calculation mode and periods.
   - Toggles show binary states.
   - Steppers/sliders show numeric adjustments.
   - Progress bars/rings show goal progress.

4. **Reference image influence, native execution**
   - Keep the reference's dashboard density and right-side icon rail.
   - Use macOS spacing, materials, and SF Symbols instead of heavy skeuomorphic cards.
   - Avoid excessive blue dominance; blue should mark primary state, with green for saving/goal success and neutral gray for passive controls.

5. **Menu bar app stays light**
   - No Electron, WebView, or heavy design system.
   - No animated background effects in default UI.
   - No large dependency unless it clearly removes implementation risk.

## Visual Architecture

### Menu Bar Title

Keep current behavior but polish string choices:

- Labeled default: `今日已赚 ¥128`
- Compact: `¥128`
- Optional precision: `¥128.36`

The menu bar title remains text because macOS menu bar space needs immediate legibility. The icon-first redesign applies mainly to the popover/dashboard and settings surfaces.

### Menu Popover / Dashboard

Replace the current plain `NSMenu` content with a custom SwiftUI popover-style dashboard hosted from the status item.

Primary layout:

- Large left card for earnings.
- Narrow right icon rail for actions/navigation.
- Reference-inspired card density.
- Native rounded rectangles, subtle shadow, and material background.

Main dashboard sections:

1. **Earnings Card**
   - SF Symbol: `dollarsign.circle` or localized currency equivalent.
   - Big number: current earned amount.
   - Small rate row: per-hour and per-second values.
   - Mini sparkline/bar chart for the current day.

2. **Goal Tile**
   - SF Symbol: `target`.
   - Ring or linear progress.
   - Percent or target amount.
   - Uses green accent when saving goal is active.

3. **Reminder Tile**
   - SF Symbol: `bell.badge` or `checklist`.
   - Shows next reminder time or permission state.
   - Avoids long explanation text.

4. **Mode Tile**
   - SF Symbol: `clock` for natural time, `briefcase` for work time.
   - Segmented control for day/week/month/cumulative where useful.

Right icon rail:

- Earnings: `dollarsign.circle`
- Goal: `target`
- Reminder: `bell.badge`
- Settings: `gearshape`
- More/Quit: `ellipsis.circle`

The icon rail should use tooltips/accessibility labels. It should not need visible labels in normal state.

### Settings Window

Replace the long `Form` with a sidebar-style settings window.

Structure:

- Left rail/sidebar with icon-only section buttons.
- Right detail panel with the selected section.
- Each section uses controls, segmented pickers, and compact cards.

Sections:

1. **Income**
   - Icon: `dollarsign.circle`
   - Amount field.
   - Monthly/yearly segmented picker.
   - Natural/work-time display segmented picker.
   - Accrual mode segmented picker.

2. **Display**
   - Icon: `slider.horizontal.3`
   - Labeled/compact toggle.
   - Decimal stepper.
   - Refresh interval stepper.
   - Salary/display currency mini cards.
   - Refresh exchange rate icon button.

3. **Schedule**
   - Icon: `calendar`
   - Weekday symbol chips.
   - Start/end time steppers.
   - Lunch toggle and time steppers.

4. **Goal**
   - Icon: `target`
   - Goal enabled toggle.
   - Goal kind segmented picker with icons.
   - Trigger amount and save amount.
   - Destination.
   - Period segmented picker.
   - Repeating toggle.
   - Backfill policy picker.
   - Effect style picker.

5. **Reminder**
   - Icon: `bell.badge`
   - Create Reminder toggle.
   - Title/note templates.
   - Timing segmented picker.
   - Permission/status compact indicator.

6. **System**
   - Icon: `gearshape`
   - Launch at login.
   - Quiet mode.
   - Save/apply actions.
   - History counters.

## Component Map

| Need | Component | Text Policy |
| --- | --- | --- |
| Navigation | Icon rail with SF Symbols | Tooltip/accessibility label required, visible label hidden |
| Primary earnings | Large metric card | Number visible, label minimized |
| Rates | Inline metric chips | Use `/h`, `/s`; no paragraph explanation |
| Goal progress | Progress ring or bar + target icon | Percent visible; caption optional |
| Reminder state | Bell/checklist tile | Time visible; status icon color communicates state |
| Calculation mode | Segmented control | Short labels acceptable: 自然 / 工时 |
| Period | Segmented control | 日 / 周 / 月 / 累计 |
| Workdays | Day chips | Single-character day labels acceptable |
| Save/apply | Icon buttons | Use tooltip; visible text only when destructive or ambiguous |
| Errors | Inline status banner | Text required for clarity |

## Visual Tokens

Use system-aware colors:

- Background: `NSVisualEffectView`/SwiftUI material where practical.
- Primary accent: system blue.
- Saving/goal success: system green.
- Warning or permission issue: system orange.
- Error: system red.
- Passive surfaces: system gray backgrounds.

Shape:

- Cards: 12-16 px radius for dashboard cards.
- Icon rail buttons: square-ish rounded tiles, 12-14 px radius.
- Compact chips: 8-10 px radius.

Typography:

- Primary amount: large, semibold/bold, monospaced digits if feasible.
- Secondary metrics: smaller, monospaced digits.
- Labels: small captions, not paragraph descriptions.

## Accessibility

Icon-only controls must include:

- Accessibility label.
- Tooltip/help text.
- Keyboard focus where feasible.

Do not remove text where it is needed to understand user-entered templates, errors, permissions, or money amounts.

## Implementation Plan

### Phase 1: Foundation Components

Create reusable SwiftUI views:

- `MetricCard`
- `IconRailButton`
- `ProgressTile`
- `ReminderTile`
- `MiniSparkline`
- `SettingsSidebar`
- `SettingsSectionContainer`
- `IconOnlyButton`

These should be local components, not external dependencies.

### Phase 2: Dashboard Popover

Replace the plain `NSMenu` interaction with a custom popover window or `NSPopover`.

Behavior:

- Clicking the menu bar item opens the dashboard.
- Dashboard shows earnings, goal, reminder, and icon rail.
- Settings icon opens Settings window.
- Quit remains accessible through More.

### Phase 3: Settings Redesign

Replace the single long `Form` with icon-sidebar settings.

Behavior:

- Sidebar sections switch local selected state.
- Controls continue binding to `AppModel`.
- Existing save/evaluate/login actions remain available.

### Phase 4: Polish and State

Add:

- Tooltips for icon-only actions.
- Empty/permission states.
- Quiet mode visual state.
- Compact error/status banner.
- Native-looking material backgrounds.

### Phase 5: Verification

Run:

- `swift test`
- `swift build`
- `./scripts/build-app.sh`
- `plutil -p .build/app/RealTimeWages.app/Contents/Info.plist`

Manual checks:

- Menu bar title still updates.
- Dashboard opens from status item.
- Settings opens from gear icon.
- Icon-only controls have tooltip/accessibility labels.
- Settings values still persist.
- Goal evaluation still works.
- No Dock icon in bundled app.

## Scope Boundaries

Included:

- UI component redesign.
- Dashboard popover.
- Icon-first settings navigation.
- Reusable local SwiftUI components.
- Visual mapping from text-heavy rows to component/state-driven controls.

Excluded:

- New product features.
- New external design system.
- Heavy third-party UI framework.
- Full animation/effect redesign.
- Multiple-goal management overhaul.
- iCloud sync.

## Approval Gate

Implementation should begin only after this design is reviewed and approved.
