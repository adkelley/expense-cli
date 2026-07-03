import Foundation

public enum DropboxError: Error {
    case invalidUploadURL
    case invalidSharedLinkURL
    case unimplemented
    case unexpectedStatusCode(Int, String)

    public var isAuthenticationFailure: Bool {
        if case .unexpectedStatusCode(401, _) = self {
            return true
        }

        return false
    }

    public var message: String {
        switch self {
        case .invalidUploadURL:
            return "Invalid Dropbox upload URL"
        case .invalidSharedLinkURL:
            return "Invalid Dropbox shared link URL"
        case .unimplemented:
            return "Unimplemented Dropbox operation"
        case .unexpectedStatusCode(_, let message):
            return message
        }
    }
}

private struct UploadArg: Encodable {
    let path: String
    let mode: String = "overwrite"
    let autorename: Bool = false
    let mute: Bool = false
}

private struct CreateSharedLinkArg: Encodable {
    let path: String
}

public struct DropboxClient {
    let accessToken: String
    var session: URLSession = .shared

    public init(accessToken: String, session: URLSession = .shared) {
        self.accessToken = accessToken
        self.session = session
    }

    private static func jsonHeaderValue<T: Encodable>(_ value: T) throws -> String {
        let data = try JSONEncoder().encode(value)
        return String(decoding: data, as: UTF8.self)
    }

    public func upload(localFile: URL, to dropboxPath: String) async throws -> String {
        // returns Dropbox path or file id
        let fileData = try Data(contentsOf: localFile)

        guard let url = URL(string: "https://content.dropboxapi.com/2/files/upload") else {
            throw DropboxError.invalidUploadURL
        }

        let uploadArg = try Self.jsonHeaderValue(UploadArg(path: dropboxPath))
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("Bearer \(accessToken)", forHTTPHeaderField: "Authorization")
        request.setValue("application/octet-stream", forHTTPHeaderField: "Content-Type")
        request.setValue(uploadArg, forHTTPHeaderField: "Dropbox-API-Arg")
        request.httpBody = fileData

        let (data, response) = try await session.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw DropboxError.unexpectedStatusCode(-1, "Missing HTTP response")
        }

        guard (200..<300).contains(httpResponse.statusCode) else {
            let body = String(decoding: data, as: UTF8.self)
            throw DropboxError.unexpectedStatusCode(
                httpResponse.statusCode, "Unexpected status code: \(body)")
        }

        struct UploadResponse: Decodable {
            let pathDisplay: String?

            enum CodingKeys: String, CodingKey {
                case pathDisplay = "path_display"
            }

        }

        let uploadResponse = try JSONDecoder().decode(UploadResponse.self, from: data)
        return uploadResponse.pathDisplay ?? dropboxPath
    }

    public func createSharedLink(for dropboxPath: String) async throws -> String {
        guard
            let url = URL(
                string: "https://api.dropboxapi.com/2/sharing/create_shared_link_with_settings")
        else {
            throw DropboxError.invalidSharedLinkURL
        }

        let requestBody = try JSONEncoder().encode(CreateSharedLinkArg(path: dropboxPath))

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("Bearer \(accessToken)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = requestBody

        let (data, response) = try await session.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw DropboxError.unexpectedStatusCode(-1, "Missing HTTP response")
        }

        guard (200..<300).contains(httpResponse.statusCode) else {
            let body = String(decoding: data, as: UTF8.self)
            throw DropboxError.unexpectedStatusCode(
                httpResponse.statusCode, "Unexpected status code: \(body)")
        }

        struct SharedLinkResponse: Decodable {
            let url: String
        }

        let sharedLinkResponse = try JSONDecoder().decode(SharedLinkResponse.self, from: data)
        return sharedLinkResponse.url
    }
}
