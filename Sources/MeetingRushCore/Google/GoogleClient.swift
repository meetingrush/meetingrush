import Foundation

/// A Google OAuth "Desktop app" client: its ID and secret.
public struct GoogleClient: Equatable, Sendable {
    public let id: String
    public let secret: String

    public init(id: String, secret: String) {
        self.id = id
        self.secret = secret
    }

    /// The client built into the app at release time, read from `MRGoogleClientID` and `MRGoogleClientSecret`.
    ///
    /// Returns nil when either is missing or blank, which it is unless the build sets GOOGLE_CLIENT_ID and GOOGLE_CLIENT_SECRET.
    public static func builtIn(from info: [String: Any]) -> GoogleClient? {
        let id = (info["MRGoogleClientID"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let secret = (info["MRGoogleClientSecret"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        return id.isEmpty || secret.isEmpty ? nil : GoogleClient(id: id, secret: secret)
    }

    /// Whether a refresh token issued to `tokenIssuer` can be refreshed with this client.
    ///
    /// Tokens saved before issuers were recorded came from the user's own client in older releases, so they can't.
    public func canRefresh(tokenIssuer: String?) -> Bool {
        tokenIssuer == id
    }
}
