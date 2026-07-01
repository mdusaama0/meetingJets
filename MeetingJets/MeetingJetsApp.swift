import SwiftUI
import AppKit
import Combine

class AppDelegate: NSObject, NSApplicationDelegate {
    let scheduler     = SchedulerService()
    let windowManager = WindowManager()

    private var authCancellable: AnyCancellable?

    func applicationDidFinishLaunching(_ notification: Notification) {
        // Apply dock visibility preference before any windows appear
        let showDock = AppSettings.shared.showInDock
        NSApp.setActivationPolicy(showDock ? .regular : .accessory)

        // Sync launch-at-login status with OS
        LaunchAtLoginManager.shared.refresh()

        // Demo mode is dev-only; ensure it is never active for production users.
        AppSettings.shared.useDemoData = false

        DispatchQueue.main.async {
            self.windowManager.setupWindows(scheduler: self.scheduler)
            self.windowManager.setupMenuBar(scheduler: self.scheduler)
            self.windowManager.showDock()
            self.scheduler.windowManager = self.windowManager
            self.scheduler.start()
        }

        // Wire auth state → calendar service → scheduler
        authCancellable = GoogleAuthService.shared.$authState
            .receive(on: DispatchQueue.main)
            .sink { [weak self] state in
                switch state {
                case .signedIn:
                    guard !AppSettings.shared.useDemoData else { return }
                    GoogleCalendarService.shared.start()
                    self?.scheduler.connectToCalendar()
                case .signedOut:
                    GoogleCalendarService.shared.stop()
                    if !AppSettings.shared.useDemoData {
                        self?.scheduler.disconnectFromCalendar()
                    }
                default:
                    break
                }
            }

        NSWorkspace.shared.notificationCenter.addObserver(
            self, selector: #selector(machineWoke),
            name: NSWorkspace.didWakeNotification, object: nil)

        GoogleAuthService.shared.checkInitialAuth()
    }

    @objc private func machineWoke() {
        guard case .signedIn = GoogleAuthService.shared.authState else { return }
        Task { await GoogleCalendarService.shared.fetchEvents() }
    }

    // MARK: - Dock right-click menu

    func applicationDockMenu(_ sender: NSApplication) -> NSMenu? {
        let menu = NSMenu()

        let runway = NSMenuItem(title: "Show Runway", action: #selector(showRunway), keyEquivalent: "")
        runway.target = self
        menu.addItem(runway)

        let refresh = NSMenuItem(title: "Refresh Calendar", action: #selector(refreshCalendar), keyEquivalent: "")
        refresh.target = self
        menu.addItem(refresh)

        menu.addItem(.separator())

        let quit = NSMenuItem(title: "Quit MeetingJets", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "")
        menu.addItem(quit)

        return menu
    }

    @objc private func showRunway() {
        windowManager.showDock()
    }

    @objc private func refreshCalendar() {
        GoogleCalendarService.shared.manualRefresh()
    }
}

@main
struct MeetingJetsApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    var body: some Scene {
        Settings { EmptyView() }
    }
}
