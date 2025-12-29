import Cocoa
import CoreGraphics

class BlackScreenApp: NSApplication {
    override init() {
        super.init()
        self.setActivationPolicy(.accessory)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

class BlankCursorView: NSView {
    override func resetCursorRects() {
        let invisibleCursor = NSCursor(image: NSImage(size: NSSize(width: 1, height: 1)), hotSpot: .zero)
        addCursorRect(bounds, cursor: invisibleCursor)
    }
}

class AppDelegate: NSObject, NSApplicationDelegate {
    var windows: [NSWindow] = []
    var hideTimer: Timer?
    var cursorHidden = false
    var lastMouseLocation: NSPoint = .zero
    var invisibleCursor: NSCursor!
    
    func applicationDidFinishLaunching(_ notification: Notification) {
        let cursorImage = NSImage(size: NSSize(width: 16, height: 16))
        cursorImage.lockFocus()
        NSColor.clear.set()
        NSRect(x: 0, y: 0, width: 16, height: 16).fill()
        cursorImage.unlockFocus()
        invisibleCursor = NSCursor(image: cursorImage, hotSpot: .zero)
        
        for screen in NSScreen.screens {
            let window = NSWindow(
                contentRect: screen.frame,
                styleMask: .borderless,
                backing: .buffered,
                defer: false
            )
            window.level = .screenSaver
            window.backgroundColor = .black
            window.isOpaque = true
            window.ignoresMouseEvents = false
            window.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
            window.setFrame(screen.frame, display: true)
            
            let view = BlankCursorView(frame: screen.frame)
            window.contentView = view
            
            window.makeKeyAndOrderFront(nil)
            windows.append(window)
        }
        
        NSEvent.addLocalMonitorForEvents(matching: [.keyDown]) { _ in
            NSApplication.shared.terminate(nil)
            return nil
        }
        
        lastMouseLocation = NSEvent.mouseLocation
        
        Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            let currentLocation = NSEvent.mouseLocation
            let dx = currentLocation.x - self.lastMouseLocation.x
            let dy = currentLocation.y - self.lastMouseLocation.y
            let distance = sqrt(dx * dx + dy * dy)
            
            if distance > 150 {
                self.lastMouseLocation = currentLocation
                self.resetHideTimer()
            }
        }
        
        resetHideTimer()
        NSApp.activate(ignoringOtherApps: true)
    }
    
    func resetHideTimer() {
        hideTimer?.invalidate()
        if cursorHidden {
            NSCursor.arrow.set()
            cursorHidden = false
        }
        hideTimer = Timer.scheduledTimer(withTimeInterval: 3.0, repeats: false) { [weak self] _ in
            guard let self = self else { return }
            self.invisibleCursor.push()
            self.cursorHidden = true
        }
    }
    
    func applicationWillTerminate(_ notification: Notification) {
        if cursorHidden {
            NSCursor.pop()
        }
    }
}

let app = BlackScreenApp.shared
let delegate = AppDelegate()
app.delegate = delegate
app.run()
