import Foundation
import Combine
import AppKit

enum AutoJoinTiming: String, CaseIterable {
    case onTime            = "onTime"
    case thirtySecondsLate = "thirtySecondsLate"
    case manualOnly        = "manualOnly"

    var label: String {
        switch self {
        case .onTime:            return "On time"
        case .thirtySecondsLate: return "30s late"
        case .manualOnly:        return "Manual only"
        }
    }
}

enum DockPosition: String, CaseIterable {
    case left, right, top, bottom
    var isHorizontal: Bool { self == .top || self == .bottom }
    var icon: String {
        switch self {
        case .left:   return "sidebar.left"
        case .right:  return "sidebar.right"
        case .top:    return "dock.rectangle"
        case .bottom: return "dock.rectangle"
        }
    }
    var label: String { rawValue.capitalized }
}

class AppSettings: ObservableObject {
    static let shared = AppSettings()

    @Published var isFlyEnabled: Bool {
        didSet { UserDefaults.standard.set(isFlyEnabled, forKey: "isFlyEnabled") }
    }

    @Published var dockPosition: DockPosition {
        didSet { UserDefaults.standard.set(dockPosition.rawValue, forKey: "dockPosition") }
    }

    // Seconds before meeting start to trigger launch: 0, 30, 60, 120, 300
    @Published var leadTime: Int {
        didSet { UserDefaults.standard.set(leadTime, forKey: "leadTime") }
    }

    // Fly speed override in seconds (0 = use theme default)
    @Published var flySpeedOverride: Double {
        didSet { UserDefaults.standard.set(flySpeedOverride, forKey: "flySpeedOverride") }
    }

    // When true, use built-in demo meetings regardless of sign-in state
    @Published var useDemoData: Bool {
        didSet {
            UserDefaults.standard.set(useDemoData, forKey: "useDemoData")
            NotificationCenter.default.post(name: .demoDataToggled, object: nil)
        }
    }

    // Show the app icon in the Dock (default: hidden — pure menu-bar app)
    @Published var showInDock: Bool {
        didSet {
            UserDefaults.standard.set(showInDock, forKey: "showInDock")
            let show = showInDock
            DispatchQueue.main.async {
                NSApp.setActivationPolicy(show ? .regular : .accessory)
            }
        }
    }

    // Send macOS notification when a meeting is rescheduled
    @Published var notifyOnChanges: Bool {
        didSet { UserDefaults.standard.set(notifyOnChanges, forKey: "notifyOnChanges") }
    }

    // Auto-open the meeting link when a jet launches
    @Published var autoJoinMeetings: Bool {
        didSet { UserDefaults.standard.set(autoJoinMeetings, forKey: "autoJoinMeetings") }
    }

    // When to open the link relative to launch moment
    @Published var autoJoinTiming: AutoJoinTiming {
        didSet { UserDefaults.standard.set(autoJoinTiming.rawValue, forKey: "autoJoinTiming") }
    }

    private init() {
        isFlyEnabled     = UserDefaults.standard.object(forKey: "isFlyEnabled") as? Bool ?? true
        let raw          = UserDefaults.standard.string(forKey: "dockPosition") ?? "left"
        dockPosition     = DockPosition(rawValue: raw) ?? .left
        leadTime         = UserDefaults.standard.object(forKey: "leadTime") as? Int ?? 60
        flySpeedOverride = UserDefaults.standard.object(forKey: "flySpeedOverride") as? Double ?? 0
        useDemoData      = UserDefaults.standard.object(forKey: "useDemoData") as? Bool ?? false
        showInDock       = UserDefaults.standard.object(forKey: "showInDock")       as? Bool ?? false
        notifyOnChanges  = UserDefaults.standard.object(forKey: "notifyOnChanges")  as? Bool ?? true
        autoJoinMeetings = UserDefaults.standard.object(forKey: "autoJoinMeetings") as? Bool ?? true
        let timingRaw    = UserDefaults.standard.string(forKey: "autoJoinTiming") ?? ""
        autoJoinTiming   = AutoJoinTiming(rawValue: timingRaw) ?? .onTime
    }
}

extension Notification.Name {
    static let demoDataToggled = Notification.Name("demoDataToggled")
}
