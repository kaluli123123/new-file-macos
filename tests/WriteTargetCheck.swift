import Darwin
import Foundation

@main
struct WriteTargetCheck {
    static func main() throws {
        let fm = FileManager.default
        let root = fm.temporaryDirectory.resolvingSymlinksInPath()
            .appendingPathComponent("Finder New File check \(UUID())", isDirectory: true)
        try fm.createDirectory(at: root, withIntermediateDirectories: false)
        defer { try? fm.removeItem(at: root) }

        let dir = root.appendingPathComponent("目录 & + # %", isDirectory: true)
        let item = dir.appendingPathComponent("原文件.txt")
        let package = dir.appendingPathComponent("Sample.app", isDirectory: true)
        let link = dir.appendingPathComponent("Link")
        try fm.createDirectory(at: dir, withIntermediateDirectories: false)
        try fm.createDirectory(at: package, withIntermediateDirectories: false)
        try Data("keep".utf8).write(to: item)
        try fm.createSymbolicLink(at: link, withDestinationURL: root)

        let checks = [(dir, false, "空白处"), (dir, true, "选中文件夹"), (item, true, "选中文件"),
                      (package, true, "选中应用包"), (link, true, "选中符号链接")]
        for (selected, fromItem, name) in checks {
            let request = HandoffRequest(path: selected.path, fromItem: fromItem)
            guard let url = request.url, let decoded = HandoffRequest(url: url), decoded == request else {
                preconditionFailure("URL 往返丢失目标或选择类型：\(name)")
            }
            let target = try WriteTarget(request: decoded)
            let created = try target.create("\(name).md")
            precondition(created.deletingLastPathComponent().path == dir.path)
            let bytes = try Data(contentsOf: created)
            precondition(bytes.isEmpty)
        }

        for invalid in ["path=relative&source=item", "path=/%00&source=item", "path=/a&source=else",
                        "path=/a&path=/b", "path=/a&source=item&source=background", "path=/a&source=item#x"] {
            let url = URL(string: "local-finder-new-file://create?\(invalid)")!
            precondition(HandoffRequest(url: url) == nil, "接受了无效请求：\(invalid)")
        }

        let target = try WriteTarget(request: .init(path: dir.path, fromItem: false))
        do {
            _ = try target.create(item.lastPathComponent)
            preconditionFailure("覆盖了原文件")
        } catch let error as NSError {
            precondition(error.domain == NSPOSIXErrorDomain && error.code == Int(EEXIST))
        }
        let original = try Data(contentsOf: item)
        precondition(original == Data("keep".utf8))
        let initial = try target.suggestedName()
        precondition(initial == "New File")
        let bare = dir.appendingPathComponent("New File")
        try Data("keep".utf8).write(to: bare)
        let afterBare = try target.suggestedName()
        precondition(afterBare == "New File1")
        try fm.removeItem(at: bare)
        let firstDefault = try target.create("New File.txt")
        precondition(firstDefault.lastPathComponent == "New File.txt")
        let afterText = try target.suggestedName()
        precondition(afterText == "New File1")
        let raced = dir.appendingPathComponent("New File1.txt")
        try Data("keep".utf8).write(to: raced)
        let afterRace = try target.create("\(afterText).txt", numberingBefore: ".txt")
        precondition(afterRace.lastPathComponent == "New File2.txt")
        let racedBytes = try Data(contentsOf: raced)
        precondition(racedBytes == original)
        let occupied = dir.appendingPathComponent("New File.tar.gz")
        try Data("keep".utf8).write(to: occupied)
        for number in 1...2 {
            let available = try target.create("New File.tar.gz", numberingBefore: ".tar.gz")
            precondition(available.lastPathComponent == "New File\(number).tar.gz")
            let bytes = try Data(contentsOf: available)
            precondition(bytes.isEmpty)
        }
        let unchanged = try Data(contentsOf: occupied)
        precondition(unchanged == original)
        let moved = root.appendingPathComponent("moved", isDirectory: true)
        try fm.moveItem(at: dir, to: moved)
        try fm.createSymbolicLink(at: dir, withDestinationURL: root)
        do {
            _ = try target.create("must-not-exist.md")
            preconditionFailure("目标被替换后仍然写入")
        } catch let error as NSError {
            precondition(error.domain == NSPOSIXErrorDomain && error.code == Int(ESTALE))
        }
        for folder in [root, moved] {
            precondition(!fm.fileExists(atPath: folder.appendingPathComponent("must-not-exist.md").path))
        }
        print("macOS 交接与写入检查通过：5 种目标、6 种无效 URL、默认名续号、不覆盖、拒绝目标替换")
    }
}
