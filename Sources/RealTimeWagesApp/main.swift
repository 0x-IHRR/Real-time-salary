import AppKit
import Foundation
import RealTimeWagesCore
import SwiftUI

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private var statusItem: NSStatusItem?
    private var timer: Timer?
    private var settingsWindow: NSWindow?
    private var effectWindow: NSWindow?
    private var model: AppModel?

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
        item.button?.action = #selector(showMenu)
        statusItem = item

        updateTitle()
        resetTimer()
        model?.evaluateStartupBackfill(showEffect: { [weak self] style, title in
            self?.showEffect(style: style, title: title)
        })
    }

    func applicationWillTerminate(_ notification: Notification) {
        timer?.invalidate()
    }

    @objc private func showMenu() {
        guard let model else { return }
        let menu = NSMenu()

        menu.addItem(NSMenuItem(title: model.preciseSummary, action: nil, keyEquivalent: ""))
        menu.addItem(NSMenuItem(title: model.firstGoalSummary, action: nil, keyEquivalent: ""))
        if let notice = model.lastNotice {
            menu.addItem(NSMenuItem(title: notice, action: nil, keyEquivalent: ""))
        }
        if let error = model.lastError {
            menu.addItem(NSMenuItem(title: error, action: nil, keyEquivalent: ""))
        }
        menu.addItem(.separator())
        menu.addItem(NSMenuItem(title: "Evaluate Goals Now", action: #selector(evaluateGoals), keyEquivalent: "e"))
        menu.addItem(NSMenuItem(title: "Settings...", action: #selector(openSettings), keyEquivalent: ","))
        menu.addItem(.separator())
        menu.addItem(NSMenuItem(title: "Quit Real-Time Wages", action: #selector(quit), keyEquivalent: "q"))

        statusItem?.menu = menu
        statusItem?.button?.performClick(nil)
        statusItem?.menu = nil
    }

    @objc private func openSettings() {
        guard let model else { return }
        if let settingsWindow {
            settingsWindow.makeKeyAndOrderFront(nil)
            NSApp.activate(ignoringOtherApps: true)
            return
        }

        let hosting = NSHostingController(rootView: SettingsView(model: model))
        let window = NSWindow(contentViewController: hosting)
        window.title = "Real-Time Wages Settings"
        window.styleMask = [.titled, .closable, .miniaturizable]
        window.isReleasedWhenClosed = false
        window.center()
        window.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
        settingsWindow = window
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
                self?.updateTitle()
                self?.evaluateGoals()
            }
        }
    }

    private func updateTitle() {
        statusItem?.button?.title = model?.statusTitle ?? "Real-Time Wages"
    }

    private func showEffect(style: EffectStyle, title: String) {
        guard style != .minimal else { return }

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
        switch style {
        case .restrained:
            return "\(title) reached"
        case .celebration:
            return "Goal reached: \(title)"
        case .ritual:
            return "Time to act: \(title)"
        case .minimal:
            return title
        }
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
