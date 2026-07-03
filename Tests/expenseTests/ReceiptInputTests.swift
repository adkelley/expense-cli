import Foundation
import Testing

@testable import ExpenseCLI

@Test func detectsReceiptInputPathKind() throws {
    let directoryURL = FileManager.default.temporaryDirectory
        .appendingPathComponent(UUID().uuidString, isDirectory: true)
    try FileManager.default.createDirectory(at: directoryURL, withIntermediateDirectories: true)
    defer {
        try? FileManager.default.removeItem(at: directoryURL)
    }

    let fileURL = directoryURL.appendingPathComponent("receipt.pdf")
    try "receipt".write(to: fileURL, atomically: true, encoding: .utf8)

    #expect(ReceiptInput.inputPathKind(forPath: directoryURL.path) == .directory)
    #expect(ReceiptInput.inputPathKind(forPath: fileURL.path) == .file)
    #expect(ReceiptInput.inputPathKind(forPath: directoryURL.appendingPathComponent("missing").path) == nil)
}
