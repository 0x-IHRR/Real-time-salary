import SwiftUI
import RealTimeWagesCore

struct SettingsView: View {
    @ObservedObject var model: AppModel
    var onLanguageChange: () -> Void = {}
    var onPreviewEffect: (EffectStyle, String) -> Void = { _, _ in }
    @State private var selectedSection: SettingsSection = .income

    private var strings: AppStrings {
        model.strings
    }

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
        .onChange(of: model.document.settings.displaySettings.language) { _ in
            onLanguageChange()
        }
    }

    private var sidebar: some View {
        VStack(spacing: 10) {
            ForEach(SettingsSection.allCases) { section in
                IconRailButton(
                    symbolName: section.symbolName,
                    label: strings.sectionTitle(section),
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
                Text(strings.sectionTitle(selectedSection))
                    .font(.title2.weight(.semibold))
                Text(strings.sectionCaption(selectedSection))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            IconOnlyButton(symbolName: "tray.and.arrow.down", label: strings.saveSettings) {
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
                    title: strings.income,
                    value: $model.document.settings.incomeProfile.amount
                )

                VStack(alignment: .leading, spacing: 10) {
                    Picker("", selection: $model.document.settings.incomeProfile.period) {
                        Text(strings.incomePeriod(.monthly)).tag(IncomePeriod.monthly)
                        Text(strings.incomePeriod(.yearly)).tag(IncomePeriod.yearly)
                    }
                    .pickerStyle(.segmented)
                    .help(strings.period)

                    Picker("", selection: $model.document.settings.incomeProfile.displayMode) {
                        Label(strings.displayMode(.naturalTime), systemImage: "clock").tag(DisplayMode.naturalTime)
                        Label(strings.displayMode(.workTime), systemImage: "briefcase").tag(DisplayMode.workTime)
                    }
                    .pickerStyle(.segmented)
                    .help(strings.display)
                }
                .frame(maxWidth: .infinity)
            }

            settingsPanel(alignment: .center) {
                Picker(strings.accrual, selection: $model.document.settings.incomeProfile.accrualMode) {
                    Text(strings.accrualMode(.naturalCalendar)).tag(AccrualMode.naturalCalendar)
                    Text(strings.accrualMode(.fixedAverage)).tag(AccrualMode.fixedAverage)
                    Text(strings.accrualMode(.workday)).tag(AccrualMode.workday)
                }
                .pickerStyle(.segmented)
            }
        }
    }

    private var displaySection: some View {
        VStack(alignment: .leading, spacing: 14) {
            settingsPanel {
                Picker(strings.languageTitle, selection: languageBinding) {
                    Text(strings.english).tag(AppLanguage.english)
                    Text(strings.chinese).tag(AppLanguage.simplifiedChinese)
                }
                .pickerStyle(.segmented)
            }

            HStack(spacing: 12) {
                settingsPanel(alignment: .center) {
                    Toggle(isOn: $model.document.settings.displaySettings.showLabel) {
                        Label(strings.label, systemImage: "textformat")
                    }
                    Toggle(isOn: $model.document.settings.displaySettings.compactMode) {
                        Label(strings.compact, systemImage: "rectangle.compress.vertical")
                    }
                    TextField(strings.label, text: $model.document.settings.displaySettings.labelText)
                        .textFieldStyle(.roundedBorder)
                }

                settingsPanel(alignment: .center) {
                    Stepper(value: $model.document.settings.displaySettings.decimalPlaces, in: 0...2) {
                        Label("\(strings.decimals) \(model.document.settings.displaySettings.decimalPlaces)", systemImage: "number")
                    }
                    Stepper(value: $model.document.settings.displaySettings.refreshInterval, in: 1...60, step: 1) {
                        Label(strings.refreshInterval(Int(model.document.settings.displaySettings.refreshInterval)), systemImage: "timer")
                    }
                }
            }

            settingsPanel(alignment: .center) {
                HStack(spacing: 12) {
                    currencyPickerCard(symbol: "banknote", title: strings.salaryCurrency, selection: salaryCurrencyBinding)
                    currencyPickerCard(symbol: "eye", title: strings.displayCurrency, selection: displayCurrencyBinding)
                    Button(action: { model.refreshRates() }) {
                        Label(strings.refreshExchangeRate, systemImage: "arrow.clockwise")
                            .frame(height: 34)
                    }
                    .buttonStyle(.bordered)
                }

                Label(
                    strings.conversionRoute(
                        from: model.document.settings.currencySettings.salaryCurrency,
                        to: model.document.settings.currencySettings.displayCurrency
                    ),
                    systemImage: "arrow.left.arrow.right"
                )
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
            }
        }
    }

    private var scheduleSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            settingsPanel(alignment: .center) {
                HStack(spacing: 8) {
                    weekdayChip(strings.weekday(1), 1)
                    weekdayChip(strings.weekday(2), 2)
                    weekdayChip(strings.weekday(3), 3)
                    weekdayChip(strings.weekday(4), 4)
                    weekdayChip(strings.weekday(5), 5)
                    weekdayChip(strings.weekday(6), 6)
                    weekdayChip(strings.weekday(7), 7)
                }
            }

            HStack(spacing: 12) {
                timeStepperCard(symbol: "sunrise", title: strings.start, hour: $model.document.settings.workSchedule.start.hour)
                timeStepperCard(symbol: "sunset", title: strings.end, hour: $model.document.settings.workSchedule.end.hour)
            }

            settingsPanel(alignment: .center) {
                Toggle(isOn: $model.document.settings.workSchedule.lunchBreakEnabled) {
                    Label(strings.lunch, systemImage: "fork.knife")
                }
                HStack(spacing: 12) {
                    Stepper(strings.startHour(model.document.settings.workSchedule.lunchStart.hour), value: $model.document.settings.workSchedule.lunchStart.hour, in: 0...23)
                    Stepper(strings.endHour(model.document.settings.workSchedule.lunchEnd.hour), value: $model.document.settings.workSchedule.lunchEnd.hour, in: 0...23)
                }
            }
        }
    }

    private var goalSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            if bindingForFirstGoal != nil {
                settingsPanel(alignment: .center) {
                    Toggle(isOn: bindingForFirstGoal!.enabled) {
                        Label(strings.enabled, systemImage: "power")
                    }
                    TextField(strings.name, text: bindingForFirstGoal!.name)
                        .textFieldStyle(.roundedBorder)
                    Picker("", selection: bindingForFirstGoal!.kind) {
                        Label(strings.goalKind(.saving), systemImage: "tray.and.arrow.down").tag(GoalKind.saving)
                        Label(strings.goalKind(.reward), systemImage: "gift").tag(GoalKind.reward)
                        Label(strings.goalKind(.achievement), systemImage: "rosette").tag(GoalKind.achievement)
                    }
                    .pickerStyle(.segmented)
                }

                HStack(spacing: 12) {
                    metricInputCard(symbol: "target", title: strings.trigger, value: bindingForFirstGoal!.triggerAmount)
                    metricInputCard(symbol: "tray.and.arrow.down", title: strings.save, value: bindingForFirstGoal!.saveAmount)
                }

                settingsPanel(alignment: .center) {
                    TextField(strings.destination, text: bindingForFirstGoal!.destination)
                        .textFieldStyle(.roundedBorder)
                    Picker("", selection: bindingForFirstGoal!.period) {
                        Text(strings.goalPeriod(.daily)).tag(GoalPeriod.daily)
                        Text(strings.goalPeriod(.weekly)).tag(GoalPeriod.weekly)
                        Text(strings.goalPeriod(.monthly)).tag(GoalPeriod.monthly)
                        Text(strings.goalPeriod(.cumulative)).tag(GoalPeriod.cumulative)
                    }
                    .pickerStyle(.segmented)
                    Toggle(isOn: bindingForFirstGoal!.isRepeating) {
                        Label(strings.repeatAction, systemImage: "repeat")
                    }
                    Picker(strings.backfill, selection: bindingForFirstGoal!.backfillPolicy) {
                        Text(strings.backfillPolicy(.merged)).tag(BackfillPolicy.merged)
                        Text(strings.backfillPolicy(.complete)).tag(BackfillPolicy.complete)
                        Text(strings.backfillPolicy(.recentOnly)).tag(BackfillPolicy.recentOnly)
                    }
                }

                settingsPanel(alignment: .center) {
                    HStack(spacing: 12) {
                        Picker(strings.effect, selection: bindingForFirstGoal!.effectStyle) {
                            Label(strings.effectStyle(.restrained), systemImage: "sparkle").tag(EffectStyle.restrained)
                            Label(strings.effectStyle(.celebration), systemImage: "party.popper").tag(EffectStyle.celebration)
                            Label(strings.effectStyle(.ritual), systemImage: "hand.tap").tag(EffectStyle.ritual)
                            Label(strings.effectStyle(.minimal), systemImage: "speaker.slash").tag(EffectStyle.minimal)
                        }

                        Button(action: previewSelectedEffect) {
                            Label(strings.preview, systemImage: "play.circle")
                        }
                        .buttonStyle(.borderedProminent)
                        .help(strings.previewEffect)
                    }
                }
            }
        }
    }

    private var reminderSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            if bindingForFirstGoal != nil {
                settingsPanel(alignment: .center) {
                    Toggle(isOn: bindingForFirstGoal!.reminderAction.enabled) {
                        Label(strings.reminder, systemImage: "bell.badge")
                    }
                    Picker(strings.time, selection: bindingForFirstGoal!.reminderAction.timing) {
                        Text(strings.reminderTiming(.immediate)).tag(ReminderTiming.immediate)
                        Text("20:00").tag(ReminderTiming.todayEvening)
                        Text(strings.reminderTiming(.fixedTime)).tag(ReminderTiming.fixedTime)
                        Text(strings.reminderTiming(.none)).tag(ReminderTiming.none)
                    }
                    .pickerStyle(.segmented)
                    HStack(spacing: 12) {
                        Stepper(strings.hour(bindingForFirstGoal!.reminderAction.fixedHour.wrappedValue), value: bindingForFirstGoal!.reminderAction.fixedHour, in: 0...23)
                        Stepper(strings.minute(bindingForFirstGoal!.reminderAction.fixedMinute.wrappedValue), value: bindingForFirstGoal!.reminderAction.fixedMinute, in: 0...59)
                    }
                }

                settingsPanel(alignment: .center) {
                    TextField(strings.titleTemplate, text: bindingForFirstGoal!.reminderAction.titleTemplate)
                        .textFieldStyle(.roundedBorder)
                    TextField(strings.noteTemplate, text: bindingForFirstGoal!.reminderAction.noteTemplate)
                        .textFieldStyle(.roundedBorder)
                }
            }
        }
    }

    private var systemSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 12) {
                settingsPanel(alignment: .center) {
                    Toggle(isOn: $model.document.settings.loginLaunchPreferred) {
                        Label(strings.login, systemImage: "poweron")
                    }
                    Toggle(isOn: $model.document.settings.quietMode) {
                        Label(strings.quiet, systemImage: "speaker.slash")
                    }
                }

                settingsPanel(alignment: .center) {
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
                IconOnlyButton(symbolName: "tray.and.arrow.down", label: strings.saveSettings) { model.save() }
                IconOnlyButton(symbolName: "power", label: strings.applyLoginLaunch) { model.applyLoginLaunchPreference() }
                IconOnlyButton(symbolName: "arrow.clockwise", label: strings.evaluateGoals) { model.evaluateGoalsNow(showEffect: { _, _ in }) }
            }

            if let notice = model.lastNotice {
                statusBanner(notice, symbol: "checkmark.circle", color: .green)
            }
            if let error = model.lastError {
                statusBanner(error, symbol: "exclamationmark.triangle", color: .orange)
            }
        }
    }

    private func settingsPanel<Content: View>(
        alignment: HorizontalAlignment = .leading,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: alignment, spacing: 12) {
            content()
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: frameAlignment(for: alignment))
        .panelBackground(cornerRadius: 14)
    }

    private func metricInputCard(symbol: String, title: String, value: Binding<Decimal>) -> some View {
        settingsPanel {
            TextField(title, value: value, format: .number)
                .font(.system(size: 24, weight: .bold, design: .rounded))
                .monospacedDigit()
                .multilineTextAlignment(.center)
                .textFieldStyle(.plain)
            Label(title, systemImage: symbol)
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, alignment: .center)
        }
    }

    private func currencyPickerCard(symbol: String, title: String, selection: Binding<String>) -> some View {
        VStack(spacing: 8) {
            Label(title, systemImage: symbol)
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
            Picker(strings.chooseCurrency, selection: selection) {
                ForEach(model.supportedFiatCurrencies, id: \.self) { currency in
                    Text(currency).tag(currency)
                }
            }
            .pickerStyle(.menu)
            .labelsHidden()
            .frame(width: 120)
        }
        .frame(maxWidth: .infinity)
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

    private var languageBinding: Binding<AppLanguage> {
        Binding(
            get: { model.document.settings.displaySettings.language },
            set: { model.setLanguage($0) }
        )
    }

    private var salaryCurrencyBinding: Binding<String> {
        Binding(
            get: { model.document.settings.currencySettings.salaryCurrency },
            set: { model.setSalaryCurrency($0) }
        )
    }

    private var displayCurrencyBinding: Binding<String> {
        Binding(
            get: { model.document.settings.currencySettings.displayCurrency },
            set: { model.setDisplayCurrency($0) }
        )
    }

    private func previewSelectedEffect() {
        guard let goal = bindingForFirstGoal?.wrappedValue else { return }
        let title = goal.name.isEmpty ? strings.effectPreviewTitle : goal.name
        onPreviewEffect(goal.effectStyle, title)
    }

    private func frameAlignment(for alignment: HorizontalAlignment) -> Alignment {
        alignment == .center ? .center : .leading
    }
}

enum SettingsSection: String, CaseIterable, Identifiable {
    case income
    case display
    case schedule
    case goal
    case reminder
    case system

    var id: String { rawValue }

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
