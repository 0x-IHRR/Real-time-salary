import SwiftUI
import RealTimeWagesCore

struct SettingsView: View {
    @ObservedObject var model: AppModel
    @State private var selectedSection: SettingsSection = .income

    var body: some View {
        HStack(spacing: 0) {
            sidebar

            Divider()

            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    sectionHeader
                    selectedContent
                }
                .padding(20)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .background(Color(nsColor: .windowBackgroundColor))
        }
        .frame(width: 720, height: 520)
    }

    private var sidebar: some View {
        VStack(spacing: 10) {
            ForEach(SettingsSection.allCases) { section in
                IconRailButton(
                    symbolName: section.symbolName,
                    label: section.title,
                    isSelected: selectedSection == section
                ) {
                    selectedSection = section
                }
            }
            Spacer()
        }
        .padding(12)
        .frame(width: 82)
        .background(.regularMaterial)
    }

    private var sectionHeader: some View {
        HStack(spacing: 12) {
            Image(systemName: selectedSection.symbolName)
                .font(.system(size: 24, weight: .semibold))
                .foregroundStyle(Color.accentColor)
                .frame(width: 36, height: 36)
                .background(Color.accentColor.opacity(0.12), in: RoundedRectangle(cornerRadius: 10, style: .continuous))

            VStack(alignment: .leading, spacing: 2) {
                Text(selectedSection.title)
                    .font(.title2.weight(.semibold))
                Text(selectedSection.caption)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            IconOnlyButton(symbolName: "tray.and.arrow.down", label: "Save settings") {
                model.save()
            }
        }
    }

    @ViewBuilder
    private var selectedContent: some View {
        switch selectedSection {
        case .income:
            incomeSection
        case .display:
            displaySection
        case .schedule:
            scheduleSection
        case .goal:
            goalSection
        case .reminder:
            reminderSection
        case .system:
            systemSection
        }
    }

    private var incomeSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 12) {
                metricInputCard(
                    symbol: "dollarsign.circle",
                    title: "Income",
                    value: $model.document.settings.incomeProfile.amount
                )

                VStack(alignment: .leading, spacing: 10) {
                    Picker("", selection: $model.document.settings.incomeProfile.period) {
                        Text("月").tag(IncomePeriod.monthly)
                        Text("年").tag(IncomePeriod.yearly)
                    }
                    .pickerStyle(.segmented)
                    .help("Income period")

                    Picker("", selection: $model.document.settings.incomeProfile.displayMode) {
                        Label("自然", systemImage: "clock").tag(DisplayMode.naturalTime)
                        Label("工时", systemImage: "briefcase").tag(DisplayMode.workTime)
                    }
                    .pickerStyle(.segmented)
                    .help("Display mode")
                }
                .frame(maxWidth: .infinity)
            }

            settingsPanel {
                Picker("Accrual", selection: $model.document.settings.incomeProfile.accrualMode) {
                    Text("Natural").tag(AccrualMode.naturalCalendar)
                    Text("Fixed").tag(AccrualMode.fixedAverage)
                    Text("Workday").tag(AccrualMode.workday)
                }
                .pickerStyle(.segmented)
            }
        }
    }

    private var displaySection: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 12) {
                settingsPanel {
                    Toggle(isOn: $model.document.settings.displaySettings.showLabel) {
                        Label("Label", systemImage: "textformat")
                    }
                    Toggle(isOn: $model.document.settings.displaySettings.compactMode) {
                        Label("Compact", systemImage: "rectangle.compress.vertical")
                    }
                    TextField("Label", text: $model.document.settings.displaySettings.labelText)
                        .textFieldStyle(.roundedBorder)
                }

                settingsPanel {
                    Stepper(value: $model.document.settings.displaySettings.decimalPlaces, in: 0...2) {
                        Label("\(model.document.settings.displaySettings.decimalPlaces)", systemImage: "number")
                    }
                    Stepper(value: $model.document.settings.displaySettings.refreshInterval, in: 1...60, step: 1) {
                        Label("\(Int(model.document.settings.displaySettings.refreshInterval))s", systemImage: "timer")
                    }
                }
            }

            HStack(spacing: 12) {
                currencyCard(symbol: "banknote", title: "Salary", text: $model.document.settings.currencySettings.salaryCurrency)
                currencyCard(symbol: "eye", title: "Display", text: $model.document.settings.currencySettings.displayCurrency)
                IconOnlyButton(symbolName: "arrow.clockwise", label: "Refresh exchange rate") {
                    model.refreshRates()
                }
            }
        }
    }

    private var scheduleSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            settingsPanel {
                HStack(spacing: 8) {
                    weekdayChip("日", 1)
                    weekdayChip("一", 2)
                    weekdayChip("二", 3)
                    weekdayChip("三", 4)
                    weekdayChip("四", 5)
                    weekdayChip("五", 6)
                    weekdayChip("六", 7)
                }
            }

            HStack(spacing: 12) {
                timeStepperCard(symbol: "sunrise", title: "Start", hour: $model.document.settings.workSchedule.start.hour)
                timeStepperCard(symbol: "sunset", title: "End", hour: $model.document.settings.workSchedule.end.hour)
            }

            settingsPanel {
                Toggle(isOn: $model.document.settings.workSchedule.lunchBreakEnabled) {
                    Label("Lunch", systemImage: "fork.knife")
                }
                HStack(spacing: 12) {
                    Stepper("Start \(model.document.settings.workSchedule.lunchStart.hour):00", value: $model.document.settings.workSchedule.lunchStart.hour, in: 0...23)
                    Stepper("End \(model.document.settings.workSchedule.lunchEnd.hour):00", value: $model.document.settings.workSchedule.lunchEnd.hour, in: 0...23)
                }
            }
        }
    }

    private var goalSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            if bindingForFirstGoal != nil {
                settingsPanel {
                    Toggle(isOn: bindingForFirstGoal!.enabled) {
                        Label("Enabled", systemImage: "power")
                    }
                    TextField("Name", text: bindingForFirstGoal!.name)
                        .textFieldStyle(.roundedBorder)
                    Picker("", selection: bindingForFirstGoal!.kind) {
                        Label("Save", systemImage: "tray.and.arrow.down").tag(GoalKind.saving)
                        Label("Reward", systemImage: "gift").tag(GoalKind.reward)
                        Label("Win", systemImage: "rosette").tag(GoalKind.achievement)
                    }
                    .pickerStyle(.segmented)
                }

                HStack(spacing: 12) {
                    metricInputCard(symbol: "target", title: "Trigger", value: bindingForFirstGoal!.triggerAmount)
                    metricInputCard(symbol: "tray.and.arrow.down", title: "Save", value: bindingForFirstGoal!.saveAmount)
                }

                settingsPanel {
                    TextField("Destination", text: bindingForFirstGoal!.destination)
                        .textFieldStyle(.roundedBorder)
                    Picker("", selection: bindingForFirstGoal!.period) {
                        Text("日").tag(GoalPeriod.daily)
                        Text("周").tag(GoalPeriod.weekly)
                        Text("月").tag(GoalPeriod.monthly)
                        Text("累计").tag(GoalPeriod.cumulative)
                    }
                    .pickerStyle(.segmented)
                    Toggle(isOn: bindingForFirstGoal!.isRepeating) {
                        Label("Repeat", systemImage: "repeat")
                    }
                    Picker("Backfill", selection: bindingForFirstGoal!.backfillPolicy) {
                        Text("Merged").tag(BackfillPolicy.merged)
                        Text("Complete").tag(BackfillPolicy.complete)
                        Text("Recent").tag(BackfillPolicy.recentOnly)
                    }
                }

                settingsPanel {
                    Picker("Effect", selection: bindingForFirstGoal!.effectStyle) {
                        Label("Calm", systemImage: "sparkle").tag(EffectStyle.restrained)
                        Label("Party", systemImage: "party.popper").tag(EffectStyle.celebration)
                        Label("Act", systemImage: "hand.tap").tag(EffectStyle.ritual)
                        Label("Quiet", systemImage: "speaker.slash").tag(EffectStyle.minimal)
                    }
                }
            }
        }
    }

    private var reminderSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            if bindingForFirstGoal != nil {
                settingsPanel {
                    Toggle(isOn: bindingForFirstGoal!.reminderAction.enabled) {
                        Label("Reminder", systemImage: "bell.badge")
                    }
                    Picker("Time", selection: bindingForFirstGoal!.reminderAction.timing) {
                        Text("Now").tag(ReminderTiming.immediate)
                        Text("20:00").tag(ReminderTiming.todayEvening)
                        Text("Fixed").tag(ReminderTiming.fixedTime)
                        Text("List").tag(ReminderTiming.none)
                    }
                    .pickerStyle(.segmented)
                    HStack(spacing: 12) {
                        Stepper("Hour \(bindingForFirstGoal!.reminderAction.fixedHour.wrappedValue)", value: bindingForFirstGoal!.reminderAction.fixedHour, in: 0...23)
                        Stepper("Min \(bindingForFirstGoal!.reminderAction.fixedMinute.wrappedValue)", value: bindingForFirstGoal!.reminderAction.fixedMinute, in: 0...59)
                    }
                }

                settingsPanel {
                    TextField("Title template", text: bindingForFirstGoal!.reminderAction.titleTemplate)
                        .textFieldStyle(.roundedBorder)
                    TextField("Note template", text: bindingForFirstGoal!.reminderAction.noteTemplate)
                        .textFieldStyle(.roundedBorder)
                }
            }
        }
    }

    private var systemSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 12) {
                settingsPanel {
                    Toggle(isOn: $model.document.settings.loginLaunchPreferred) {
                        Label("Login", systemImage: "poweron")
                    }
                    Toggle(isOn: $model.document.settings.quietMode) {
                        Label("Quiet", systemImage: "speaker.slash")
                    }
                }

                settingsPanel {
                    Text(model.firstGoalSummary)
                        .font(.system(.body, design: .rounded))
                    HStack {
                        Label("\(model.document.history.goalTriggerRecords.count)", systemImage: "target")
                        Label("\(model.document.history.reminderCreationRecords.count)", systemImage: "bell.badge")
                    }
                    .foregroundStyle(.secondary)
                }
            }

            HStack(spacing: 10) {
                IconOnlyButton(symbolName: "tray.and.arrow.down", label: "Save settings") { model.save() }
                IconOnlyButton(symbolName: "power", label: "Apply login launch") { model.applyLoginLaunchPreference() }
                IconOnlyButton(symbolName: "arrow.clockwise", label: "Evaluate goals") { model.evaluateGoalsNow(showEffect: { _, _ in }) }
            }

            if let notice = model.lastNotice {
                statusBanner(notice, symbol: "checkmark.circle", color: .green)
            }
            if let error = model.lastError {
                statusBanner(error, symbol: "exclamationmark.triangle", color: .orange)
            }
        }
    }

    private func settingsPanel<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            content()
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .panelBackground(cornerRadius: 14)
    }

    private func metricInputCard(symbol: String, title: String, value: Binding<Decimal>) -> some View {
        settingsPanel {
            Label(title, systemImage: symbol)
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
            TextField(title, value: value, format: .number)
                .font(.system(size: 24, weight: .bold, design: .rounded))
                .monospacedDigit()
                .textFieldStyle(.plain)
        }
    }

    private func currencyCard(symbol: String, title: String, text: Binding<String>) -> some View {
        settingsPanel {
            Label(title, systemImage: symbol)
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
            TextField(title, text: text)
                .font(.system(size: 18, weight: .semibold, design: .rounded))
                .textFieldStyle(.plain)
        }
    }

    private func timeStepperCard(symbol: String, title: String, hour: Binding<Int>) -> some View {
        settingsPanel {
            Label(title, systemImage: symbol)
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
            Stepper("\(hour.wrappedValue):00", value: hour, in: 0...23)
                .font(.system(size: 18, weight: .semibold, design: .rounded))
                .monospacedDigit()
        }
    }

    private func weekdayChip(_ title: String, _ value: Int) -> some View {
        DayChip(title: title, isSelected: model.document.settings.workSchedule.weekdays.contains(value)) {
            if model.document.settings.workSchedule.weekdays.contains(value) {
                model.document.settings.workSchedule.weekdays.remove(value)
            } else {
                model.document.settings.workSchedule.weekdays.insert(value)
            }
        }
    }

    private func statusBanner(_ text: String, symbol: String, color: Color) -> some View {
        Label(text, systemImage: symbol)
            .font(.caption)
            .foregroundStyle(color)
            .padding(10)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(color.opacity(0.10), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
    }

    private var bindingForFirstGoal: Binding<Goal>? {
        guard !model.document.settings.goals.isEmpty else { return nil }
        return Binding(
            get: { model.document.settings.goals[0] },
            set: { model.document.settings.goals[0] = $0 }
        )
    }
}

private enum SettingsSection: String, CaseIterable, Identifiable {
    case income
    case display
    case schedule
    case goal
    case reminder
    case system

    var id: String { rawValue }

    var title: String {
        switch self {
        case .income: "Income"
        case .display: "Display"
        case .schedule: "Schedule"
        case .goal: "Goal"
        case .reminder: "Reminder"
        case .system: "System"
        }
    }

    var caption: String {
        switch self {
        case .income: "Amount, period, and calculation mode"
        case .display: "Menu bar compactness, precision, and currency"
        case .schedule: "Work days, hours, and lunch break"
        case .goal: "Threshold, saving action, repetition, and effect"
        case .reminder: "Reminder content and timing"
        case .system: "Launch, quiet mode, history, and actions"
        }
    }

    var symbolName: String {
        switch self {
        case .income: "dollarsign.circle"
        case .display: "slider.horizontal.3"
        case .schedule: "calendar"
        case .goal: "target"
        case .reminder: "bell.badge"
        case .system: "gearshape"
        }
    }
}
