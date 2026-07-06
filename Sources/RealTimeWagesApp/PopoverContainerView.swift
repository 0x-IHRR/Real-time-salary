import SwiftUI
import RealTimeWagesCore

@MainActor
final class PopoverRouter: ObservableObject {
    @Published var route: PopoverRoute = .dashboard
}

enum PopoverRoute {
    case dashboard
    case settings
}

struct PopoverContainerView: View {
    @ObservedObject var model: AppModel
    @ObservedObject var router: PopoverRouter
    var onOpenSettings: () -> Void
    var onPreviewEffect: (EffectStyle, String) -> Void
    var onQuit: () -> Void

    var body: some View {
        ZStack(alignment: .topTrailing) {
            switch router.route {
            case .dashboard:
                DashboardView(
                    model: model,
                    onOpenSettings: onOpenSettings,
                    onQuit: onQuit
                )
                .transition(.opacity.combined(with: .scale(scale: 0.985, anchor: .topTrailing)))

            case .settings:
                SettingsView(
                    model: model,
                    onPreviewEffect: onPreviewEffect
                )
                .transition(.opacity.combined(with: .scale(scale: 0.985, anchor: .topTrailing)))
            }
        }
        .animation(.easeInOut(duration: 0.16), value: router.route)
    }
}
