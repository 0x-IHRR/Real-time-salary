# UI Redesign Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Rebuild the menu bar dashboard and settings UI into a Hybrid Icon Dashboard using local SwiftUI/AppKit components, SF Symbols, and icon-first controls.

**Architecture:** Keep the current domain and persistence modules unchanged. Add focused SwiftUI presentation components in the app target, replace the plain `NSMenu` with an `NSPopover`, and refactor settings into an icon-sidebar detail layout that continues binding to `AppModel`.

**Tech Stack:** Swift 6, SwiftUI, AppKit, SF Symbols, existing Swift Package. No new external component dependency in this pass.

---

## File Structure

- Create `Sources/RealTimeWagesApp/UIComponents.swift`
  - Local reusable views: `MetricCard`, `IconRailButton`, `IconOnlyButton`, `MiniSparkline`, `SegmentChip`, `DayChip`, styles.
- Create `Sources/RealTimeWagesApp/DashboardView.swift`
  - Hybrid dashboard shown from menu bar popover.
- Modify `Sources/RealTimeWagesApp/SettingsView.swift`
  - Replace long `Form` with icon-sidebar settings.
- Modify `Sources/RealTimeWagesApp/main.swift`
  - Replace temporary `NSMenu` with `NSPopover` and dashboard callbacks.
- Modify `Sources/RealTimeWagesApp/AppModel.swift`
  - Add UI-facing computed values for goal progress, reminder state, compact metrics, and icon labels.
- Modify `docs/QA_CHECKLIST.md`
  - Add UI redesign checklist items.

## Task 1: Add UI component primitives

**Files:**
- Create: `Sources/RealTimeWagesApp/UIComponents.swift`

- [ ] **Step 1: Create local components**

Add focused SwiftUI components with these public shapes inside the app target:

```swift
struct MetricCard<Content: View>: View
struct IconRailButton: View
struct IconOnlyButton: View
struct MiniSparkline: View
struct SegmentChip: View
struct DayChip: View
struct PanelBackground: ViewModifier
```

Use `.help(...)` and `.accessibilityLabel(...)` on icon-only controls.

- [ ] **Step 2: Build**

Run: `swift build`
Expected: build succeeds.

## Task 2: Add dashboard popover view

**Files:**
- Create: `Sources/RealTimeWagesApp/DashboardView.swift`
- Modify: `Sources/RealTimeWagesApp/AppModel.swift`

- [ ] **Step 1: Add UI-facing model helpers**

Add computed values:

```swift
var formattedEarnedAmount: String
var formattedHourlyRate: String
var formattedSecondRate: String
var firstGoalProgress: Double
var firstGoalTargetText: String
var reminderStateText: String
var displayModeSymbolName: String
```

- [ ] **Step 2: Create dashboard**

Build a SwiftUI dashboard with:

- Large earnings card.
- Mini sparkline.
- Goal tile.
- Reminder tile.
- Mode tile.
- Right icon rail: earnings, goal, reminder, settings, more/quit.

Callbacks:

```swift
onOpenSettings: () -> Void
onEvaluateGoals: () -> Void
onQuit: () -> Void
```

- [ ] **Step 3: Build**

Run: `swift build`
Expected: build succeeds.

## Task 3: Replace plain status menu with popover dashboard

**Files:**
- Modify: `Sources/RealTimeWagesApp/main.swift`

- [ ] **Step 1: Add `NSPopover`**

Create a retained `NSPopover`, host `DashboardView(model:...)`, and toggle it when the status item is clicked.

- [ ] **Step 2: Preserve actions**

Dashboard buttons must open Settings, evaluate goals, and quit.

- [ ] **Step 3: Build**

Run: `swift build`
Expected: build succeeds.

## Task 4: Redesign SettingsView

**Files:**
- Modify: `Sources/RealTimeWagesApp/SettingsView.swift`

- [ ] **Step 1: Add section enum**

```swift
private enum SettingsSection: String, CaseIterable, Identifiable
```

Each section has SF Symbol, accessibility label, and tooltip.

- [ ] **Step 2: Replace `Form` with two-column layout**

Left: icon-only sidebar.
Right: selected detail panel.

- [ ] **Step 3: Convert fields to component-driven groups**

Use:

- `Picker(...).pickerStyle(.segmented)` for short mode choices.
- `DayChip` for weekdays.
- `IconOnlyButton` for save, refresh, apply login launch, evaluate goal.
- Compact cards for currency and history.

- [ ] **Step 4: Build**

Run: `swift build`
Expected: build succeeds.

## Task 5: QA and commit

**Files:**
- Modify: `docs/QA_CHECKLIST.md`

- [ ] **Step 1: Update checklist**

Add checked evidence fields for:

- Dashboard popover opens.
- Icon rail exists.
- Settings sidebar exists.
- Icon-only controls have tooltip/accessibility labels.

- [ ] **Step 2: Run verification**

Run:

```bash
swift test
swift build
./scripts/build-app.sh
plutil -p .build/app/RealTimeWages.app/Contents/Info.plist
```

Expected:

- Tests pass.
- Build passes.
- App bundle builds.
- `LSUIElement` remains true.
- `NSRemindersUsageDescription` remains present.

- [ ] **Step 3: Launch app**

Run:

```bash
pkill -f RealTimeWages || true
open .build/app/RealTimeWages.app
pgrep -fl RealTimeWages
```

Expected: `RealTimeWages` process is running and appears only in the menu bar.

- [ ] **Step 4: Commit**

Run:

```bash
git add .
git commit -m "Redesign macOS UI with icon dashboard"
```
