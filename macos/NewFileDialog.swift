import AppKit

@MainActor
final class NewFileDialog: NSObject {
    private static var active: NewFileDialog?
    private let suggestedName: String
    private let panel = NSPanel(
        contentRect: NSRect(x: 0, y: 0, width: 360, height: 160),
        styleMask: [.titled, .nonactivatingPanel], backing: .buffered, defer: false
    )
    private let name: NSTextField
    private let format = NSPopUpButton(frame: .zero, pullsDown: false)
    private let customExtension = NSTextField()
    private lazy var customRow = row(Self.localized("Extension"), customExtension)
    private var usesCustomExtension: Bool { format.selectedItem?.tag == 1 }
    private lazy var createButton = NSButton(title: Self.localized("Create"), target: self, action: #selector(confirm))
    private lazy var cancelButton = NSButton(title: Self.localized("Cancel"), target: self, action: #selector(cancel))
    private lazy var moreButton = NSButton(title: Self.localized("More…"), target: self, action: #selector(showCustomExtension))
    private let error = NSTextField(wrappingLabelWithString: "")
    private let form = NSStackView()
    private let write: @Sendable (String, String?) throws -> URL

    static func show(suggestedName: String, near pointer: NSPoint, write: @escaping @Sendable (String, String?) throws -> URL) {
        let dialog = Self(suggestedName: suggestedName, write: write)
        active = dialog
        let panel = dialog.panel
        if let screen = NSScreen.screens.first(where: { $0.frame.contains(pointer) }) {
            let area = screen.visibleFrame
            panel.setFrameOrigin(NSPoint(x: area.midX - panel.frame.width / 2, y: area.midY - panel.frame.height / 2))
        } else {
            panel.center()
        }
        bringForward()
    }

    static func bringForward() {
        guard let panel = active?.panel else { return }
        panel.orderFrontRegardless()
        panel.makeKey()
    }

    private static func localized(_ key: String) -> String {
        NSLocalizedString(key, comment: "")
    }

    private init(suggestedName: String, write: @escaping @Sendable (String, String?) throws -> URL) {
        self.suggestedName = suggestedName
        self.name = NSTextField(string: suggestedName)
        self.write = write
        super.init()
        panel.title = Self.localized("New File")
        panel.isMovableByWindowBackground = true
        panel.isReleasedWhenClosed = false
        panel.hidesOnDeactivate = false

        name.setAccessibilityLabel(Self.localized("File name"))
        format.setAccessibilityLabel(Self.localized("File type"))
        customExtension.placeholderString = Self.localized("e.g. py")
        customExtension.setAccessibilityLabel(Self.localized("Custom extension"))
        for field in [name, customExtension] {
            field.target = self
            field.action = #selector(confirm)
        }
        var index = 0
        while let ext = new_file_extension(index) {
            format.addItem(withTitle: ".\(String(cString: ext))")
            index += 1
        }
        format.addItem(withTitle: Self.localized("More…"))
        format.lastItem?.tag = 1
        format.target = self
        format.action = #selector(formatChanged)
        format.selectItem(at: 0)
        let nameRow = row(Self.localized("File name"), name)
        let formatControls = horizontal([format, moreButton, NSView()], spacing: 8)
        let formatRow = row(Self.localized("File type"), formatControls)
        format.widthAnchor.constraint(equalToConstant: 110).isActive = true
        customRow.isHidden = true

        error.textColor = .systemRed
        error.maximumNumberOfLines = 2
        error.isHidden = true
        for button in [cancelButton, createButton] {
            button.bezelStyle = .rounded
            button.widthAnchor.constraint(equalToConstant: 80).isActive = true
        }
        createButton.keyEquivalent = "\r"
        cancelButton.keyEquivalent = "\u{1b}"
        let actions = horizontal([NSView(), cancelButton, createButton], spacing: 8)

        let stack = form
        let rows = [nameRow, formatRow, customRow, error, actions]
        for view in rows { stack.addArrangedSubview(view) }
        stack.orientation = .vertical
        stack.alignment = .leading
        stack.spacing = 10
        stack.translatesAutoresizingMaskIntoConstraints = false
        let content = NSView()
        panel.contentView = content
        content.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: content.topAnchor, constant: 18),
            stack.leadingAnchor.constraint(equalTo: content.leadingAnchor, constant: 20),
            stack.trailingAnchor.constraint(equalTo: content.trailingAnchor, constant: -20),
        ] + rows.map {
            $0.widthAnchor.constraint(equalTo: stack.widthAnchor)
        })
        panel.initialFirstResponder = name
        name.nextKeyView = format
        format.nextKeyView = moreButton
        moreButton.nextKeyView = cancelButton
        customExtension.nextKeyView = cancelButton
        cancelButton.nextKeyView = createButton
        createButton.nextKeyView = name
        fitContent()
    }

    private func fitContent() {
        guard let content = panel.contentView else { return }
        content.layoutSubtreeIfNeeded()
        let old = panel.frame
        var frame = panel.frameRect(forContentRect: NSRect(
            x: 0, y: 0, width: content.bounds.width, height: form.fittingSize.height + 36
        ))
        frame.origin = NSPoint(x: old.minX, y: old.maxY - frame.height)
        panel.setFrame(panel.constrainFrameRect(frame, to: panel.screen), display: true)
    }

    @objc private func showCustomExtension() {
        format.selectItem(withTag: 1)
        formatChanged()
    }

    @objc private func formatChanged() {
        let isCustom = usesCustomExtension
        customRow.isHidden = !isCustom
        moreButton.nextKeyView = isCustom ? customExtension : cancelButton
        error.isHidden = true
        fitContent()
        if isCustom { customExtension.selectText(nil) }
    }

    private func showError(_ message: String, field: NSTextField? = nil) {
        error.stringValue = message
        error.isHidden = false
        fitContent()
        field?.selectText(nil)
    }

    @objc private func confirm() {
        guard createButton.isEnabled, panel.isKeyWindow,
              panel.makeFirstResponder(nil) else { return }
        let suffix: String
        if usesCustomExtension {
            let input = customExtension.stringValue.trimmingCharacters(in: .whitespaces)
            let ext = input.hasPrefix(".") ? String(input.dropFirst()) : input
            guard !ext.utf8.contains(0), ext.withCString({ new_file_suffix_is_valid($0) }) else {
                showError(Self.localized("Enter an extension, such as py or tar.gz."), field: customExtension)
                return
            }
            suffix = "." + ext
        } else {
            guard let preset = format.titleOfSelectedItem else { return }
            suffix = preset
        }
        let stem = name.stringValue.trimmingCharacters(in: .whitespaces)
        let hasSuffix = stem.lowercased().hasSuffix(suffix.lowercased())
        let base = hasSuffix ? stem.dropLast(suffix.count) : stem[...]
        let filename = hasSuffix ? stem : stem + suffix
        guard !["", ".", ".."].contains(base.trimmingCharacters(in: .whitespaces)),
              !filename.utf8.contains(0),
              filename.withCString({ new_file_name_is_valid($0) }) else {
            showError(Self.localized("Enter a valid file name without /, : or control characters."), field: name)
            return
        }
        let numberingSuffix = stem == suggestedName ? suffix : nil
        setEditingEnabled(false)
        DispatchQueue.global(qos: .userInitiated).async { [self, write] in
            let result = Result { try write(filename, numberingSuffix) }
            DispatchQueue.main.async {
                self.didWrite(result)
            }
        }
    }

    private func setEditingEnabled(_ enabled: Bool) {
        for control: NSControl in [name, format, customExtension, moreButton, cancelButton, createButton] {
            control.isEnabled = enabled
        }
    }

    private func didWrite(_ result: Result<URL, Error>) {
        switch result {
        case .success(let url):
            NSWorkspace.shared.activateFileViewerSelecting([url])
            close()
        case .failure(let error):
            setEditingEnabled(true)
            let cause = error as NSError
            if cause.domain == NSPOSIXErrorDomain && cause.code == Int(EEXIST) {
                showError(Self.localized("A file with this name already exists. Choose another name."), field: name)
            } else {
                showError(cause.localizedDescription)
            }
        }
    }

    @objc private func cancel() {
        if cancelButton.isEnabled { close() }
    }

    private func close() {
        guard Self.active === self else { return }
        panel.orderOut(nil)
        Self.active = nil
        NSApp.terminate(nil)
    }

    private func row(_ title: String, _ control: NSView) -> NSStackView {
        let label = NSTextField(labelWithString: title)
        label.alignment = .right
        label.widthAnchor.constraint(equalToConstant: 72).isActive = true
        return horizontal([label, control], spacing: 12)
    }

    private func horizontal(_ views: [NSView], spacing: CGFloat) -> NSStackView {
        let stack = NSStackView(views: views)
        stack.orientation = .horizontal
        stack.alignment = .centerY
        stack.distribution = .fill
        stack.spacing = spacing
        return stack
    }
}
