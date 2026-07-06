import SwiftUI
import RealTimeWagesCore

struct DashboardView: View {
    @ObservedObject var model: AppModel
    var onOpenSettings: () -> Void
    var onEvaluateGoals: () -> Void
    var onQuit: () -> Void

    @State private var selectedTab: DashboardTab = .earnings

    var body: some View {
        VStack(spacing: 8) {
            header
            tabStrip
            activePanel
            footer
        }
        .padding(10)
        .frame(width: 276)
        .background(Color(nsColor: .windowBackgroundColor))
    }

    private var header: some View {
        HStack(spacing: 10) {
            Image(systemName: "dollarsign.circle.fill")
                .font(.system(size: 24, weight: .semibold))
                .symbolRenderingMode(.hierarchical)
                .foregroundStyle(Color.accentColor)
                .accessibilityHidden(true)

            Text(model.formattedEarnedAmount)
                .font(.system(size: 24, weight: .bold, design: .rounded))
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.72)
                .accessibilityLabel("Today earned \(model.formattedEarnedAmount)")

            Spacer(minLength: 0)

            IconOnlyButton(symbolName: "arrow.clockwise", label: "Evaluate goals", action: onEvaluateGoals)
        }
        .frame(height: 28)
    }

    private var tabStrip: some View {
        HStack(spacing: 4) {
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
        .padding(3)
        .background(Color(nsColor: .controlBackgroundColor).opacity(0.86), in: RoundedRectangle(cornerRadius: 13, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 13, style: .continuous)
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

    private var goalPanel: some View {
        HStack(spacing: 10) {
            ProgressView(value: model.firstGoalProgress)
                .progressViewStyle(.circular)
                .tint(.green)
                .frame(width: 44, height: 44)

            VStack(alignment: .leading, spacing: 3) {
                Text(model.firstGoalProgressText)
                    .font(.system(size: 23, weight: .bold, design: .rounded))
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
                    .font(.system(size: 22, weight: .bold, design: .rounded))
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
                    .font(.system(size: 14, weight: .semibold, design: .rounded))
                    .lineLimit(1)
                    .minimumScaleFactor(0.78)
            }

            HStack(spacing: 6) {
                SegmentChip(title: "日", isSelected: true) {}
                SegmentChip(title: "周", isSelected: false) {}
                SegmentChip(title: "月", isSelected: false) {}
                SegmentChip(title: "年", isSelected: false) {}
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
                statusLine("Ready", symbol: "checkmark.circle", color: .secondary)
            }
        }
        .frame(height: 92, alignment: .topLeading)
        .padding(8)
        .compactPanel()
    }

    private var footer: some View {
        HStack(spacing: 8) {
            compactFooterButton(symbolName: "gearshape", label: "Settings", action: onOpenSettings)
            compactFooterButton(symbolName: "power", label: "Quit", role: .destructive, action: onQuit)
        }
    }

    private func compactMetric(symbol: String, value: String, tint: Color) -> some View {
        HStack(spacing: 5) {
            Image(systemName: symbol)
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(tint)
            Text(value)
                .font(.system(size: 12, weight: .semibold, design: .rounded))
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.68)
        }
        .padding(.horizontal, 8)
        .frame(maxWidth: .infinity, minHeight: 28)
        .background(Color(nsColor: .controlBackgroundColor).opacity(0.78), in: RoundedRectangle(cornerRadius: 9, style: .continuous))
    }

    private func compactFooterButton(symbolName: String, label: String, role: ButtonRole? = nil, action: @escaping () -> Void) -> some View {
        Button(role: role, action: action) {
            Image(systemName: symbolName)
                .font(.system(size: 16, weight: .semibold))
                .frame(maxWidth: .infinity)
                .frame(height: 30)
                .background(Color(nsColor: .controlBackgroundColor).opacity(0.82), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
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
                .frame(width: 41, height: 30)
                .foregroundStyle(isSelected ? Color.accentColor : Color.secondary)
                .background(
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .fill(isSelected ? Color.accentColor.opacity(0.15) : Color.clear)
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
        .background(Color(nsColor: .controlBackgroundColor).opacity(0.78), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
        .accessibilityHidden(true)
    }
}

private extension View {
    func compactPanel() -> some View {
        background(.regularMaterial, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(Color.primary.opacity(0.08), lineWidth: 1)
            )
    }
}
