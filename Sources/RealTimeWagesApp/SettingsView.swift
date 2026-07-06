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
        VStack(spacing: 0) {
            topNavigation

            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    sectionHeader
                    selectedContent
                }
                .padding(.horizontal, 14)
                .padding(.top, 12)
                .padding(.bottom, 14)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .scrollIndicators(.hidden)
        }
        .frame(width: 600, height: 360)
        .popoverGlassBackground()
        .onChange(of: model.document.settings.displaySettings.language) { _ in
            onLanguageChange()
        }
    }

    private var topNavigation: some View {
        HStack(spacing: 8) {
            ForEach(SettingsSection.allCases) { section in
                SettingsFunctionButton(
                    symbolName: section.symbolName,
                    label: strings.sectionTitle(section),
                    isSelected: selectedSection == section
                ) {
                    selectedSection = section
                }
            }
        }
        .padding(8)
        .frame(maxWidth: .infinity)
        .background(.thinMaterial)
        .overlay(alignment: .bottom) {
            Rectangle()
                .fill(Color.white.opacity(0.18))
                .frame(height: 1)
        }
    }

    private var sectionHeader: some View {
        HStack(spacing: 10) {
            Image(systemName: selectedSection.symbolName)
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(Color.accentColor)
                .frame(width: 32, height: 32)
                .background(Color.accentColor.opacity(0.12), in: RoundedRectangle(cornerRadius: 9, style: .continuous))

            VStack(alignment: .leading, spacing: 2) {
                Text(strings.sectionTitle(selectedSection))
                    .font(.headline.weight(.semibold))
                Text(strings.sectionCaption(selectedSection))
                    .font(.caption2)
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
        case .partTime:
            partTimeSection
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
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 10) {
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

                    Picker("", selection: incomeDisplayModeBinding) {
                        Label(strings.displayMode(.naturalTime), systemImage: "clock").tag(DisplayMode.naturalTime)
                        Label(strings.displayMode(.workTime), systemImage: "briefcase").tag(DisplayMode.workTime)
                    }
                    .pickerStyle(.segmented)
                    .help(strings.display)
                }
                .frame(maxWidth: .infinity)
            }

            HStack(spacing: 10) {
                incomePreviewCard(
                    symbol: "chart.line.uptrend.xyaxis",
                    title: strings.currentResult,
                    value: model.formattedEarnedAmount
                )
                incomePreviewCard(
                    symbol: "clock",
                    title: strings.ratePreview,
                    value: model.formattedHourlyRate
                )
                incomePreviewCard(
                    symbol: "timer",
                    title: strings.everySecond,
                    value: model.formattedSecondRate
                )
            }

            settingsPanel {
                HStack(spacing: 10) {
                    Image(systemName: model.displayModeSymbolName)
                        .font(.system(size: 19, weight: .semibold))
                        .foregroundStyle(Color.accentColor)
                        .frame(width: 34, height: 34)
                        .background(Color.accentColor.opacity(0.12), in: RoundedRectangle(cornerRadius: 10, style: .continuous))

                    VStack(alignment: .leading, spacing: 3) {
                        Text(strings.calculationRule)
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(.secondary)
                        Text(incomeRuleText)
                            .font(.system(size: 13, weight: .semibold))
                            .lineLimit(1)
                            .minimumScaleFactor(0.76)
                    }

                    Spacer(minLength: 0)
                }
            }
        }
    }

    private var displaySection: some View {
        VStack(alignment: .leading, spacing: 10) {
            settingsPanel {
                Picker(strings.languageTitle, selection: languageBinding) {
                    Text(strings.english).tag(AppLanguage.english)
                    Text(strings.chinese).tag(AppLanguage.simplifiedChinese)
                }
                .pickerStyle(.segmented)
            }

            HStack(spacing: 10) {
                settingsPanel(alignment: .center) {
                    Toggle(isOn: $model.document.settings.displaySettings.showLabel) {
                        Label(strings.label, systemImage: "textformat")
                    }
                    Toggle(isOn: $model.document.settings.displaySettings.compactMode) {
                        Label(strings.compact, systemImage: "rectangle.compress.vertical")
                    }
                    centeredTextField(strings.label, text: $model.document.settings.displaySettings.labelText)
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
                HStack(spacing: 8) {
                    currencyPickerCard(symbol: "banknote", title: strings.salaryCurrency, selection: salaryCurrencyBinding)
                    currencyPickerCard(symbol: "eye", title: strings.displayCurrency, selection: displayCurrencyBinding)
                    Button(action: { model.refreshRates() }) {
                        Label(strings.refreshExchangeRate, systemImage: "arrow.clockwise")
                            .frame(height: 34)
                    }
                    .buttonStyle(.bordered)
                    .help(strings.refreshExchangeRate)
                }
            }
        }
    }

    private var partTimeSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 10) {
                metricInputCard(
                    symbol: "timer",
                    title: strings.hourlyPartTimeRate,
                    value: $model.document.settings.partTimeSettings.hourlyRate
                )

                settingsPanel(alignment: .center) {
                    currencyPickerCard(
                        symbol: "banknote",
                        title: strings.rateCurrency,
                        selection: partTimeCurrencyBinding
                    )

                    Label(strings.estimatedPartTimeEarnings, systemImage: "sum")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.secondary)
                    Text(model.formattedPartTimeWeekEarnings)
                        .font(.system(size: 18, weight: .bold))
                        .monospacedDigit()
                }
            }

            settingsPanel {
                Label(strings.runningTint, systemImage: "paintpalette")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)

                HStack(spacing: 8) {
                    ForEach(model.supportedRunningTints, id: \.self) { tint in
                        Button {
                            model.document.settings.partTimeSettings.runningTint = tint
                        } label: {
                            HStack(spacing: 5) {
                                Circle()
                                    .fill(color(for: tint))
                                    .frame(width: 10, height: 10)
                                Text(strings.runningTint(tint))
                                    .font(.system(size: 12, weight: .semibold))
                                    .lineLimit(1)
                            }
                            .padding(.horizontal, 9)
                            .frame(height: 30)
                            .background(
                                RoundedRectangle(cornerRadius: 9, style: .continuous)
                                    .fill(model.document.settings.partTimeSettings.runningTint == tint ? color(for: tint).opacity(0.16) : Color.white.opacity(0.10))
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 9, style: .continuous)
                                    .stroke(model.document.settings.partTimeSettings.runningTint == tint ? color(for: tint).opacity(0.54) : Color.white.opacity(0.16), lineWidth: 1)
                            )
                        }
                        .buttonStyle(.plain)
                        .help(strings.runningTint(tint))
                    }
                }

                Label(
                    model.isPartTimeTracking ? strings.stopPartTime : strings.startPartTime,
                    systemImage: model.isPartTimeTracking ? "stop.circle.fill" : "play.circle.fill"
                )
                .font(.caption.weight(.semibold))
                .foregroundStyle(color(for: model.document.settings.partTimeSettings.runningTint))
            }
        }
    }

    private var scheduleSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            settingsPanel(alignment: .center) {
                HStack(spacing: 6) {
                    weekdayChip(strings.weekday(1), 1)
                    weekdayChip(strings.weekday(2), 2)
                    weekdayChip(strings.weekday(3), 3)
                    weekdayChip(strings.weekday(4), 4)
                    weekdayChip(strings.weekday(5), 5)
                    weekdayChip(strings.weekday(6), 6)
                    weekdayChip(strings.weekday(7), 7)
                }
            }

            HStack(spacing: 10) {
                timeStepperCard(symbol: "sunrise", title: strings.start, hour: $model.document.settings.workSchedule.start.hour)
                timeStepperCard(symbol: "sunset", title: strings.end, hour: $model.document.settings.workSchedule.end.hour)
            }

            settingsPanel(alignment: .center) {
                Toggle(isOn: $model.document.settings.workSchedule.lunchBreakEnabled) {
                    Label(strings.lunch, systemImage: "fork.knife")
                }
                HStack(spacing: 8) {
                    Stepper(strings.startHour(model.document.settings.workSchedule.lunchStart.hour), value: $model.document.settings.workSchedule.lunchStart.hour, in: 0...23)
                    Stepper(strings.endHour(model.document.settings.workSchedule.lunchEnd.hour), value: $model.document.settings.workSchedule.lunchEnd.hour, in: 0...23)
                }
            }
        }
    }

    private var goalSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            if bindingForFirstGoal != nil {
                settingsPanel(alignment: .center) {
                    Toggle(isOn: bindingForFirstGoal!.enabled) {
                        Label(strings.enabled, systemImage: "power")
                    }
                    centeredTextField(strings.name, text: bindingForFirstGoal!.name)
                    Picker("", selection: bindingForFirstGoal!.kind) {
                        Label(strings.goalKind(.saving), systemImage: "tray.and.arrow.down").tag(GoalKind.saving)
                        Label(strings.goalKind(.reward), systemImage: "gift").tag(GoalKind.reward)
                        Label(strings.goalKind(.achievement), systemImage: "rosette").tag(GoalKind.achievement)
                    }
                    .pickerStyle(.segmented)
                }

                HStack(spacing: 10) {
                    metricInputCard(symbol: "target", title: strings.trigger, value: bindingForFirstGoal!.triggerAmount)
                    settingsPanel(alignment: .center) {
                        currencyPickerCard(symbol: "coloncurrencysign.circle", title: strings.goalCurrency, selection: firstGoalCurrencyBinding)
                    }
                    metricInputCard(symbol: "tray.and.arrow.down", title: strings.save, value: bindingForFirstGoal!.saveAmount)
                }

                settingsPanel(alignment: .center) {
                    centeredTextField(strings.destination, text: bindingForFirstGoal!.destination)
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
                    HStack(spacing: 8) {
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
        VStack(alignment: .leading, spacing: 10) {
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
                    HStack(spacing: 8) {
                        Stepper(strings.hour(bindingForFirstGoal!.reminderAction.fixedHour.wrappedValue), value: bindingForFirstGoal!.reminderAction.fixedHour, in: 0...23)
                        Stepper(strings.minute(bindingForFirstGoal!.reminderAction.fixedMinute.wrappedValue), value: bindingForFirstGoal!.reminderAction.fixedMinute, in: 0...59)
                    }
                }

                settingsPanel(alignment: .center) {
                    centeredTextField(strings.titleTemplate, text: bindingForFirstGoal!.reminderAction.titleTemplate)
                    centeredTextField(strings.noteTemplate, text: bindingForFirstGoal!.reminderAction.noteTemplate)
                }
            }
        }
    }

    private var systemSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 10) {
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
                        .font(.body)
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
        VStack(alignment: alignment, spacing: 10) {
            content()
        }
        .padding(10)
        .frame(maxWidth: .infinity, alignment: frameAlignment(for: alignment))
        .panelBackground(cornerRadius: 12)
    }

    private func metricInputCard(symbol: String, title: String, value: Binding<Decimal>) -> some View {
        settingsPanel {
            TextField(title, value: value, format: .number)
                .font(.system(size: 22, weight: .bold))
                .monospacedDigit()
                .multilineTextAlignment(.center)
                .textFieldStyle(.plain)
            Label(title, systemImage: symbol)
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, alignment: .center)
        }
    }

    private func incomePreviewCard(symbol: String, title: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Label(title, systemImage: symbol)
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .minimumScaleFactor(0.76)

            Text(value)
                .font(.system(size: 15, weight: .bold))
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.62)
        }
        .padding(10)
        .frame(maxWidth: .infinity, minHeight: 66, alignment: .leading)
        .panelBackground(cornerRadius: 12)
    }

    private func currencyPickerCard(symbol: String, title: String, selection: Binding<String>) -> some View {
        VStack(spacing: 6) {
            Label(title, systemImage: symbol)
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
            Picker(strings.chooseCurrency, selection: selection) {
                ForEach(model.supportedFiatCurrencies, id: \.self) { currency in
                    Text("\(model.currencySymbol(for: currency)) \(currency)").tag(currency)
                }
            }
            .pickerStyle(.menu)
            .labelsHidden()
            .frame(width: 104)
        }
        .frame(maxWidth: .infinity)
    }

    private func timeStepperCard(symbol: String, title: String, hour: Binding<Int>) -> some View {
        settingsPanel {
            Label(title, systemImage: symbol)
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
            Stepper("\(hour.wrappedValue):00", value: hour, in: 0...23)
                .font(.system(size: 18, weight: .semibold))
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

    private func centeredTextField(_ title: String, text: Binding<String>) -> some View {
        TextField(title, text: text)
            .multilineTextAlignment(.center)
            .textFieldStyle(.roundedBorder)
    }

    private var bindingForFirstGoal: Binding<Goal>? {
        guard !model.document.settings.goals.isEmpty else { return nil }
        return Binding(
            get: { model.document.settings.goals[0] },
            set: { model.document.settings.goals[0] = $0 }
        )
    }

    private var firstGoalCurrencyBinding: Binding<String> {
        Binding(
            get: {
                model.document.settings.goals.first?.currencyCode ?? model.document.settings.currencySettings.displayCurrency
            },
            set: { model.setFirstGoalCurrency($0) }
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

    private var partTimeCurrencyBinding: Binding<String> {
        Binding(
            get: { model.document.settings.partTimeSettings.rateCurrency },
            set: { model.setPartTimeRateCurrency($0) }
        )
    }

    private var incomeDisplayModeBinding: Binding<DisplayMode> {
        Binding(
            get: { model.document.settings.incomeProfile.displayMode },
            set: { mode in
                model.document.settings.incomeProfile.displayMode = mode
                switch mode {
                case .naturalTime:
                    model.document.settings.incomeProfile.accrualMode = .naturalCalendar
                case .workTime:
                    model.document.settings.incomeProfile.accrualMode = .workday
                }
            }
        )
    }

    private var incomeRuleText: String {
        switch model.document.settings.incomeProfile.displayMode {
        case .naturalTime:
            strings.naturalIncomeRule
        case .workTime:
            strings.workIncomeRule
        }
    }

    private func previewSelectedEffect() {
        guard let goal = bindingForFirstGoal?.wrappedValue else { return }
        let title = goal.name.isEmpty ? strings.effectPreviewTitle : goal.name
        onPreviewEffect(goal.effectStyle, title)
    }

    private func frameAlignment(for alignment: HorizontalAlignment) -> Alignment {
        alignment == .center ? .center : .leading
    }

    private func color(for tint: RunningTint) -> Color {
        switch tint {
        case .green:
            return .green
        case .blue:
            return .blue
        case .orange:
            return .orange
        case .pink:
            return .pink
        case .purple:
            return .purple
        }
    }
}

enum SettingsSection: String, CaseIterable, Identifiable {
    case income
    case display
    case partTime
    case schedule
    case goal
    case reminder
    case system

    var id: String { rawValue }

    var symbolName: String {
        switch self {
        case .income: "dollarsign.circle"
        case .display: "slider.horizontal.3"
        case .partTime: "timer"
        case .schedule: "calendar"
        case .goal: "target"
        case .reminder: "bell.badge"
        case .system: "gearshape"
        }
    }
}

private struct SettingsFunctionButton: View {
    var symbolName: String
    var label: String
    var isSelected: Bool
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Image(systemName: symbolName)
                    .font(.system(size: 18, weight: .semibold))
                Text(label)
                    .font(.system(size: 10, weight: .semibold))
                    .lineLimit(1)
                    .minimumScaleFactor(0.72)
            }
            .foregroundStyle(isSelected ? Color.accentColor : Color.primary.opacity(0.72))
            .frame(maxWidth: .infinity)
            .frame(height: 48)
            .background(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(isSelected ? Color.accentColor.opacity(0.16) : Color.white.opacity(0.10))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .stroke(Color.white.opacity(isSelected ? 0.34 : 0.16), lineWidth: 1)
            )
            .subtleHover(cornerRadius: 12, isActive: isSelected)
            .contentShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
        .buttonStyle(.plain)
        .help(label)
        .accessibilityLabel(label)
    }
}
