import Testing
@testable import MeetingRushCore

struct GoogleClientTests {
    private let builtIn = GoogleClient(id: "builtin.apps.googleusercontent.com", secret: "GOCSPX-builtin")

    @Test func readsTheBuiltInClientFromInfoPlistValues() {
        let info: [String: Any] = ["MRGoogleClientID": " builtin.apps.googleusercontent.com ", "MRGoogleClientSecret": "GOCSPX-builtin"]
        #expect(GoogleClient.builtIn(from: info) == builtIn)
    }

    @Test func hasNoBuiltInClientWhenAValueIsMissingOrBlank() {
        #expect(GoogleClient.builtIn(from: [:]) == nil)
        #expect(GoogleClient.builtIn(from: ["MRGoogleClientID": "id", "MRGoogleClientSecret": ""]) == nil)
        #expect(GoogleClient.builtIn(from: ["MRGoogleClientID": "  ", "MRGoogleClientSecret": "secret"]) == nil)
    }

    @Test func refreshesOnlyTokensIssuedToTheSameClient() {
        #expect(builtIn.canRefresh(tokenIssuer: "builtin.apps.googleusercontent.com"))
        #expect(!builtIn.canRefresh(tokenIssuer: "mine.apps.googleusercontent.com"))
    }

    @Test func doesNotRefreshTokensWithNoRecordedIssuer() {
        #expect(!builtIn.canRefresh(tokenIssuer: nil))
    }
}
