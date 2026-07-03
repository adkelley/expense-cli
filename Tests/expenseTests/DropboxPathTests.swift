import Testing

@testable import ExpenseCLI

@Test func normalizesDropboxFolders() {
    #expect(DropboxPath.normalizedFolder("expense-reports") == "/expense-reports")
    #expect(DropboxPath.normalizedFolder("/expense-reports") == "/expense-reports")
    #expect(DropboxPath.normalizedFolder("/expense-reports/") == "/expense-reports")
}

@Test func rejectsEmptyDropboxFolders() {
    #expect(DropboxPath.normalizedFolder("/") == nil)
    #expect(DropboxPath.normalizedFolder("") == nil)
}
