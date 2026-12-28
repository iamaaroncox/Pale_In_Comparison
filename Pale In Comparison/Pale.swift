import AppKit
import Combine
import ServiceManagement

/// Owns the config, keeps the overlay in sync with it, and enforces the lock.
@MainActor
final class Pale: NSObject, NSApplicationDelegate, ObservableObject {
    @Published var config = Pale.loadConfig() {
        didSet {
            UserDefaults.standard.set(try? JSONEncoder().encode(config), forKey: "config")
            render()
        }
    }

    static let maximumLock: TimeInterval = 3 * 24 * 3600

    private var windows: [OverlayWindow] = []

    /// macOS uses this agent to start Pale at login and reopen it after a force quit.
    private let agent = SMAppService.agent(plistName: "com.AaronCox.pale.plist")
    private let isAgentCopy = ProcessInfo.processInfo.environment["XPC_SERVICE_NAME"] == "com.AaronCox.pale"

    private var survivesForceQuit: Bool { agent.status == .enabled }

    func applicationDidFinishLaunching(_ notification: Notification) {
        #if !DEBUG
        if !isAgentCopy {
            do { try agent.register() } catch { NSLog("Pale could not register its agent: \(error)") }
        }
        #endif
        NotificationCenter.default.addObserver(
            self, selector: #selector(coverScreens),
            name: NSApplication.didChangeScreenParametersNotification, object: nil)
        coverScreens()
        tick()
        Timer.scheduledTimer(timeInterval: 2, target: self, selector: #selector(tick),
                             userInfo: nil, repeats: true)
    }

    /// Freezes every control until `date`, or for 3 days if that's sooner.
    /// There is no way to undo this from the app. Does nothing if `date` has passed or the filter is too strong.
    func lock(until date: Date) {
        guard config.canLock, !config.isLocked(), date > Date() else { return }
        config.lockUntil = min(date, Date().addingTimeInterval(Pale.maximumLock))
    }

    func quit() {
        guard !config.isLocked() else { return }
        if survivesForceQuit {
            do { try agent.unregister() } catch { NSLog("Pale could not unregister its agent: \(error)") }
        }
        NSApp.terminate(nil)
    }

    /// Puts one overlay on every display. Runs again whenever the displays change.
    @objc private func coverScreens() {
        windows.forEach { $0.close() }
        windows = NSScreen.screens.map { OverlayWindow(screen: $0) }
        render()
        windows.forEach { $0.orderFrontRegardless() }
    }

    /// Ends an expired lock.
    @objc private func tick() {
        // The copy opened by hand steps aside once the agent's copy is running.
        if !isAgentCopy, survivesForceQuit, NSRunningApplication.runningApplications(
            withBundleIdentifier: Bundle.main.bundleIdentifier ?? "").count > 1 { exit(0) }

        if config.lockUntil != nil, !config.isLocked() { config.lockUntil = nil }
    }

    private func render() {
        windows.forEach { $0.apply(config.settings, enabled: config.enabled) }
    }

    private static func loadConfig() -> PaleConfig {
        let data = UserDefaults.standard.data(forKey: "config") ?? Data()
        return (try? JSONDecoder().decode(PaleConfig.self, from: data)) ?? PaleConfig()
    }
}
