import Foundation

public enum InputPathKind {
    case file
    case directory
}

public enum ReceiptInput {
    public static func receiptURLs(for inputPath: String) throws -> [URL] {
        guard let kind = inputPathKind(forPath: inputPath) else {
            throw CocoaError(.fileNoSuchFile)
        }

        switch kind {
        case .file:
            return [URL(fileURLWithPath: inputPath)]
        case .directory:
            let directoryURL = URL(fileURLWithPath: inputPath)
            return try FileManager.default.contentsOfDirectory(
                at: directoryURL,
                includingPropertiesForKeys: nil
            )
        }
    }

    public static func inputPathKind(forPath path: String) -> InputPathKind? {
        var isDirectory: ObjCBool = false
        guard FileManager.default.fileExists(atPath: path, isDirectory: &isDirectory) else {
            return nil
        }

        return isDirectory.boolValue ? .directory : .file
    }
}
