// MiniAwake: tiene sveglio il Mac dalla barra dei menu (come Amphetamine, ~10 MB).
// Usa un'asserzione di risparmio energetico di sistema: sparisce da sola se l'app si chiude.
import AppKit
import IOKit.pwr_mgt

final class App: NSObject, NSApplicationDelegate, NSMenuDelegate {
    let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
    let menu = NSMenu()
    var assertion: IOPMAssertionID = 0
    var until: Date?            // nil + attivo = senza limite
    var active = false
    var timer: Timer?
    var allowDisplaySleep: Bool {
        get { UserDefaults.standard.bool(forKey: "allowDisplaySleep") }
        set { UserDefaults.standard.set(newValue, forKey: "allowDisplaySleep") }
    }

    func applicationDidFinishLaunching(_ n: Notification) {
        menu.delegate = self
        item.menu = menu
        updateIcon()
        // Da terminale: open MiniAwake.app --args --minuti 60  (0 = senza limite)
        let args = CommandLine.arguments
        if let i = args.firstIndex(of: "--minuti"), i + 1 < args.count, let m = Int(args[i + 1]) {
            start(minutes: m == 0 ? nil : m)
        }
    }

    func start(minutes: Int?) {
        stop()
        let type = (allowDisplaySleep ? kIOPMAssertionTypePreventUserIdleSystemSleep
                                      : kIOPMAssertionTypePreventUserIdleDisplaySleep) as CFString
        guard IOPMAssertionCreateWithName(type, IOPMAssertionLevel(kIOPMAssertionLevelOn),
                                          "MiniAwake" as CFString, &assertion) == kIOReturnSuccess else { return }
        active = true
        until = minutes.map { Date().addingTimeInterval(TimeInterval($0 * 60)) }
        if until != nil {
            let t = Timer(timeInterval: 30, repeats: true) { [weak self] _ in self?.tick() }
            t.tolerance = 5
            RunLoop.main.add(t, forMode: .common); timer = t
        }
        updateIcon()
    }

    func stop() {
        if active { IOPMAssertionRelease(assertion) }
        active = false; until = nil
        timer?.invalidate(); timer = nil
        updateIcon()
    }

    func tick() {
        if let until, until <= Date() { stop() } else { updateIcon() }
    }

    func updateIcon() {
        let b = item.button
        let icon = NSImage(systemSymbolName: active ? "cup.and.saucer.fill" : "cup.and.saucer",
                           accessibilityDescription: "MiniAwake")
        icon?.isTemplate = true   // si adatta al colore della barra
        b?.image = icon
        b?.imagePosition = .imageLeading
        if let until {
            let m = max(0, Int(until.timeIntervalSinceNow / 60))
            b?.title = m >= 60 ? " \(m / 60)h\(String(format: "%02d", m % 60))" : " \(m)m"
        } else {
            b?.title = active ? " ∞" : ""
        }
    }

    func menuWillOpen(_ menu: NSMenu) {
        menu.removeAllItems()
        let status = active ? (until.map { "Sveglio fino alle \(DateFormatter.localizedString(from: $0, dateStyle: .none, timeStyle: .short))" } ?? "Sveglio senza limite")
                            : "Non attivo: il Mac può dormire"
        menu.addItem(withTitle: status, action: nil, keyEquivalent: "")
        menu.addItem(.separator())
        for (title, minutes) in [("30 minuti", 30), ("1 ora", 60), ("2 ore", 120), ("4 ore", 240)] {
            let i = menu.addItem(withTitle: title, action: #selector(pick(_:)), keyEquivalent: "")
            i.target = self; i.tag = minutes
        }
        let inf = menu.addItem(withTitle: "Senza limite", action: #selector(pick(_:)), keyEquivalent: "")
        inf.target = self; inf.tag = 0
        if active {
            let off = menu.addItem(withTitle: "Disattiva", action: #selector(off), keyEquivalent: "")
            off.target = self
        }
        menu.addItem(.separator())
        let d = menu.addItem(withTitle: "Lascia spegnere lo schermo", action: #selector(toggleDisplay(_:)), keyEquivalent: "")
        d.target = self; d.state = allowDisplaySleep ? .on : .off
        menu.addItem(.separator())
        menu.addItem(withTitle: "Esci", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q").target = NSApp
    }

    func menuDidClose(_ menu: NSMenu) { menu.removeAllItems() }

    @objc func pick(_ s: NSMenuItem) { start(minutes: s.tag == 0 ? nil : s.tag) }
    @objc func off() { stop() }
    @objc func toggleDisplay(_ s: NSMenuItem) {
        allowDisplaySleep.toggle()
        if active { let m = until.map { Int(ceil($0.timeIntervalSinceNow / 60)) }; start(minutes: m) }
    }
}

let app = NSApplication.shared
let delegate = App()
app.delegate = delegate
app.setActivationPolicy(.accessory)
app.run()
