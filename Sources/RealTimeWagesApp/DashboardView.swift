import SwiftUI
import RealTimeWagesCore

struct DashboardView: View {
    @ObservedObject var model: AppModel
    var onOpenSettings: () -> Void
    var onEvaluateGoals: () -> Void
    var onQuit: () -> Void

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            VStack(spacing: 12) {
                earningsCard

                HStack(spacing: 12) {
                    goalTile
                    reminderTile
                }

                modeTile
            }
            .frame(width: 328)

            iconRail
        }
        .padding(16)
        .background(
            LinearGradient(
                colors: [
                    Color(nsColor: .windowBackgroundColor),
                    Color.accentColor.opacity(0.12)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .frame(width: 430)
    }

    private var earningsCard: some View {
        MetricCard(symbolName: "dollarsign.circle", accent: .accentColor, accessibilityLabel: "Today earned") {
            HStack(alignment: .firstTextBaseline) {
                Text(model.formattedEarnedAmount)
                    .font(.system(size: 42, weight: .bold, design: .rounded))
                    .monospacedDigit()
                    .lineLimit(1)
                    .minimumScaleFactor(0.72)
                Spacer(minLength: 0)
                Image(systemName: model.displayModeSymbolName)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(.secondary)
                    .help(model.displayModeHelp)
            }

            HStack(spacing: 8) {
                Label(model.formattedHourlyRate, systemImage: "clock")
                Text("·")
                    .foregroundStyle(.tertiary)
                Label(model.formattedSecondRate, systemImage: "timer")
            }
            .font(.system(size: 12, weight: .medium, design: .rounded))
            .foregroundStyle(.secondary)
            .labelStyle(.titleAndIcon)

            MiniSparkline(values: model.sparklineValues, accent: .accentColor)
        }
    }

    private var goalTile: some View {
        MetricCard(symbolName: "target", accent: .green, accessibilityLabel: "Goal progress") {
            HStack(alignment: .center) {
                ProgressView(value: model.firstGoalProgress)
                    .progressViewStyle(.circular)
                    .tint(.green)
                    .frame(width: 34, height: 34)
                VStack(alignment: .leading, spacing: 2) {
                    Text(model.firstGoalProgressText)
                        .font(.system(size: 18, weight: .bold, design: .rounded))
                        .monospacedDigit()
                    Text(model.firstGoalTargetText)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
            }
        }
        .frame(maxWidth: .infinity)
    }

    private var reminderTile: some View {
        MetricCard(symbolName: "bell.badge", accent: .orange, accessibilityLabel: "Reminder status") {
            VStack(alignment: .leading, spacing: 6) {
                Text(model.reminderStateText)
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                    .lineLimit(1)
                Text(model.reminderDetailText)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
        }
        .frame(maxWidth: .infinity)
    }

    private var modeTile: some View {
        HStack(spacing: 8) {
            SegmentChip(title: "日", isSelected: true) {}
            SegmentChip(title: "周", isSelected: false) {}
            SegmentChip(title: "月", isSelected: false) {}
            SegmentChip(title: "累计", isSelected: false) {}
            Spacer(minLength: 0)
            IconOnlyButton(symbolName: "arrow.clockwise", label: "Evaluate goals", action: onEvaluateGoals)
        }
        .padding(10)
        .panelBackground(cornerRadius: 14)
    }

    private var iconRail: some View {
        VStack(spacing: 9) {
            IconRailButton(symbolName: "dollarsign.circle", label: "Earnings", isSelected: true) {}
            IconRailButton(symbolName: "target", label: "Goals") {}
            IconRailButton(symbolName: "bell.badge", label: "Reminders") {}
            IconRailButton(symbolName: "gearshape", label: "Settings", action: onOpenSettings)
            IconRailButton(symbolName: "ellipsis.circle", label: "Quit", role: .destructive, action: onQuit)
        }
    }
}
