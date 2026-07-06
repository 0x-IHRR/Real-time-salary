import AppKit
import Foundation
import RealTimeWagesCore
import SwiftUI

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private var statusItem: NSStatusItem?
    private var popover: NSPopover?
    private var timer: Timer?
    private var effectWindow: NSWindow?
    private var localPopoverMonitor: Any?
    private var globalPopoverMonitor: Any?
    private var model: AppModel?
    private let popoverRouter = PopoverRouter()
    private var lifecycleTokens: [NSObjectProtocol] = []
    private var lifecycleDistributedNames: [Notification.Name] = []

    private static let dashboardPopoverSize = NSSize(width: 300, height: 340)
    private static let settingsPopoverSize = NSSize(width: 600, height: 360)

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)

        do {
            let store = try LocalStore.applicationSupportStore()
            let model = AppModel(
                store: store,
                reminderService: EventKitReminderService(),
                rateProvider: FrankfurterRateProvider()
            )
            self.model = model
        } catch {
            let fallbackURL = URL(fileURLWithPath: NSTemporaryDirectory())
                .appendingPathComponent("RealTimeWages-app-state.json")
            self.model = AppModel(
                store: LocalStore(fileURL: fallbackURL),
                reminderService: EventKitReminderService(),
                rateProvider: FrankfurterRateProvider()
            )
        }

        let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        item.button?.target = self
        item.button?.action = #selector(handleStatusItemAction(_:))
        item.button?.sendAction(on: [.leftMouseUp, .rightMouseUp])
        statusItem = item

        updateTitle()
        resetTimer()
        beginObservingLifecycle()
        model?.evaluateStartupBackfill(showEffect: { [weak self] style, title in
            self?.showEffect(style: style, title: title)
        })
    }

    func applicationWillTerminate(_ notification: Notification) {
        timer?.invalidate()
        model?.stopPartTimeTrackingForLifecycle(note: "应用退出时自动结束")
        model?.saveSilently()
    }

    @objc private func handleStatusItemAction(_ sender: NSStatusBarButton) {
        guard let event = NSApp.currentEvent else {
            togglePartTimeTracking()
            return
        }

        switch event.type {
        case .rightMouseUp:
            toggleDashboard()
        case .leftMouseUp:
            if popover?.isShown == true {
                popover?.performClose(nil)
            }
            togglePartTimeTracking()
        default:
            break
        }
    }

    private func toggleDashboard() {
        if popover?.isShown == true {
            popover?.performClose(nil)
            return
        }

        showDashboardPopover()
    }

    private func togglePartTimeTracking() {
        model?.togglePartTimeTracking()
        updateTitle()
    }

    private func showDashboardPopover() {
        guard let model else { return }
        popoverRouter.route = .dashboard

        showPopover(
            contentViewController: makePopoverContentController(model: model),
            size: Self.dashboardPopoverSize
        )
    }

    private func showSettingsInPlace() {
        guard let model else { return }
        popover?.performClose(nil)
        popoverRouter.route = .settings

        DispatchQueue.main.async { [weak self] in
            guard let self else { return }
            self.showPopover(
                contentViewController: self.makePopoverContentController(model: model),
                size: Self.settingsPopoverSize
            )
        }
    }

    private func makePopoverContentController(model: AppModel) -> NSViewController {
        NSHostingController(
            rootView: PopoverContainerView(
                model: model,
                router: popoverRouter,
                onOpenSettings: { [weak self] in
                    self?.showSettingsInPlace()
                },
                onPreviewEffect: { [weak self] style, title in
                    self?.previewEffect(style: style, title: title)
                },
                onQuit: { [weak self] in
                    self?.quit()
                }
            )
        )
    }

    private func showPopover(contentViewController: NSViewController, size: NSSize) {
        guard let button = statusItem?.button else { return }

        let popover = self.popover ?? NSPopover()
        if popover.isShown {
            self.popover = popover
            return
        }

        popover.behavior = .transient
        popover.animates = false
        popover.delegate = self
        popover.contentSize = size
        popover.contentViewController = contentViewController

        NSApp.activate(ignoringOtherApps: true)
        let anchorRect = NSRect(
            x: button.bounds.midX,
            y: button.bounds.minY,
            width: 1,
            height: 1
        )
        popover.show(relativeTo: anchorRect, of: button, preferredEdge: .minY)
        self.popover = popover
        installPopoverDismissMonitors()
    }

    private func installPopoverDismissMonitors() {
        removePopoverDismissMonitors()

        localPopoverMonitor = NSEvent.addLocalMonitorForEvents(matching: [.leftMouseDown, .rightMouseDown]) { [weak self] event in
            guard let self else { return event }
            if self.shouldClosePopover(for: event) {
                self.popover?.performClose(nil)
            }
            return event
        }

        globalPopoverMonitor = NSEvent.addGlobalMonitorForEvents(matching: [.leftMouseDown, .rightMouseDown]) { [weak self] _ in
            Task { @MainActor in
                self?.popover?.performClose(nil)
            }
        }
    }

    private func removePopoverDismissMonitors() {
        if let localPopoverMonitor {
            NSEvent.removeMonitor(localPopoverMonitor)
            self.localPopoverMonitor = nil
        }
        if let globalPopoverMonitor {
            NSEvent.removeMonitor(globalPopoverMonitor)
            self.globalPopoverMonitor = nil
        }
    }

    private func shouldClosePopover(for event: NSEvent) -> Bool {
        guard popover?.isShown == true else { return false }

        if let button = statusItem?.button,
           event.window === button.window {
            return false
        }

        if let popoverWindow = popover?.contentViewController?.view.window,
           event.window === popoverWindow {
            return false
        }

        return true
    }

    @objc private func evaluateGoals() {
        model?.evaluateGoalsNow(showEffect: { [weak self] style, title in
            self?.showEffect(style: style, title: title)
        })
    }

    @objc private func quit() {
        model?.save()
        NSApp.terminate(nil)
    }

    private func resetTimer() {
        timer?.invalidate()
        let interval = model?.document.settings.displaySettings.refreshInterval ?? 1
        timer = Timer.scheduledTimer(withTimeInterval: max(interval, 1), repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.model?.refreshPartTimeDisplayIfNeeded()
                self?.updateTitle()
                self?.evaluateGoals()
            }
        }
    }

    private func updateTitle() {
        let title = model?.statusTitle ?? AppStrings(language: .english).appName
        let attributes: [NSAttributedString.Key: Any] = [
            .font: NSFont.monospacedDigitSystemFont(ofSize: 13, weight: .medium),
            .foregroundColor: statusTitleColor
        ]
        statusItem?.button?.attributedTitle = NSAttributedString(string: title, attributes: attributes)
        statusItem?.button?.toolTip = model?.isPartTimeTracking == true ? "左击停止兼职工时，右击查看状态" : "左击开始兼职工时，右击查看状态"
    }

    private var statusTitleColor: NSColor {
        guard model?.isPartTimeTracking == true else { return .labelColor }
        switch model?.document.settings.partTimeSettings.runningTint ?? .green {
        case .green:
            return .systemGreen
        case .blue:
            return .systemBlue
        case .orange:
            return .systemOrange
        case .pink:
            return .systemPink
        case .purple:
            return .systemPurple
        }
    }

    private func beginObservingLifecycle() {
        guard lifecycleTokens.isEmpty else { return }

        let workspaceCenter = NSWorkspace.shared.notificationCenter
        lifecycleTokens.append(
            workspaceCenter.addObserver(
                forName: NSWorkspace.willSleepNotification,
                object: nil,
                queue: .main
            ) { [weak self] _ in
                Task { @MainActor in
                    self?.autoStopPartTimeTracking(note: "系统休眠时自动结束")
                }
            }
        )
        lifecycleTokens.append(
            workspaceCenter.addObserver(
                forName: NSWorkspace.willPowerOffNotification,
                object: nil,
                queue: .main
            ) { [weak self] _ in
                Task { @MainActor in
                    self?.autoStopPartTimeTracking(note: "系统关机时自动结束")
                }
            }
        )

        let distributedCenter = DistributedNotificationCenter.default()
        let lockedName = Notification.Name("com.apple.screenIsLocked")
        lifecycleDistributedNames = [lockedName]
        distributedCenter.addObserver(
            self,
            selector: #selector(handleScreenLocked),
            name: lockedName,
            object: nil
        )
    }

    @objc private func handleScreenLocked() {
        autoStopPartTimeTracking(note: "系统锁屏时自动结束")
    }

    private func autoStopPartTimeTracking(note: String) {
        model?.stopPartTimeTrackingForLifecycle(note: note)
        updateTitle()
    }

    private func showEffect(style: EffectStyle, title: String) {
        showEffect(style: style, title: title, isPreview: false)
    }

    private func previewEffect(style: EffectStyle, title: String) {
        showEffect(style: style, title: title, isPreview: true)
    }

    private func showEffect(style: EffectStyle, title: String, isPreview: Bool) {
        guard style != .minimal || isPreview else { return }

        let screenFrame = NSScreen.main?.frame ?? NSRect(x: 0, y: 0, width: 800, height: 600)
        let window = NSWindow(
            contentRect: screenFrame,
            styleMask: [.borderless],
            backing: .buffered,
            defer: false
        )
        window.level = .floating
        window.backgroundColor = NSColor.black.withAlphaComponent(style == .celebration ? 0.22 : 0.12)
        window.isOpaque = false
        window.ignoresMouseEvents = true

        let label = NSTextField(labelWithString: effectText(style: style, title: title))
        label.font = NSFont.systemFont(ofSize: style == .celebration ? 42 : 28, weight: .semibold)
        label.textColor = .white
        label.alignment = .center
        label.frame = NSRect(x: 0, y: 0, width: screenFrame.width, height: 120)
        label.centerInSuperviewLike(frame: screenFrame)

        let content = NSView(frame: screenFrame)
        content.addSubview(label)
        window.contentView = content
        window.orderFrontRegardless()
        effectWindow = window

        DispatchQueue.main.asyncAfter(deadline: .now() + 1.6) { [weak self] in
            self?.effectWindow?.orderOut(nil)
            self?.effectWindow = nil
        }
    }

    private func effectText(style: EffectStyle, title: String) -> String {
        let language = model?.document.settings.displaySettings.language ?? .english
        return AppStrings(language: language).effectText(style: style, title: title)
    }
}

extension AppDelegate: NSPopoverDelegate {
    func popoverDidClose(_ notification: Notification) {
        removePopoverDismissMonitors()
    }
}

private extension NSView {
    func centerInSuperviewLike(frame: NSRect) {
        self.frame.origin = CGPoint(
            x: (frame.width - self.frame.width) / 2,
            y: (frame.height - self.frame.height) / 2
        )
    }
}

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.run()
