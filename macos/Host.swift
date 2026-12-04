import AppKit
import Security

@main
@MainActor
final class Host: NSObject, NSApplicationDelegate {
    private var currentRequest: HandoffRequest?
    private var instructions: NSAlert?

    static func main() {
        let app = NSApplication.shared
        app.setActivationPolicy(.accessory)
        let delegate = Host()
        app.delegate = delegate
        withExtendedLifetime(delegate) { app.run() }
    }

    func applicationWillFinishLaunching(_ notification: Notification) {
        let menu = NSMenu()
        let editItem = menu.addItem(withTitle: "编辑", action: nil, keyEquivalent: "")
        let edit = NSMenu(title: editItem.title)
        editItem.submenu = edit
        for (title, action, key) in [
            ("撤销", "undo:", "z"), ("剪切", "cut:", "x"), ("复制", "copy:", "c"),
            ("粘贴", "paste:", "v"), ("全选", "selectAll:", "a"),
        ] {
            edit.addItem(withTitle: title, action: Selector(action), keyEquivalent: key)
        }
        NSApp.mainMenu = menu
    }

    func applicationOpenUntitledFile(_ sender: NSApplication) -> Bool {
        DispatchQueue.main.async { [self] in
            guard currentRequest == nil, instructions == nil else { return }
            let alert = NSAlert()
            alert.messageText = "Finder 新建文件"
            alert.informativeText = "在「系统设置 → 通用 → 登录项与扩展 → Finder」中启用 Finder 新建文件。在 Finder 中右键文件、文件夹或空白处，选择 New File…。"
            alert.addButton(withTitle: "好")
            instructions = alert
            sender.activate()
            alert.runModal()
            instructions = nil
            alert.window.orderOut(nil)
            if currentRequest == nil { sender.terminate(nil) }
        }
        return false
    }

    func application(_ application: NSApplication, open urls: [URL]) {
        guard urls.count == 1, let request = HandoffRequest(url: urls[0]), Self.isFromFinderExtension() else {
            if currentRequest == nil { application.terminate(nil) }
            return
        }
        if let currentRequest {
            if currentRequest == request { NewFileDialog.bringForward() }
            return
        }
        currentRequest = request
        let pointer = NSEvent.mouseLocation
        if instructions != nil { application.abortModal() }
        DispatchQueue.global(qos: .userInitiated).async { [self] in
            let target = Result {
                let directory = try WriteTarget(request: request)
                return (directory, try directory.suggestedName())
            }
            DispatchQueue.main.async {
                switch target {
                case .success(let (directory, suggestedName)):
                    NewFileDialog.show(suggestedName: suggestedName, near: pointer) { filename, suffix in
                        try directory.create(filename, numberingBefore: suffix)
                    }
                case .failure(let error):
                    self.showMessage("无法打开目标文件夹", error.localizedDescription)
                    NSApp.terminate(nil)
                }
            }
        }
    }

    private static func isFromFinderExtension() -> Bool {
        // Read the kernel-supplied sender token while AppKit is still handling the Apple event.
        guard let event = NSAppleEventManager.shared().currentAppleEvent,
              let token = event.attributeDescriptor(forKeyword: AEKeyword(keySenderAuditTokenAttr))?.data,
              token.count == MemoryLayout<audit_token_t>.size,
              let bundledURL = Bundle.main.builtInPlugInsURL?.appendingPathComponent("FinderNewFile.appex")
        else { return false }

        var sender: SecCode?
        var embedded: SecStaticCode?
        var info: CFDictionary?
        var requirement: SecRequirement?
        guard SecCodeCopyGuestWithAttributes(nil, [kSecGuestAttributeAudit: token] as CFDictionary, [], &sender) == errSecSuccess,
              let sender,
              SecStaticCodeCreateWithPath(bundledURL as CFURL, [], &embedded) == errSecSuccess,
              let embedded,
              SecCodeCopySigningInformation(embedded, [], &info) == errSecSuccess,
              let hash = (info as? [String: Any])?[kSecCodeInfoUnique as String] as? Data,
              hash.count == 20
        else { return false }
        let hex = hash.map { String(format: "%02x", $0) }.joined()
        guard SecRequirementCreateWithString("cdhash H\"\(hex)\"" as CFString, [], &requirement) == errSecSuccess,
              let requirement else { return false }
        return SecCodeCheckValidity(sender, [], requirement) == errSecSuccess
    }

    private func showMessage(_ title: String, _ message: String) {
        let alert = NSAlert()
        alert.messageText = title
        alert.informativeText = message
        alert.addButton(withTitle: "好")
        NSApp.activate()
        alert.runModal()
    }
}
