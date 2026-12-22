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

    /// The client to sign in with: the user's own when both fields are filled in, otherwise the built-in one.
    public static func effective(userID: String, userSecret: String, builtIn: GoogleClient?) -> GoogleClient? {
        let id = userID.trimmingCharacters(in: .whitespacesAndNewlines)
        let secret = userSecret.trimmingCharacters(in: .whitespacesAndNewlines)
        return id.isEmpty || secret.isEmpty ? builtIn : GoogleClient(id: id, secret: secret)
    }

    /// Whether a refresh token issued to `tokenIssuer` can be refreshed with this client.
    ///
    /// Tokens saved before issuers were recorded have none and belong to the user's own client, `userID`.
    public func canRefresh(tokenIssuer: String?, userID: String) -> Bool {
        (tokenIssuer ?? userID.trimmingCharacters(in: .whitespacesAndNewlines)) == id
    }

    /// `existing` with every account that has no recorded issuer assigned to the user's own client, `userID`.
    ///
    /// Recording it lets a later switch to a different client of the user's own be noticed. Unchanged when `userID` is blank.
    public static func backfilledIssuers(accounts: some Sequence<String>, existing: [String: String]?, userID: String) -> [String: String]? {
        let id = userID.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !id.isEmpty else { return existing }
        var issuers = existing ?? [:]
        for account in accounts where issuers[account] == nil {
            issuers[account] = id
        }
        return issuers
    }
}
