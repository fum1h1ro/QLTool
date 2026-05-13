import Cocoa
import QuickLookUI

class AppDelegate: NSObject, NSApplicationDelegate, NSWindowDelegate {

    var window: NSWindow?
    var previewView: QLPreviewView?
    var urls: [URL] = []
    var currentIndex: Int = 0

    func applicationDidFinishLaunching(_ notification: Notification) {
        urls = CommandLine.arguments.dropFirst()
            .map { URL(fileURLWithPath: ($0 as NSString).expandingTildeInPath) }

        guard !urls.isEmpty else { NSApp.terminate(nil); return }

        let pv = QLPreviewView(frame: NSRect(x: 0, y: 0, width: 800, height: 600), style: .normal)!
        pv.previewItem = urls[0] as NSURL
        self.previewView = pv

        let win = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 800, height: 600),
            styleMask: [.titled, .closable, .resizable, .miniaturizable],
            backing: .buffered,
            defer: false
        )
        win.level = .normal
        win.hidesOnDeactivate = false
        win.contentView = pv
        win.center()
        win.title = urls[0].lastPathComponent
        win.delegate = self
        self.window = win

        if urls.count > 1 {
            addNavigationToolbar(to: win)
        }

        NSEvent.addLocalMonitorForEvents(matching: .keyDown) { event in
            if event.charactersIgnoringModifiers == " " {
                NSApp.terminate(nil)
            }
            return event
        }

        NSApp.activate(ignoringOtherApps: true)
        win.makeKeyAndOrderFront(nil)
    }

    // MARK: - 複数ファイルナビゲーション

    private func addNavigationToolbar(to window: NSWindow) {
        let toolbar = NSToolbar(identifier: "NavToolbar")
        toolbar.delegate = self
        toolbar.displayMode = .iconOnly
        window.toolbar = toolbar
    }

    func navigate(by delta: Int) {
        let next = currentIndex + delta
        guard next >= 0, next < urls.count else { return }
        currentIndex = next
        previewView?.previewItem = urls[currentIndex] as NSURL
        window?.title = urls[currentIndex].lastPathComponent
    }

    // MARK: - NSWindowDelegate

    func windowWillClose(_ notification: Notification) {
        NSApp.terminate(nil)
    }
}

// MARK: - NSToolbarDelegate

extension AppDelegate: NSToolbarDelegate {

    func toolbarAllowedItemIdentifiers(_ toolbar: NSToolbar) -> [NSToolbarItem.Identifier] {
        [.init("prev"), .init("next"), .flexibleSpace]
    }

    func toolbarDefaultItemIdentifiers(_ toolbar: NSToolbar) -> [NSToolbarItem.Identifier] {
        [.flexibleSpace, .init("prev"), .init("next")]
    }

    func toolbar(_ toolbar: NSToolbar, itemForItemIdentifier id: NSToolbarItem.Identifier,
                 willBeInsertedIntoToolbar: Bool) -> NSToolbarItem? {
        let item = NSToolbarItem(itemIdentifier: id)
        switch id.rawValue {
        case "prev":
            item.label = "前へ"
            item.image = NSImage(systemSymbolName: "chevron.left", accessibilityDescription: "前へ")
            item.action = #selector(prevItem)
            item.target = self
        case "next":
            item.label = "次へ"
            item.image = NSImage(systemSymbolName: "chevron.right", accessibilityDescription: "次へ")
            item.action = #selector(nextItem)
            item.target = self
        default:
            return nil
        }
        return item
    }

    @objc func prevItem() { navigate(by: -1) }
    @objc func nextItem() { navigate(by: 1) }
}
