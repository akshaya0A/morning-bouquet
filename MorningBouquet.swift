import Cocoa
import WebKit

let HOLD_SECONDS = 6.0
let stateFile = (NSHomeDirectory() as NSString).appendingPathComponent(".morning-bouquet-lastshown")

func todayString() -> String {
    let f = DateFormatter()
    f.dateFormat = "yyyy-MM-dd"
    f.locale = Locale(identifier: "en_US_POSIX")
    return f.string(from: Date())
}
func alreadyShownToday() -> Bool {
    guard let s = try? String(contentsOfFile: stateFile, encoding: .utf8) else { return false }
    return s.trimmingCharacters(in: .whitespacesAndNewlines) == todayString()
}
func markShownToday() {
    try? todayString().write(toFile: stateFile, atomically: true, encoding: .utf8)
}

final class KeyWindow: NSWindow {
    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { true }
}

final class Presenter: NSObject, WKNavigationDelegate {
    var window: KeyWindow?
    var web: WKWebView?
    var monitor: Any?
    var onClose: (() -> Void)?
    var closing = false

    func show(onClose: @escaping () -> Void) {
        if window != nil { return }
        self.onClose = onClose
        self.closing = false
        let dir = URL(fileURLWithPath: CommandLine.arguments[0]).deletingLastPathComponent()
        let html = dir.appendingPathComponent("bouquet.html")
        let screen = NSScreen.main ?? NSScreen.screens[0]
        let w = KeyWindow(contentRect: screen.frame, styleMask: .borderless, backing: .buffered, defer: false)
        w.level = NSWindow.Level(rawValue: Int(CGShieldingWindowLevel()))
        w.backgroundColor = .black
        w.isOpaque = true
        w.alphaValue = 1
        w.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary]
        w.setFrame(screen.frame, display: true)
        let wv = WKWebView(frame: screen.frame, configuration: WKWebViewConfiguration())
        wv.navigationDelegate = self
        wv.setValue(false, forKey: "drawsBackground")
        wv.isHidden = true
        wv.loadFileURL(html, allowingReadAccessTo: dir)
        w.contentView = wv
        w.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
        monitor = NSEvent.addLocalMonitorForEvents(matching: [.keyDown, .leftMouseDown, .rightMouseDown]) { [weak self] _ in
            self?.dismiss(); return nil
        }
        self.window = w
        self.web = wv
    }

    func webView(_ wv: WKWebView, didFinish nav: WKNavigation!) {
        wv.isHidden = false
        Timer.scheduledTimer(withTimeInterval: HOLD_SECONDS, repeats: false) { [weak self] _ in
            self?.dismiss()
        }
    }

    func dismiss() {
        guard let w = window, !closing else { return }
        closing = true
        NSAnimationContext.runAnimationGroup({ c in
            c.duration = 0.6
            w.animator().alphaValue = 0
        }, completionHandler: { [weak self] in
            if let m = self?.monitor { NSEvent.removeMonitor(m) }
            w.orderOut(nil)
            let cb = self?.onClose
            self?.window = nil; self?.web = nil; self?.monitor = nil; self?.onClose = nil
            cb?()
        })
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    let presenter = Presenter()

    func applicationDidFinishLaunching(_ n: Notification) {
        if CommandLine.arguments.contains("--watch") {
            let nc = NSWorkspace.shared.notificationCenter
            nc.addObserver(self, selector: #selector(trigger), name: NSWorkspace.didWakeNotification, object: nil)
            nc.addObserver(self, selector: #selector(trigger), name: NSWorkspace.screensDidWakeNotification, object: nil)
            DistributedNotificationCenter.default().addObserver(
                self, selector: #selector(trigger),
                name: NSNotification.Name("com.apple.screenIsUnlocked"), object: nil)
            maybeShow()
        } else {
            presenter.show { NSApp.terminate(nil) }
        }
    }

    @objc func trigger() { maybeShow() }

    func maybeShow() {
        if alreadyShownToday() { return }
        markShownToday()
        presenter.show { }
    }
}

let app = NSApplication.shared
app.setActivationPolicy(.accessory)
let delegate = AppDelegate()
app.delegate = delegate
app.run()
