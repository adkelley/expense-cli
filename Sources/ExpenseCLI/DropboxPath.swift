import Foundation

public enum DropboxPath {
    public static func normalizedFolder(_ folder: String) -> String? {
        let trimmed = folder.trimmingCharacters(in: CharacterSet(charactersIn: "/"))
        guard !trimmed.isEmpty else { return nil }
        return "/\(trimmed)"
    }
}
