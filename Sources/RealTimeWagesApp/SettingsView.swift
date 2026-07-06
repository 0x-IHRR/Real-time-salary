import SwiftUI
import RealTimeWagesCore

struct SettingsView: View {
    @ObservedObject var model: AppModel

    var body: some View {
        Form {
            incomeSection
            displaySection
            scheduleSection
            goalSection
            historySection
        }
        .padding(20)
        .frame(width: 560)
    }

    private var incomeSection: some View {
        Section("Income") {
            TextField("Income used for calculation", value: $model.document.settings.incomeProfile.amount, format: .number)
            Picker("Period", selection: $model.document.settings.incomeProfile.period) {
                Text("Monthly").tag(IncomePeriod.monthly)
                Text("Yearly").tag(IncomePeriod.yearly)
            }
            Picker("Display Mode", selection: $model.document.settings.incomeProfile.displayMode) {
                Text("Natural Time").tag(DisplayMode.naturalTime)
                Text("Work Time").tag(DisplayMode.workTime)
            }
            Picker("Accrual Mode", selection: $model.document.settings.incomeProfile.accrualMode) {
                Text("Natural Calendar").tag(AccrualMode.naturalCalendar)
                Text("Fixed Average").tag(AccrualMode.fixedAverage)
                Text("Workday").tag(AccrualMode.workday)
            }
        }
    }

    private var displaySection: some View {
        Section("Display") {
            Toggle("Show label", isOn: $model.document.settings.displaySettings.showLabel)
            Toggle("Compact mode", isOn: $model.document.settings.displaySettings.compactMode)
            TextField("Label", text: $model.document.settings.displaySettings.labelText)
            Stepper("Decimals: \(model.document.settings.displaySettings.decimalPlaces)", value: $model.document.settings.displaySettings.decimalPlaces, in: 0...2)
            Stepper("Refresh: \(Int(model.document.settings.displaySettings.refreshInterval))s", value: $model.document.settings.displaySettings.refreshInterval, in: 1...60, step: 1)
            TextField("Salary currency", text: $model.document.settings.currencySettings.salaryCurrency)
            TextField("Display currency", text: $model.document.settings.currencySettings.displayCurrency)
            Button("Refresh exchange rate") {
                model.refreshRates()
            }
        }
    }

    private var scheduleSection: some View {
        Section("Work Schedule") {
            HStack {
                weekdayToggle("Sun", 1)
                weekdayToggle("Mon", 2)
                weekdayToggle("Tue", 3)
                weekdayToggle("Wed", 4)
                weekdayToggle("Thu", 5)
                weekdayToggle("Fri", 6)
                weekdayToggle("Sat", 7)
            }
            Stepper("Start hour: \(model.document.settings.workSchedule.start.hour)", value: $model.document.settings.workSchedule.start.hour, in: 0...23)
            Stepper("End hour: \(model.document.settings.workSchedule.end.hour)", value: $model.document.settings.workSchedule.end.hour, in: 0...23)
            Toggle("Lunch break", isOn: $model.document.settings.workSchedule.lunchBreakEnabled)
            Stepper("Lunch start: \(model.document.settings.workSchedule.lunchStart.hour):00", value: $model.document.settings.workSchedule.lunchStart.hour, in: 0...23)
            Stepper("Lunch end: \(model.document.settings.workSchedule.lunchEnd.hour):00", value: $model.document.settings.workSchedule.lunchEnd.hour, in: 0...23)
        }
    }

    private var goalSection: some View {
        Section("Goal") {
            if bindingForFirstGoal != nil {
                Toggle("Enabled", isOn: bindingForFirstGoal!.enabled)
                TextField("Name", text: bindingForFirstGoal!.name)
                Picker("Kind", selection: bindingForFirstGoal!.kind) {
                    Text("Saving").tag(GoalKind.saving)
                    Text("Reward").tag(GoalKind.reward)
                    Text("Achievement").tag(GoalKind.achievement)
                }
                TextField("Trigger amount", value: bindingForFirstGoal!.triggerAmount, format: .number)
                TextField("Save amount", value: bindingForFirstGoal!.saveAmount, format: .number)
                TextField("Destination", text: bindingForFirstGoal!.destination)
                Picker("Period", selection: bindingForFirstGoal!.period) {
                    Text("Daily").tag(GoalPeriod.daily)
                    Text("Weekly").tag(GoalPeriod.weekly)
                    Text("Monthly").tag(GoalPeriod.monthly)
                    Text("Cumulative").tag(GoalPeriod.cumulative)
                }
                Toggle("Repeating", isOn: bindingForFirstGoal!.isRepeating)
                Picker("Backfill", selection: bindingForFirstGoal!.backfillPolicy) {
                    Text("Merged").tag(BackfillPolicy.merged)
                    Text("Complete").tag(BackfillPolicy.complete)
                    Text("Recent Only").tag(BackfillPolicy.recentOnly)
                }
                Picker("Effect", selection: bindingForFirstGoal!.effectStyle) {
                    Text("Restrained").tag(EffectStyle.restrained)
                    Text("Celebration").tag(EffectStyle.celebration)
                    Text("Ritual").tag(EffectStyle.ritual)
                    Text("Minimal").tag(EffectStyle.minimal)
                }
                Toggle("Create Reminder", isOn: bindingForFirstGoal!.reminderAction.enabled)
                TextField("Reminder title", text: bindingForFirstGoal!.reminderAction.titleTemplate)
                TextField("Reminder note", text: bindingForFirstGoal!.reminderAction.noteTemplate)
            }
        }
    }

    private var historySection: some View {
        Section("History") {
            Text(model.firstGoalSummary)
            Text("Goal triggers: \(model.document.history.goalTriggerRecords.count)")
            Text("Reminder records: \(model.document.history.reminderCreationRecords.count)")
            Toggle("Launch at login", isOn: $model.document.settings.loginLaunchPreferred)
            Toggle("Quiet mode", isOn: $model.document.settings.quietMode)
            if let notice = model.lastNotice {
                Text(notice).foregroundStyle(.secondary)
            }
            if let error = model.lastError {
                Text(error).foregroundStyle(.red)
            }
            HStack {
                Button("Save") { model.save() }
                Button("Apply Login Launch") { model.applyLoginLaunchPreference() }
                Button("Evaluate Goals Now") { model.evaluateGoalsNow(showEffect: { _, _ in }) }
            }
        }
    }

    private var bindingForFirstGoal: Binding<Goal>? {
        guard !model.document.settings.goals.isEmpty else { return nil }
        return Binding(
            get: { model.document.settings.goals[0] },
            set: { model.document.settings.goals[0] = $0 }
        )
    }

    private func weekdayToggle(_ label: String, _ value: Int) -> some View {
        Toggle(
            label,
            isOn: Binding(
                get: { model.document.settings.workSchedule.weekdays.contains(value) },
                set: { enabled in
                    if enabled {
                        model.document.settings.workSchedule.weekdays.insert(value)
                    } else {
                        model.document.settings.workSchedule.weekdays.remove(value)
                    }
                }
            )
        )
        .toggleStyle(.checkbox)
    }
}
