import AppKit
import SwiftUI
import Combine

class WindowManager: NSObject, ObservableObject, @unchecked Sendable {
    // Panels
    private var dockPanel: NSPanel?
    private var overlayPanel: NSPanel?
    private var tooltipPanel: NSPanel?
    private var menuBarPanel: NSPanel?
    private var statusItem: NSStatusItem?

    private var dockHostingController: NSHostingController<AnyView>?
    private var overlayHostingController: NSHostingController<AnyView>?
    private var tooltipHostingController: NSHostingController<AnyView>?
    private var menuBarHostingController: NSHostingController<AnyView>?

    // Published state
    @Published var currentFlyingMeeting: Meeting? = nil  // kept for backward compat (lead jet)
    @Published var currentFormation: [Meeting] = []       // all jets in current flight
    @Published var isOverlayVisible: Bool = false
    @Published var tooltipMeeting: Meeting? = nil

    // Dock config
    private let dockThickness: CGFloat = 125   // width (vertical) or height (horizontal)
    private let dockEdgeGap: CGFloat = 6
    private let triggerZonePx: CGFloat = 0
    private let expandDuration: TimeInterval = 0.22
    private let collapseDuration: TimeInterval = 0.28
    private let collapseDelay: TimeInterval = 0.55

    // Dock state
    private var dockExpanded = false
    private var mouseTimer: Timer?
    private var dockHideTimer: Timer?
    private var tooltipHideTimer: Timer?
    private var cancellables = Set<AnyCancellable>()
    private var menuBarClickMonitor: Any?
    private var menuBarLocalClickMonitor: Any?

    weak var scheduler: SchedulerService?

    override init() {
        super.init()
        AppSettings.shared.$dockPosition
            .dropFirst()
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in self?.repositionDock() }
            .store(in: &cancellables)
    }

    // MARK: - Setup

    func setupWindows(scheduler: SchedulerService) {
        self.scheduler = scheduler
        setupDockPanel(scheduler: scheduler)
        setupOverlayPanel()
        setupTooltipPanel()
    }

    func setupMenuBar(scheduler: SchedulerService) {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        if let button = statusItem?.button {
            let img = NSImage(systemSymbolName: "airplane", accessibilityDescription: "MeetingJets")
            img?.isTemplate = true
            button.image = img
            button.action = #selector(toggleMenuBarPanel)
            button.target = self
        }

        let panelW: CGFloat = 320, panelH: CGFloat = 600
        let view = AnyView(
            MenuBarPopoverView(scheduler: scheduler, windowManager: self)
                .environmentObject(ThemeManager.shared)
        )
        let ctrl = NSHostingController(rootView: view)
        ctrl.sizingOptions = []  // prevent SwiftUI from fighting AppKit's panel sizing
        if #available(macOS 14.0, *) {
            ctrl.safeAreaRegions = []
        }
        menuBarHostingController = ctrl

        let panel = NSPanel(
            contentRect: NSRect(x: 0, y: 0, width: panelW, height: panelH),
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered, defer: false
        )
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.level = .floating
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        panel.contentView = ctrl.view
        // Lock the hosting view to fill the panel exactly
        ctrl.view.translatesAutoresizingMaskIntoConstraints = false
        if let cv = panel.contentView {
            NSLayoutConstraint.activate([
                ctrl.view.topAnchor.constraint(equalTo: cv.topAnchor),
                ctrl.view.bottomAnchor.constraint(equalTo: cv.bottomAnchor),
                ctrl.view.leadingAnchor.constraint(equalTo: cv.leadingAnchor),
                ctrl.view.trailingAnchor.constraint(equalTo: cv.trailingAnchor)
            ])
        }
        panel.hasShadow = true
        menuBarPanel = panel
    }

    @objc func toggleMenuBarPanel() {
        guard let panel = menuBarPanel else { return }
        if panel.isVisible { hideMenuBarPanel() }
        else { showMenuBarPanel() }
    }

    private func showMenuBarPanel() {
        positionMenuBarPanel()
        menuBarPanel?.orderFront(nil)
        // Defer so the opening click doesn't immediately dismiss the panel.
        DispatchQueue.main.async { [weak self] in
            self?.installMenuBarDismissMonitors()
        }
    }

    private func hideMenuBarPanel() {
        menuBarPanel?.orderOut(nil)
        removeMenuBarDismissMonitors()
    }

    private func installMenuBarDismissMonitors() {
        removeMenuBarDismissMonitors()

        menuBarClickMonitor = NSEvent.addGlobalMonitorForEvents(matching: [.leftMouseDown, .rightMouseDown]) { [weak self] _ in
            self?.dismissMenuBarPanelIfClickOutside()
        }

        menuBarLocalClickMonitor = NSEvent.addLocalMonitorForEvents(matching: [.leftMouseDown, .rightMouseDown]) { [weak self] event in
            self?.dismissMenuBarPanelIfClickOutside()
            return event
        }
    }

    private func removeMenuBarDismissMonitors() {
        if let monitor = menuBarClickMonitor {
            NSEvent.removeMonitor(monitor)
            menuBarClickMonitor = nil
        }
        if let monitor = menuBarLocalClickMonitor {
            NSEvent.removeMonitor(monitor)
            menuBarLocalClickMonitor = nil
        }
    }

    private func dismissMenuBarPanelIfClickOutside() {
        guard let panel = menuBarPanel, panel.isVisible else { return }
        let click = NSEvent.mouseLocation

        if panel.frame.contains(click) { return }

        if let button = statusItem?.button, let btnWindow = button.window {
            let buttonFrame = btnWindow.convertToScreen(button.frame)
            if buttonFrame.contains(click) { return }
        }

        hideMenuBarPanel()
    }

    private func positionMenuBarPanel() {
        guard let button = statusItem?.button,
              let btnWindow = button.window,
              let panel = menuBarPanel,
              let screen = NSScreen.main else { return }
        let bf = btnWindow.convertToScreen(button.frame)
        let w: CGFloat = 320, h: CGFloat = 600
        let x = min(max(bf.midX - w / 2, 8), screen.frame.maxX - w - 8)
        panel.setFrame(NSRect(x: x, y: bf.minY - h - 6, width: w, height: h), display: true)
    }

    // MARK: - Dock geometry

    private struct DockFrames {
        let expanded: NSRect
        let collapsed: NSRect
    }

    private func dockFrames(for position: DockPosition, screen: NSScreen) -> DockFrames {
        let sf = screen.frame
        let vf = screen.visibleFrame
        let t = dockThickness
        let g = dockEdgeGap

        switch position {
        case .left:
            let h = min(660, vf.height - 10)
            let y = vf.midY - h / 2
            return DockFrames(
                expanded:  NSRect(x: sf.minX + g,     y: y, width: t, height: h),
                collapsed: NSRect(x: sf.minX - t,     y: y, width: t, height: h)
            )
        case .right:
            let h = min(660, vf.height - 10)
            let y = vf.midY - h / 2
            return DockFrames(
                expanded:  NSRect(x: sf.maxX - t - g, y: y, width: t, height: h),
                collapsed: NSRect(x: sf.maxX,           y: y, width: t, height: h)
            )
        case .top:
            let w = min(560, vf.width - 10)
            let x = vf.midX - w / 2
            return DockFrames(
                expanded:  NSRect(x: x, y: vf.maxY - t - g, width: w, height: t),
                collapsed: NSRect(x: x, y: vf.maxY,           width: w, height: t)
            )
        case .bottom:
            let w = min(560, vf.width - 10)
            let x = vf.midX - w / 2
            return DockFrames(
                expanded:  NSRect(x: x, y: vf.minY + g,     width: w, height: t),
                collapsed: NSRect(x: x, y: sf.minY - t,    width: w, height: t)
            )
        }
    }

    // MARK: - Dock panel

    private func setupDockPanel(scheduler: SchedulerService) {
        let view = AnyView(
            RunwayDockView(scheduler: scheduler, windowManager: self)
                .environmentObject(ThemeManager.shared)
        )
        let ctrl = NSHostingController(rootView: view)
        dockHostingController = ctrl

        guard let screen = NSScreen.main ?? NSScreen.screens.first else { return }
        let frames = dockFrames(for: AppSettings.shared.dockPosition, screen: screen)

        let panel = NSPanel(
            contentRect: frames.collapsed,
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered, defer: false
        )
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.level = .floating
        panel.collectionBehavior = [.canJoinAllSpaces, .stationary]
        panel.contentView = ctrl.view
        panel.isMovableByWindowBackground = false
        panel.hasShadow = false
        dockPanel = panel
    }

    func repositionDock() {
        dockExpanded = false
        dockHideTimer?.invalidate()
        dockHideTimer = nil
        tooltipPanel?.orderOut(nil)
        tooltipMeeting = nil
        // Defer past the current run loop tick so SwiftUI finishes its layout
        // pass before AppKit triggers a new constraint cycle on the panel.
        DispatchQueue.main.async { [weak self] in
            guard let self, let panel = self.dockPanel, let screen = NSScreen.main else { return }
            let frames = self.dockFrames(for: AppSettings.shared.dockPosition, screen: screen)
            panel.setFrame(frames.collapsed, display: false)
        }
    }

    // MARK: - Tooltip panel

    private func setupTooltipPanel() {
        let view = AnyView(
            JetTooltipView(windowManager: self)
                .environmentObject(ThemeManager.shared)
        )
        let ctrl = NSHostingController(rootView: view)
        tooltipHostingController = ctrl

        let w: CGFloat = 210, h: CGFloat = 130
        ctrl.view.frame = NSRect(x: 0, y: 0, width: w, height: h)

        let panel = NSPanel(
            contentRect: NSRect(x: 0, y: 0, width: w, height: h),
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered, defer: false
        )
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.level = .floating
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        panel.ignoresMouseEvents = true
        panel.hasShadow = false
        panel.contentView = ctrl.view
        tooltipPanel = panel
    }

    func showTooltip(for meeting: Meeting) {
        tooltipHideTimer?.invalidate()
        tooltipHideTimer = nil
        tooltipMeeting = meeting

        guard let dock = dockPanel else { return }
        let mouse = NSEvent.mouseLocation
        let w: CGFloat = 210, h: CGFloat = 130
        let pf = dock.frame
        let vf = NSScreen.main?.visibleFrame ?? NSRect(x: 0, y: 0, width: 1440, height: 900)

        let tx: CGFloat
        let ty: CGFloat

        switch AppSettings.shared.dockPosition {
        case .left:
            tx = pf.maxX + 10
            ty = max(vf.minY + 8, min(mouse.y - h / 2, vf.maxY - h - 8))
        case .right:
            tx = pf.minX - w - 10
            ty = max(vf.minY + 8, min(mouse.y - h / 2, vf.maxY - h - 8))
        case .top:
            tx = max(vf.minX + 8, min(mouse.x - w / 2, vf.maxX - w - 8))
            ty = pf.minY - h - 10
        case .bottom:
            tx = max(vf.minX + 8, min(mouse.x - w / 2, vf.maxX - w - 8))
            ty = pf.maxY + 10
        }

        tooltipPanel?.setFrame(NSRect(x: tx, y: ty, width: w, height: h), display: true)
        tooltipPanel?.orderFront(nil)
    }

    func scheduleHideTooltip() {
        tooltipHideTimer?.invalidate()
        tooltipHideTimer = Timer.scheduledTimer(withTimeInterval: 0.18, repeats: false) { [weak self] _ in
            self?.tooltipMeeting = nil
            self?.tooltipPanel?.orderOut(nil)
        }
        RunLoop.main.add(tooltipHideTimer!, forMode: .common)
    }

    // MARK: - Dock show/hide & mouse tracking

    func showDock() {
        dockPanel?.orderFront(nil)
        startMouseTracking()
    }

    func hideDock() {
        dockPanel?.orderOut(nil)
        stopMouseTracking()
    }

    private func startMouseTracking() {
        mouseTimer = Timer.scheduledTimer(withTimeInterval: 0.05, repeats: true) { [weak self] _ in
            self?.evaluateMousePosition()
        }
        RunLoop.main.add(mouseTimer!, forMode: .common)
    }

    private func stopMouseTracking() {
        mouseTimer?.invalidate()
        mouseTimer = nil
    }

    private func evaluateMousePosition() {
        guard let panel = dockPanel, let screen = NSScreen.main else { return }
        let mouse = NSEvent.mouseLocation
        let sf = screen.frame
        let pf = panel.frame
        let z = triggerZonePx

        let vf = screen.visibleFrame
        let nearEdge: Bool
        switch AppSettings.shared.dockPosition {
        case .left:
            nearEdge = mouse.x <= sf.minX + z
                && mouse.y >= pf.minY && mouse.y <= pf.maxY
        case .right:
            nearEdge = mouse.x >= sf.maxX - z
                && mouse.y >= pf.minY && mouse.y <= pf.maxY
        case .top:
            nearEdge = mouse.y >= vf.maxY - z && mouse.y <= vf.maxY
                && mouse.x >= pf.minX && mouse.x <= pf.maxX
        case .bottom:
            nearEdge = mouse.y <= sf.minY + z
                && mouse.x >= pf.minX && mouse.x <= pf.maxX
        }

        // For top dock, ignore mouse positions inside the menu bar (above vf.maxY)
        let inPanel = pf.insetBy(dx: -4, dy: -4).contains(mouse)
                      && mouse.y <= vf.maxY
        let tipShowing = tooltipPanel?.isVisible == true

        if nearEdge || inPanel || tipShowing {
            dockHideTimer?.invalidate()
            dockHideTimer = nil
            if !dockExpanded { animateExpand() }
        } else if dockExpanded {
            scheduleDockCollapse()
        }
    }

    private func animateExpand() {
        guard let panel = dockPanel, let screen = NSScreen.main else { return }
        dockExpanded = true
        let frames = dockFrames(for: AppSettings.shared.dockPosition, screen: screen)
        NSAnimationContext.runAnimationGroup { ctx in
            ctx.duration = expandDuration
            ctx.timingFunction = CAMediaTimingFunction(name: .easeOut)
            panel.animator().setFrame(frames.expanded, display: true)
        }
    }

    private func scheduleDockCollapse() {
        guard dockHideTimer == nil else { return }
        dockHideTimer = Timer.scheduledTimer(withTimeInterval: collapseDelay, repeats: false) { [weak self] _ in
            self?.animateCollapse()
        }
        RunLoop.main.add(dockHideTimer!, forMode: .common)
    }

    private func animateCollapse() {
        guard let panel = dockPanel, let screen = NSScreen.main else { return }
        dockExpanded = false
        dockHideTimer = nil
        let frames = dockFrames(for: AppSettings.shared.dockPosition, screen: screen)
        NSAnimationContext.runAnimationGroup { ctx in
            ctx.duration = collapseDuration
            ctx.timingFunction = CAMediaTimingFunction(name: .easeIn)
            panel.animator().setFrame(frames.collapsed, display: true)
        }
    }

    // MARK: - Overlay

    private func setupOverlayPanel() {
        let view = AnyView(
            FlyingJetOverlayView(windowManager: self)
                .environmentObject(ThemeManager.shared)
        )
        let ctrl = NSHostingController(rootView: view)
        overlayHostingController = ctrl

        let screen = NSScreen.main ?? NSScreen.screens[0]
        let panel = NSPanel(
            contentRect: screen.frame,
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered, defer: false
        )
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.level = NSWindow.Level(rawValue: NSWindow.Level.screenSaver.rawValue + 1)
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        panel.ignoresMouseEvents = true
        panel.contentView = ctrl.view
        panel.hasShadow = false
        overlayPanel = panel
    }

    func showOverlay() { overlayPanel?.orderFront(nil); isOverlayVisible = true }
    func hideOverlay()  { overlayPanel?.orderOut(nil);  isOverlayVisible = false }

    func launchJet(meeting: Meeting, onLaunched: @escaping () -> Void) {
        DispatchQueue.main.async { [weak self] in
            guard let self else { return }
            self.currentFlyingMeeting = meeting
            self.currentFormation = [meeting]        // single-element formation
            if AppSettings.shared.isFlyEnabled { self.showOverlay() }
            onLaunched()
            let duration = ThemeManager.shared.current.flyDuration + 1.0
            DispatchQueue.main.asyncAfter(deadline: .now() + duration) {
                self.scheduler?.markDeparted(meetingId: meeting.id)
                self.currentFlyingMeeting = nil
                self.currentFormation = []
                if AppSettings.shared.isFlyEnabled { self.hideOverlay() }
            }
        }
    }

    func launchFormation(_ meetings: [Meeting], onLaunched: @escaping () -> Void) {
        DispatchQueue.main.async { [weak self] in
            guard let self, !meetings.isEmpty else { return }
            let lead = meetings[0]
            self.currentFlyingMeeting = lead
            self.currentFormation = meetings
            if AppSettings.shared.isFlyEnabled { self.showOverlay() }
            onLaunched()
            let duration = ThemeManager.shared.current.flyDuration + 1.0
            DispatchQueue.main.asyncAfter(deadline: .now() + duration) {
                self.scheduler?.markFormationDeparted(ids: meetings.map { $0.id })
                self.currentFlyingMeeting = nil
                self.currentFormation = []
                if AppSettings.shared.isFlyEnabled { self.hideOverlay() }
            }
        }
    }

    // Manual tap from the dock — plays the fly animation but does NOT mark the
    // meeting as departed and does NOT change its status. The jet stays in the
    // dock and manifest so the user can still join when the scheduled time arrives.
    func manualLaunch(meeting: Meeting) {
        DispatchQueue.main.async { [weak self] in
            guard let self else { return }
            self.currentFlyingMeeting = meeting
            self.currentFormation = [meeting]
            if AppSettings.shared.isFlyEnabled { self.showOverlay() }
            let duration = ThemeManager.shared.current.flyDuration + 1.0
            DispatchQueue.main.asyncAfter(deadline: .now() + duration) {
                self.currentFlyingMeeting = nil
                self.currentFormation = []
                if AppSettings.shared.isFlyEnabled { self.hideOverlay() }
            }
        }
    }
}
