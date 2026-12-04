import AppKit
import FinderSync

final class FinderSync: FIFinderSync {
    override init() {
        super.init()
        FIFinderSyncController.default().directoryURLs = [URL(fileURLWithPath: "/", isDirectory: true)]
    }

    override func menu(for menu: FIMenuKind) -> NSMenu? {
        let finder = FIFinderSyncController.default()
        let action: Selector
        switch menu {
        case .contextualMenuForContainer:
            guard finder.targetedURL()?.isFileURL == true else { return nil }
            action = #selector(createFile(_:))
        case .contextualMenuForItems:
            guard Self.singleSelectedItem(in: finder)?.isFileURL == true else { return nil }
            action = #selector(createFileAtItem(_:))
        default:
            return nil
        }

        let result = NSMenu()
        let item = result.addItem(withTitle: "New File…", action: action, keyEquivalent: "")
        item.target = self
        return result
    }

    private static func singleSelectedItem(in finder: FIFinderSyncController) -> URL? {
        guard let items = finder.selectedItemURLs(), items.count == 1 else { return nil }
        return items.first
    }

    @objc private func createFile(_ sender: NSMenuItem) {
        createFile(fromItem: false)
    }

    @objc private func createFileAtItem(_ sender: NSMenuItem) {
        createFile(fromItem: true)
    }

    private func createFile(fromItem: Bool) {
        let finder = FIFinderSyncController.default()
        let url = fromItem ? Self.singleSelectedItem(in: finder) : finder.targetedURL()
        guard let url, url.isFileURL else { return }
        guard let request = HandoffRequest(path: url.path, fromItem: fromItem).url else { return }
        let app = Bundle.main.bundleURL.deletingLastPathComponent()
            .deletingLastPathComponent().deletingLastPathComponent()
        let configuration = NSWorkspace.OpenConfiguration()
        configuration.promptsUserIfNeeded = false
        NSWorkspace.shared.open([request], withApplicationAt: app, configuration: configuration) { _, error in
            guard let error else { return }
            DispatchQueue.main.async {
                Self.alert("未能打开新建文件窗口", error.localizedDescription)
            }
        }
    }

    private static func alert(_ title: String, _ message: String) {
        let alert = NSAlert()
        alert.messageText = title
        alert.informativeText = message
        alert.alertStyle = .warning
        alert.addButton(withTitle: "好")
        NSApplication.shared.activate()
        alert.runModal()
    }
}
