import AppKit
import SwiftUI
import Combine

@MainActor
public class MenuBarController: NSObject, ObservableObject {
    private var statusItem: NSStatusItem!
    private var popover: NSPopover!
    private var timerManager: TimerManager
    private var cancellables = Set<AnyCancellable>()
    private var eventMonitor: Any?
    private let initialTab: MainTab
    private let demoHeight: CGFloat?
    
    public init(timerManager: TimerManager, initialTab: MainTab = .timer, demoHeight: CGFloat? = nil) {
        self.timerManager = timerManager
        self.initialTab = initialTab
        self.demoHeight = demoHeight
        super.init()
        
        setupStatusItem()
        setupPopover()
        observeTimer()
        setupEventMonitor()
    }
    
    deinit {
        if let monitor = eventMonitor {
            NSEvent.removeMonitor(monitor)
        }
    }
    
    private func setupStatusItem() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        if let button = statusItem.button {
            button.title = timerManager.menuBarDisplay
            button.target = self
            button.action = #selector(statusItemClicked(_:))
            button.sendAction(on: [.leftMouseUp, .rightMouseUp])
        }
    }
    
    private func setupPopover() {
        popover = NSPopover()
        let height = demoHeight ?? 550
        popover.contentSize = NSSize(width: 330, height: height)
        popover.behavior = .transient
        popover.animates = true
        
        let contentView = PopoverContentView(timer: timerManager, initialTab: initialTab, demoHeight: demoHeight)
        let hostingController = NSHostingController(rootView: contentView)
        popover.contentViewController = hostingController
    }
    
    private func observeTimer() {
        timerManager.objectWillChange
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                guard let self = self else { return }
                DispatchQueue.main.async {
                    if let button = self.statusItem.button {
                        button.title = self.timerManager.menuBarDisplay
                    }
                }
            }
            .store(in: &cancellables)
    }
    
    private func setupEventMonitor() {
        eventMonitor = NSEvent.addGlobalMonitorForEvents(matching: [.leftMouseDown, .rightMouseDown]) { [weak self] _ in
            guard let self = self else { return }
            if self.popover.isShown {
                self.closePopover(nil)
            }
        }
    }
    
    @objc private func statusItemClicked(_ sender: AnyObject?) {
        if popover.isShown {
            closePopover(sender)
        } else {
            showPopover(sender)
        }
    }
    
    public func showPopover(_ sender: AnyObject?) {
        guard let button = statusItem.button else { return }
        
        NSApp.activate(ignoringOtherApps: true)
        popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
        
        if let window = popover.contentViewController?.view.window {
            window.makeKey()
        }
    }
    
    public func closePopover(_ sender: AnyObject?) {
        popover.performClose(sender)
    }
}
