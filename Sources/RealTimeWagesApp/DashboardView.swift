import SwiftUI
import RealTimeWagesCore

struct DashboardView: View {
    @ObservedObject var model: AppModel
    var onOpenSettings: () -> Void
    var onEvaluateGoals: () -> Void
    var onQuit: () -> Void

    @State private var selectedTab: DashboardTab = .earnings

    var body: some View {
        VStack(spacing: 18) {
            header
            tabStrip
            activePanel
            footer
        }
        .padding(18)
        .frame(width: 360)
        .background(Color(nsColor: .windowBackgroundColor))
    }

    private var header: some View {
        VStack(spacing: 8) {
            Image(systemName: "dollarsign.circle.fill")
                .font(.system(size: 44, weight: .semibold))
                .symbolRenderingMode(.hierarchical)
                .foregroundStyle(Color.accentColor)
                .accessibilityLabel("Real-Time Wages")

            Text(model.formattedEarnedAmount)
                .font(.system(size: 34, weight: .bold, design: .rounded))
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.75)
                .accessibilityLabel("Today earned \(model.formattedEarnedAmount)")
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 4)
    }

    private var tabStrip: some View {
        HStack(spacing: 8) {
            ForEach(DashboardTab.allCases) { tab in
                DashboardTabButton(
                    symbolName: tab.symbolName,
                    label: tab.title,
                    isSelected: selectedTab == tab
                ) {
                    selectedTab = tab
                }
            }
        }
        .padding(6)
        .background(Color(nsColor: .controlBackgroundColor).opacity(0.76), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(Color.primary.opacity(0.08), lineWidth: 1)
        )
    }

    @ViewBuilder
    private var activePanel: some View {
        switch selectedTab {
        case .earnings:
            earningsPanel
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
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 12) {
                compactMetric(symbol: "clock", value: model.formattedHourlyRate, tint: .secondary)
                compactMetric(symbol: "timer", value: model.formattedSecondRate, tint: .secondary)
            }

            MiniSparkline(values: model.sparklineValues, accent: .accentColor)

            HStack {
                Image(systemName: model.displayModeSymbolName)
                    .foregroundStyle(.secondary)
                Text(model.displayModeHelp)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Spacer()
                IconOnlyButton(symbolName: "arrow.clockwise", label: "Evaluate goals", action: onEvaluateGoals)
            }
        }
        .padding(16)
        .panelBackground(cornerRadius: 18)
    }

    private var goalPanel: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 14) {
                ProgressView(value: model.firstGoalProgress)
                    .progressViewStyle(.circular)
                    .tint(.green)
                    .frame(width: 52, height: 52)
                VStack(alignment: .leading, spacing: 4) {
                    Text(model.firstGoalProgressText)
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .monospacedDigit()
                    Text(model.firstGoalTargetText)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Image(systemName: "target")
                    .font(.system(size: 24, weight: .semibold))
                    .foregroundStyle(.green)
            }
        }
        .padding(16)
        .panelBackground(cornerRadius: 18)
    }

    private var reminderPanel: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "bell.badge")
                    .font(.system(size: 26, weight: .semibold))
                    .foregroundStyle(.orange)
                Spacer()
                Text(model.reminderStateText)
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .monospacedDigit()
            }
            Text(model.reminderDetailText)
                .font(.callout)
                .foregroundStyle(.secondary)
                .lineLimit(1)
        }
        .padding(16)
        .panelBackground(cornerRadius: 18)
    }

    private var schedulePanel: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "calendar")
                    .font(.system(size: 24, weight: .semibold))
                Text(model.displayModeHelp)
                    .font(.system(size: 18, weight: .semibold, design: .rounded))
                Spacer()
            }
            HStack(spacing: 8) {
                SegmentChip(title: "日", isSelected: true) {}
                SegmentChip(title: "周", isSelected: false) {}
                SegmentChip(title: "月", isSelected: false) {}
                SegmentChip(title: "累计", isSelected: false) {}
            }
        }
        .padding(16)
        .panelBackground(cornerRadius: 18)
    }

    private var systemPanel: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                compactMetric(symbol: "target", value: "\(model.document.history.goalTriggerRecords.count)", tint: .green)
                compactMetric(symbol: "bell.badge", value: "\(model.document.history.reminderCreationRecords.count)", tint: .orange)
            }
            if let notice = model.lastNotice {
                statusLine(notice, symbol: "checkmark.circle", color: .green)
            } else if let error = model.lastError {
                statusLine(error, symbol: "exclamationmark.triangle", color: .orange)
            } else {
                statusLine("Ready", symbol: "checkmark.circle", color: .secondary)
            }
        }
        .padding(16)
        .panelBackground(cornerRadius: 18)
    }

    private var footer: some View {
        HStack(spacing: 12) {
            Button(action: onOpenSettings) {
                Label("设置", systemImage: "gearshape")
                    .frame(maxWidth: .infinity)
                    .frame(height: 40)
            }
            .buttonStyle(.plain)
            .background(Color(nsColor: .controlBackgroundColor), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            .help("Settings")
            .accessibilityLabel("Settings")

            Button(action: onQuit) {
                Label("退出", systemImage: "power")
                    .frame(maxWidth: .infinity)
                    .frame(height: 40)
            }
            .buttonStyle(.plain)
            .background(Color(nsColor: .controlBackgroundColor), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            .help("Quit")
            .accessibilityLabel("Quit")
        }
    }

    private func compactMetric(symbol: String, value: String, tint: Color) -> some View {
        HStack(spacing: 6) {
            Image(systemName: symbol)
                .foregroundStyle(tint)
            Text(value)
                .font(.system(size: 13, weight: .semibold, design: .rounded))
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.75)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .frame(maxWidth: .infinity)
        .background(Color(nsColor: .controlBackgroundColor).opacity(0.70), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
    }

    private func statusLine(_ text: String, symbol: String, color: Color) -> some View {
        Label(text, systemImage: symbol)
            .font(.caption)
            .foregroundStyle(color)
            .lineLimit(2)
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
                .font(.system(size: 18, weight: .semibold))
                .frame(width: 44, height: 44)
                .foregroundStyle(isSelected ? Color.accentColor : Color.secondary)
                .background(
                    RoundedRectangle(cornerRadius: 13, style: .continuous)
                        .fill(isSelected ? Color.accentColor.opacity(0.14) : Color.clear)
                )
        }
        .buttonStyle(.plain)
        .help(label)
        .accessibilityLabel(label)
    }
}

private enum DashboardTab: String, CaseIterable, Identifiable {
    case earnings
    case goal
    case reminder
    case schedule
    case system

    var id: String { rawValue }

    var title: String {
        switch self {
        case .earnings: "Earnings"
        case .goal: "Goal"
        case .reminder: "Reminder"
        case .schedule: "Period"
        case .system: "System"
        }
    }

    var symbolName: String {
        switch self {
        case .earnings: "dollarsign.circle"
        case .goal: "target"
        case .reminder: "bell.badge"
        case .schedule: "calendar"
        case .system: "slider.horizontal.3"
        }
    }
}
