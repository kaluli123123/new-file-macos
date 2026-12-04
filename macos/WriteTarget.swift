import Darwin
import Foundation

final class WriteTarget: Sendable {
    private static let defaultStem = "New File"
    let url: URL
    private let descriptor: Int32

    init(request: HandoffRequest) throws {
        let item = URL(fileURLWithPath: request.path)
        let folder: URL
        if request.fromItem {
            let info = try item.resourceValues(forKeys: [.isDirectoryKey, .isPackageKey, .isSymbolicLinkKey])
            folder = info.isDirectory == true && info.isPackage != true && info.isSymbolicLink != true
                ? item : item.deletingLastPathComponent()
        } else {
            folder = item
        }
        url = folder.resolvingSymlinksInPath().standardizedFileURL
        let opened: Int32 = try url.withUnsafeFileSystemRepresentation { path in
            guard let path else { throw Self.posixError(EINVAL) }
            let fd = Darwin.open(path, O_EXEC | O_DIRECTORY | O_NOFOLLOW | O_CLOEXEC)
            guard fd >= 0 else { throw Self.posixError(errno) }
            return fd
        }
        descriptor = opened
    }

    deinit { _ = Darwin.close(descriptor) }

    func suggestedName() throws -> String {
        try verifyLocation()
        var number = 0
        while true {
            let stem = Self.numberedStem(number)
            if try !entryExists(stem) && !entryExists(stem + ".txt") { return stem }
            number += 1
        }
    }

    private func entryExists(_ name: String) throws -> Bool {
        var info = stat()
        let status = name.withCString { fstatat(descriptor, $0, &info, AT_SYMLINK_NOFOLLOW) }
        if status == 0 { return true }
        let code = errno
        if code == ENOENT { return false }
        throw Self.posixError(code)
    }

    private static func numberedStem(_ number: Int) -> String {
        number == 0 ? defaultStem : "\(defaultStem)\(number)"
    }

    func create(_ filename: String, numberingBefore suffix: String? = nil) throws -> URL {
        var candidate = filename
        var number = suffix.flatMap { Int(filename.dropLast($0.count).dropFirst(Self.defaultStem.count)) } ?? 0
        while true {
            try verifyLocation()
            guard !candidate.utf8.contains(0) else { throw Self.posixError(EINVAL) }
            let result = candidate.withCString { new_file_create(descriptor, $0) }
            if result == 0 { return url.appendingPathComponent(candidate, isDirectory: false) }
            guard result == EEXIST, let suffix else { throw Self.posixError(result) }
            number += 1
            candidate = Self.numberedStem(number) + suffix
        }
    }

    private func verifyLocation() throws {
        var original = stat()
        var current = stat()
        // Never write through a replacement path if the selected directory has changed.
        let status = url.withUnsafeFileSystemRepresentation {
            guard let path = $0 else { return Int32(-1) }
            return Darwin.lstat(path, &current)
        }
        guard status == 0, Darwin.fstat(descriptor, &original) == 0,
              original.st_dev == current.st_dev, original.st_ino == current.st_ino else {
            throw NSError(domain: NSPOSIXErrorDomain, code: Int(ESTALE), userInfo: [
                NSLocalizedDescriptionKey: "目标文件夹已移动或被替换。请从 Finder 重新选择。",
            ])
        }
    }

    private static func posixError(_ code: Int32) -> NSError {
        NSError(domain: NSPOSIXErrorDomain, code: Int(code))
    }
}
