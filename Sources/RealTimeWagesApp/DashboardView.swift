import SwiftUI
import RealTimeWagesCore

struct DashboardView: View {
    @ObservedObject var model: AppModel
    var onOpenSettings: () -> Void
    var onQuit: () -> Void

    @State private var selectedTab: DashboardTab = .earnings
    @State private var isShowingClearPartTimeConfirmation = false

    private var strings: AppStrings {
        model.strings
    }

    var body: some View {
        VStack(spacing: 8) {
            header
            tabStrip
            activePanel
            footer
        }
        .padding(10)
        .frame(width: 276)
        .popoverGlassBackground()
        .alert(strings.clearPartTimeTitle, isPresented: $isShowingClearPartTimeConfirmation) {
            Button(strings.cancel, role: .cancel) {}
            Button(strings.clearAll, role: .destructive) {
                model.clearPartTimeRecords()
            }
        } message: {
            Text(strings.clearPartTimeMessage)
        }
    }

    private var header: some View {
        HStack(spacing: 10) {
            Image(systemName: "dollarsign.circle.fill")
                .font(.system(size: 24, weight: .semibold))
                .symbolRenderingMode(.hierarchical)
                .foregroundStyle(Color.accentColor)
                .accessibilityHidden(true)

            Text(model.formattedEarnedAmount)
                .font(.system(size: 24, weight: .bold))
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.72)
                .accessibilityLabel("\(strings.todayEarned) \(model.formattedEarnedAmount)")

            Spacer(minLength: 0)
        }
        .frame(height: 28)
    }

    private var tabStrip: some View {
        HStack(spacing: 4) {
            ForEach(DashboardTab.allCases) { tab in
                DashboardTabButton(
                    symbolName: tab.symbolName,
                    label: strings.dashboardTitle(tab),
                    isSelected: selectedTab == tab
                ) {
                    selectedTab = tab
                }
            }
        }
        .padding(3)
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 13, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 13, style: .continuous)
                .stroke(Color.white.opacity(0.20), lineWidth: 1)
        )
    }

    @ViewBuilder
    private var activePanel: some View {
        switch selectedTab {
        case .earnings:
            earningsPanel
        case .partTime:
            partTimePanel
        case .goal:
            goalPanel
        case .reminder:
            reminderPanel
        case .schedule:
            schedulePanel
        case .system:
            systemPanel
        }
    }

    private var earningsPanel: some View {
        VStack(alignment: .leading, spacing: 7) {
            HStack(spacing: 7) {
                compactMetric(symbol: "clock", value: model.formattedHourlyRate, tint: .secondary)
                compactMetric(symbol: "timer", value: model.formattedSecondRate, tint: .secondary)
            }

            TinySparkline(values: model.sparklineValues)

            HStack(spacing: 7) {
                Image(systemName: model.displayModeSymbolName)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(.secondary)
                Text(model.displayModeHelp)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.78)
                Spacer(minLength: 0)
            }
        }
        .padding(8)
        .compactPanel()
    }

    private var partTimePanel: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(alignment: .leading, spacing: 7) {
                HStack(spacing: 7) {
                    compactMetric(symbol: "timer", value: model.formattedPartTimeCurrentDuration, tint: model.isPartTimeTracking ? .green : .secondary)
                    compactMetric(symbol: "calendar", value: model.formattedPartTimeTodayDuration, tint: .secondary)
                }

                HStack(spacing: 7) {
                    compactMetric(symbol: "sum", value: model.formattedPartTimeWeekDuration, tint: .secondary)
                    compactMetric(symbol: "banknote", value: model.formattedPartTimeWeekEarnings, tint: .green)
                }

                HStack(spacing: 7) {
                    Button(action: { model.togglePartTimeTracking() }) {
                        Label(model.isPartTimeTracking ? strings.stopPartTime : strings.startPartTime, systemImage: model.isPartTimeTracking ? "stop.circle.fill" : "play.circle.fill")
                            .frame(maxWidth: .infinity)
                            .frame(height: 28)
                    }
                    .buttonStyle(.borderedProminent)

                    compactFooterButton(symbolName: "arrow.uturn.backward", label: strings.undo, action: model.undoLastPartTimeEvent)
                        .disabled(!model.canUndoPartTimeEvent)
                        .opacity(model.canUndoPartTimeEvent ? 1 : 0.45)

                    compactFooterButton(symbolName: "trash", label: strings.clearAll, role: .destructive) {
                        isShowingClearPartTimeConfirmation = true
                    }
                    .disabled(!model.canClearPartTimeRecords)
                    .opacity(model.canClearPartTimeRecords ? 1 : 0.45)
                }

                partTimeWeekList

                if let error = model.partTimeErrorText {
                    statusLine(error, symbol: "exclamationmark.triangle", color: .orange)
                } else {
                    statusLine("\(strings.thisMonth): \(model.formattedPartTimeMonthDuration) · \(model.formattedPartTimeMonthEarnings)", symbol: "calendar.badge.clock", color: .secondary)
                }
            }
        }
        .frame(height: 92)
        .padding(8)
        .compactPanel()
    }

    private var partTimeWeekList: some View {
        let visibleBuckets = model.partTimeSummary.weekBuckets.filter { !$0.sessions.isEmpty }
        return VStack(alignment: .leading, spacing: 5) {
            if visibleBuckets.isEmpty {
                Text(strings.noPartTimeRecords)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, minHeight: 34, alignment: .leading)
            } else {
                ForEach(visibleBuckets.prefix(3)) { bucket in
                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            Text(partTimeDayText(bucket.date))
                                .font(.system(size: 11, weight: .semibold))
                            Spacer()
                            Text(durationText(bucket.totalDuration))
                                .font(.system(size: 11, weight: .bold, design: .rounded))
                                .monospacedDigit()
                        }

                        ForEach(bucket.sessions.prefix(2)) { session in
                            HStack(spacing: 5) {
                                Text("\(partTimeTimeText(session.startAt))-\(partTimeTimeText(session.endAt))")
                                    .font(.system(size: 10, weight: .medium, design: .rounded))
                                    .monospacedDigit()
                                Text(durationText(session.duration, compact: true))
                                    .font(.system(size: 10, weight: .semibold, design: .rounded))
                                    .foregroundStyle(.secondary)
                                if let badgeTitle = strings.partTimeSessionBadge(session.endReason) {
                                    Text(badgeTitle)
                                        .font(.system(size: 9, weight: .semibold))
                                        .padding(.horizontal, 5)
                                        .padding(.vertical, 2)
                                        .background(Color.orange.opacity(0.12), in: Capsule(style: .continuous))
                                }
                                Spacer(minLength: 0)
                            }
                        }
                    }
                    .padding(7)
                    .background(Color.white.opacity(0.12), in: RoundedRectangle(cornerRadius: 9, style: .continuous))
                }
            }
        }
        .frame(maxWidth: .infinity, minHeight: 72, alignment: .topLeading)
    }

    private var goalPanel: some View {
        HStack(spacing: 10) {
            ProgressView(value: model.firstGoalProgress)
                .progressViewStyle(.circular)
                .tint(.green)
                .frame(width: 44, height: 44)

            VStack(alignment: .leading, spacing: 3) {
                Text(model.firstGoalProgressText)
                    .font(.system(size: 23, weight: .bold))
                    .monospacedDigit()
                    .lineLimit(1)
                Text(model.firstGoalTargetText)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
            }

            Spacer(minLength: 0)

            Image(systemName: "target")
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(.green)
        }
        .frame(height: 92)
        .padding(8)
        .compactPanel()
    }

    private var reminderPanel: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                Image(systemName: "bell.badge")
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundStyle(.orange)
                Text(model.reminderStateText)
                    .font(.system(size: 22, weight: .bold))
                    .monospacedDigit()
                    .lineLimit(1)
                Spacer(minLength: 0)
            }

            Text(model.reminderDetailText)
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(.secondary)
                .lineLimit(2)
                .minimumScaleFactor(0.82)
        }
        .frame(height: 92, alignment: .leading)
        .padding(8)
        .compactPanel()
    }

    private var schedulePanel: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 7) {
                Image(systemName: "calendar")
                    .font(.system(size: 18, weight: .semibold))
                Text(model.displayModeHelp)
                    .font(.system(size: 14, weight: .semibold))
                    .lineLimit(1)
                    .minimumScaleFactor(0.78)
            }

            HStack(spacing: 6) {
                SegmentChip(title: strings.goalPeriod(.daily), isSelected: true) {}
                SegmentChip(title: strings.goalPeriod(.weekly), isSelected: false) {}
                SegmentChip(title: strings.goalPeriod(.monthly), isSelected: false) {}
                SegmentChip(title: strings.year, isSelected: false) {}
            }
        }
        .frame(height: 92, alignment: .topLeading)
        .padding(8)
        .compactPanel()
    }

    private var systemPanel: some View {
        VStack(alignment: .leading, spacing: 9) {
            HStack(spacing: 8) {
                compactMetric(symbol: "target", value: "\(model.document.history.goalTriggerRecords.count)", tint: .green)
                compactMetric(symbol: "bell.badge", value: "\(model.document.history.reminderCreationRecords.count)", tint: .orange)
            }

            if let notice = model.lastNotice {
                statusLine(notice, symbol: "checkmark.circle", color: .green)
            } else if let error = model.lastError {
                statusLine(error, symbol: "exclamationmark.triangle", color: .orange)
            } else {
                statusLine(strings.ready, symbol: "checkmark.circle", color: .secondary)
            }
        }
        .frame(height: 92, alignment: .topLeading)
        .padding(8)
        .compactPanel()
    }

    private var footer: some View {
        HStack(spacing: 8) {
            compactFooterButton(symbolName: "gearshape", label: strings.settings, action: onOpenSettings)
            compactFooterButton(symbolName: "power", label: strings.quit, role: .destructive, action: onQuit)
        }
    }

    private func compactMetric(symbol: String, value: String, tint: Color) -> some View {
        HStack(spacing: 5) {
            Image(systemName: symbol)
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(tint)
            Text(value)
                .font(.system(size: 12, weight: .semibold))
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.68)
        }
        .padding(.horizontal, 8)
        .frame(maxWidth: .infinity, minHeight: 28)
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 9, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 9, style: .continuous)
                .stroke(Color.white.opacity(0.16), lineWidth: 1)
        )
    }

    private func compactFooterButton(symbolName: String, label: String, role: ButtonRole? = nil, action: @escaping () -> Void) -> some View {
        Button(role: role, action: action) {
            Image(systemName: symbolName)
                .font(.system(size: 16, weight: .semibold))
                .frame(maxWidth: .infinity)
                .frame(height: 30)
                .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                .subtleHover(cornerRadius: 10)
        }
        .buttonStyle(.plain)
        .help(label)
        .accessibilityLabel(label)
    }

    private func statusLine(_ text: String, symbol: String, color: Color) -> some View {
        Label(text, systemImage: symbol)
            .font(.system(size: 12, weight: .medium))
            .foregroundStyle(color)
            .lineLimit(2)
            .minimumScaleFactor(0.78)
    }

    private func durationText(_ duration: TimeInterval, compact: Bool = false) -> String {
        let totalMinutes = max(0, Int(duration.rounded(.down)) / 60)
        let hours = totalMinutes / 60
        let minutes = totalMinutes % 60
        if compact {
            return hours > 0 ? String(format: "%d:%02d", hours, minutes) : "\(minutes)分"
        }
        return "\(hours)小时\(minutes)分钟"
    }

    private func partTimeDayText(_ date: Date) -> String {
        Self.partTimeDayFormatter.string(from: date)
    }

    private func partTimeTimeText(_ date: Date) -> String {
        Self.partTimeTimeFormatter.string(from: date)
    }

    private static let partTimeDayFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_Hans_CN")
        formatter.dateFormat = "E M/d"
        return formatter
    }()

    private static let partTimeTimeFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_Hans_CN")
        formatter.dateFormat = "HH:mm"
        return formatter
    }()
}

private struct DashboardTabButton: View {
    var symbolName: String
    var label: String
    var isSelected: Bool
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: symbolName)
                .font(.system(size: 15, weight: .semibold))
                .frame(width: 35, height: 30)
                .foregroundStyle(isSelected ? Color.accentColor : Color.secondary)
                .background(
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .fill(isSelected ? Color.accentColor.opacity(0.15) : Color.clear)
                )
                .subtleHover(cornerRadius: 10, isActive: isSelected)
        }
        .buttonStyle(.plain)
        .help(label)
        .accessibilityLabel(label)
    }
}

enum DashboardTab: String, CaseIterable, Identifiable {
    case earnings
    case partTime
    case goal
    case reminder
    case schedule
    case system

    var id: String { rawValue }

    var symbolName: String {
        switch self {
        case .earnings: "dollarsign.circle"
        case .partTime: "timer"
        case .goal: "target"
        case .reminder: "bell.badge"
        case .schedule: "calendar"
        case .system: "slider.horizontal.3"
        }
    }
}

private struct TinySparkline: View {
    var values: [Double]

    var body: some View {
        GeometryReader { proxy in
            let maxValue = max(values.max() ?? 1, 1)
            HStack(alignment: .bottom, spacing: 3) {
                ForEach(Array(values.enumerated()), id: \.offset) { _, value in
                    RoundedRectangle(cornerRadius: 2.5, style: .continuous)
                        .fill(Color.accentColor.gradient)
                        .frame(
                            width: max((proxy.size.width - CGFloat(values.count - 1) * 3) / CGFloat(values.count), 3),
                            height: max(proxy.size.height * CGFloat(value / maxValue), 4)
                        )
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomLeading)
        }
        .frame(height: 32)
        .padding(6)
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
        .accessibilityHidden(true)
    }
}

private extension View {
    func compactPanel() -> some View {
        background(.thinMaterial, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(Color.white.opacity(0.22), lineWidth: 1)
            )
    }
}
