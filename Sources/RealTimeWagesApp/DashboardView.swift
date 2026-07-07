import SwiftUI
import RealTimeWagesCore

struct DashboardView: View {
    @ObservedObject var model: AppModel
    var onOpenSettings: () -> Void
    var onQuit: () -> Void

    private static let panelHeight: CGFloat = 116

    @State private var selectedTab: DashboardTab = .earnings
    @State private var isShowingClearPartTimeConfirmation = false
    @State private var moneyQuoteIndex = Int.random(in: 0..<8)

    private var strings: AppStrings {
        model.strings
    }

    var body: some View {
        VStack(spacing: 6) {
            header
            tabStrip
            activePanel
                .frame(height: Self.panelHeight)
            Spacer(minLength: 0)
            footer
        }
        .padding(10)
        .frame(width: 276, height: 258)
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

            HStack(alignment: .lastTextBaseline, spacing: 10) {
                Text(model.formattedEarnedAmount)
                    .font(.system(size: 24, weight: .bold))
                    .monospacedDigit()
                    .lineLimit(1)
                    .minimumScaleFactor(0.72)

                Spacer(minLength: 8)

                Text(model.currentEarningsPeriodTitle)
                    .font(.system(size: 24, weight: .bold))
                    .lineLimit(1)
                    .minimumScaleFactor(0.62)
                    .offset(y: -2)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.trailing, 10)
            .accessibilityLabel("\(model.currentEarningsPeriodTitle) \(model.formattedEarnedAmount)")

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
        VStack(spacing: 7) {
            HStack(spacing: 7) {
                compactMetric(symbol: "calendar.badge.clock", value: model.formattedYesterdayEarnings, tint: .secondary)
                compactMetric(symbol: "sum", value: model.formattedTotalEarnings, tint: .green)
            }

            HStack(spacing: 7) {
                compactMetric(symbol: "clock", value: model.formattedHourlyRate, tint: .secondary)
                compactMetric(symbol: "timer", value: model.formattedSecondRate, tint: .secondary)
            }

        }
        .padding(8)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
        .compactPanel()
        .onAppear {
            moneyQuoteIndex = Int.random(in: 0..<8)
        }
    }

    private var partTimePanel: some View {
        VStack(spacing: 6) {
            HStack(spacing: 7) {
                compactMetric(symbol: "timer", value: model.formattedPartTimeCurrentDuration, tint: model.isPartTimeTracking ? .green : .secondary)
                compactMetric(symbol: "calendar", value: model.formattedPartTimeTodayDuration, tint: .secondary)
            }

            HStack(spacing: 7) {
                compactMetric(symbol: "sum", value: model.formattedPartTimeWeekDuration, tint: .secondary)
                compactMetric(symbol: "banknote", value: model.formattedPartTimeWeekEarnings, tint: .green)
            }

            HStack(spacing: 7) {
                partTimePrimaryButton

                compactFooterButton(symbolName: "arrow.uturn.backward", label: strings.undo, action: model.undoLastPartTimeEvent)
                    .frame(width: 46)
                    .disabled(!model.canUndoPartTimeEvent)
                    .opacity(model.canUndoPartTimeEvent ? 1 : 0.45)

                compactFooterButton(symbolName: "trash", label: strings.clearAll, role: .destructive) {
                    isShowingClearPartTimeConfirmation = true
                }
                .frame(width: 46)
                .disabled(!model.canClearPartTimeRecords)
                .opacity(model.canClearPartTimeRecords ? 1 : 0.45)
            }

            if let error = model.partTimeErrorText {
                statusLine(error, symbol: "exclamationmark.triangle", color: .orange)
                    .frame(maxWidth: .infinity)
            }
        }
        .padding(7)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
        .compactPanel()
    }

    private var partTimePrimaryButton: some View {
        Button(action: { model.togglePartTimeTracking() }) {
            Label(
                model.isPartTimeTracking ? strings.stopPartTime : strings.startPartTime,
                systemImage: model.isPartTimeTracking ? "stop.circle.fill" : "play.circle.fill"
            )
            .font(.system(size: 12, weight: .semibold))
            .lineLimit(1)
            .minimumScaleFactor(0.82)
            .frame(maxWidth: .infinity)
            .frame(height: 30)
            .foregroundStyle(.white)
            .background(Color.accentColor, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
            .subtleHover(cornerRadius: 10, isActive: true)
        }
        .buttonStyle(.plain)
        .help(model.isPartTimeTracking ? strings.stopPartTime : strings.startPartTime)
        .accessibilityLabel(model.isPartTimeTracking ? strings.stopPartTime : strings.startPartTime)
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
        .padding(8)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
        .compactPanel()
    }

    private var reminderPanel: some View {
        VStack(spacing: 8) {
            HStack(spacing: 8) {
                Image(systemName: "bell.badge")
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundStyle(.orange)
                Text(model.reminderStateText)
                    .font(.system(size: 22, weight: .bold))
                    .monospacedDigit()
                    .lineLimit(1)
            }

            Text(model.reminderDetailText)
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .minimumScaleFactor(0.82)
        }
        .padding(8)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
        .compactPanel()
    }

    private var schedulePanel: some View {
        VStack(spacing: 11) {
            HStack(spacing: 7) {
                Image(systemName: "calendar")
                    .font(.system(size: 18, weight: .semibold))
                Text(model.displayModeHelp)
                    .font(.system(size: 14, weight: .semibold))
                    .lineLimit(1)
                    .minimumScaleFactor(0.78)
            }

            HStack(spacing: 6) {
                ForEach(EarningsDisplayPeriod.allCases) { period in
                    SegmentChip(
                        title: strings.earningsDisplayPeriod(period),
                        isSelected: model.earningsDisplayPeriod == period
                    ) {
                        model.earningsDisplayPeriod = period
                    }
                }
            }
        }
        .padding(8)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
        .compactPanel()
    }

    private var systemPanel: some View {
        VStack(spacing: 10) {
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
        .padding(8)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
        .compactPanel()
    }

    private var footer: some View {
        ZStack {
            quoteWatermark(strings.moneyQuote(moneyQuoteIndex))
                .allowsHitTesting(false)

            HStack(spacing: 8) {
                compactFooterButton(symbolName: "gearshape", label: strings.settings, action: onOpenSettings)
                compactFooterButton(symbolName: "power", label: strings.quit, role: .destructive, action: onQuit)
            }
        }
        .frame(height: 30)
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
        WatermarkFooterButton(symbolName: symbolName, label: label, role: role, action: action)
    }

    private func statusLine(_ text: String, symbol: String, color: Color) -> some View {
        Label(text, systemImage: symbol)
            .font(.system(size: 12, weight: .medium))
            .foregroundStyle(color)
            .multilineTextAlignment(.center)
            .lineLimit(2)
            .minimumScaleFactor(0.78)
    }

    private func quoteWatermark(_ quote: (quote: String, author: String)) -> some View {
        VStack(spacing: 0) {
            Text(quote.quote)
                .font(.system(size: 10.5, weight: .bold, design: .rounded))
                .multilineTextAlignment(.center)
                .lineLimit(1)
                .minimumScaleFactor(0.52)
                .frame(maxWidth: .infinity, alignment: .center)

            Text("--\(quote.author)")
                .font(.system(size: 9, weight: .bold, design: .rounded))
                .lineLimit(1)
                .minimumScaleFactor(0.65)
                .frame(maxWidth: .infinity, alignment: .trailing)
        }
            .foregroundStyle(
                LinearGradient(
                    colors: [
                        Color(red: 0.02, green: 0.48, blue: 1.00).opacity(0.72),
                        Color(red: 0.10, green: 0.70, blue: 0.42).opacity(0.70),
                        Color(red: 0.96, green: 0.58, blue: 0.08).opacity(0.70)
                    ],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
        .padding(.horizontal, 14)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
    }

}

private struct WatermarkFooterButton: View {
    var symbolName: String
    var label: String
    var role: ButtonRole?
    var action: () -> Void

    @State private var isHovered = false

    var body: some View {
        Button(role: role, action: action) {
            Image(systemName: symbolName)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(.primary.opacity(isHovered ? 0.82 : 0))
                .frame(maxWidth: .infinity)
                .frame(height: 30)
                .background(
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .fill(.thinMaterial.opacity(isHovered ? 1 : 0))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .stroke(Color.white.opacity(isHovered ? 0.30 : 0), lineWidth: 1)
                )
                .scaleEffect(isHovered ? 1.015 : 1)
        }
        .buttonStyle(.plain)
        .help(label)
        .accessibilityLabel(label)
        .animation(.easeOut(duration: 0.14), value: isHovered)
        .onHover { isHovered = $0 }
    }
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

private extension View {
    func compactPanel() -> some View {
        background(.thinMaterial, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(Color.white.opacity(0.22), lineWidth: 1)
            )
    }
}
