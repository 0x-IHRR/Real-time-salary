import SwiftUI

struct PanelBackground: ViewModifier {
    var cornerRadius: CGFloat = 16

    func body(content: Content) -> some View {
        content
            .background(.thinMaterial, in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(Color.white.opacity(0.22), lineWidth: 1)
            )
            .shadow(color: .black.opacity(0.08), radius: 14, x: 0, y: 8)
    }
}

extension View {
    func panelBackground(cornerRadius: CGFloat = 16) -> some View {
        modifier(PanelBackground(cornerRadius: cornerRadius))
    }

    func popoverGlassBackground() -> some View {
        background(.ultraThinMaterial)
    }

    func subtleHover(cornerRadius: CGFloat = 10, isActive: Bool = false) -> some View {
        modifier(SubtleHoverFeedback(cornerRadius: cornerRadius, isActive: isActive))
    }
}

private struct SubtleHoverFeedback: ViewModifier {
    var cornerRadius: CGFloat
    var isActive: Bool
    @State private var isHovered = false

    func body(content: Content) -> some View {
        content
            .background(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(Color.white.opacity(isHovered && !isActive ? 0.14 : 0))
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(Color.white.opacity(isHovered ? 0.30 : 0), lineWidth: 1)
            )
            .scaleEffect(isHovered ? 1.015 : 1)
            .animation(.easeOut(duration: 0.14), value: isHovered)
            .onHover { isHovered = $0 }
    }
}

struct MetricCard<Content: View>: View {
    var symbolName: String
    var accent: Color
    var accessibilityLabel: String
    @ViewBuilder var content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Image(systemName: symbolName)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(accent)
                Spacer(minLength: 0)
            }

            content
        }
        .padding(14)
        .panelBackground(cornerRadius: 14)
        .accessibilityElement(children: .combine)
        .accessibilityLabel(accessibilityLabel)
    }
}

struct IconRailButton: View {
    var symbolName: String
    var label: String
    var isSelected: Bool = false
    var role: ButtonRole?
    var action: () -> Void

    var body: some View {
        Button(role: role, action: action) {
            Image(systemName: symbolName)
                .font(.system(size: 19, weight: .semibold))
                .frame(width: 44, height: 44)
                .foregroundStyle(isSelected ? Color.white : Color.primary.opacity(0.78))
                .background(
                    RoundedRectangle(cornerRadius: 11, style: .continuous)
                        .fill(isSelected ? Color.accentColor : Color.white.opacity(0.12))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 11, style: .continuous)
                        .stroke(Color.primary.opacity(isSelected ? 0 : 0.08), lineWidth: 1)
                )
                .subtleHover(cornerRadius: 11, isActive: isSelected)
        }
        .buttonStyle(.plain)
        .help(label)
        .accessibilityLabel(label)
    }
}

struct IconOnlyButton: View {
    var symbolName: String
    var label: String
    var role: ButtonRole?
    var action: () -> Void

    var body: some View {
        Button(role: role, action: action) {
            Image(systemName: symbolName)
                .font(.system(size: 15, weight: .semibold))
                .frame(width: 30, height: 28)
                .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                .subtleHover(cornerRadius: 8)
        }
        .buttonStyle(.plain)
        .help(label)
        .accessibilityLabel(label)
    }
}

struct MiniSparkline: View {
    var values: [Double]
    var accent: Color = .accentColor

    var body: some View {
        GeometryReader { proxy in
            let maxValue = max(values.max() ?? 1, 1)
            HStack(alignment: .bottom, spacing: 3) {
                ForEach(Array(values.enumerated()), id: \.offset) { _, value in
                    RoundedRectangle(cornerRadius: 3, style: .continuous)
                        .fill(accent.gradient)
                        .frame(
                            width: max((proxy.size.width - CGFloat(values.count - 1) * 3) / CGFloat(values.count), 3),
                            height: max(proxy.size.height * CGFloat(value / maxValue), 4)
                        )
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomLeading)
        }
        .frame(height: 38)
        .padding(8)
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        .accessibilityHidden(true)
    }
}

struct SegmentChip: View {
    var title: String
    var isSelected: Bool
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 12, weight: .semibold))
                .monospacedDigit()
                .padding(.horizontal, 10)
                .padding(.vertical, 7)
                .foregroundStyle(isSelected ? Color.white : Color.primary)
                .background(
                    RoundedRectangle(cornerRadius: 9, style: .continuous)
                        .fill(isSelected ? Color.accentColor : Color.white.opacity(0.12))
                )
                .subtleHover(cornerRadius: 9, isActive: isSelected)
        }
        .buttonStyle(.plain)
        .help(title)
        .accessibilityLabel(title)
    }
}

struct DayChip: View {
    var title: String
    var isSelected: Bool
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 12, weight: .bold))
                .frame(width: 31, height: 31)
                .foregroundStyle(isSelected ? Color.white : Color.primary)
                .background(
                    RoundedRectangle(cornerRadius: 9, style: .continuous)
                        .fill(isSelected ? Color.accentColor : Color.white.opacity(0.12))
                )
                .subtleHover(cornerRadius: 9, isActive: isSelected)
        }
        .buttonStyle(.plain)
        .help(title)
        .accessibilityLabel(title)
    }
}
