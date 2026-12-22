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

    @Test func prefersTheUsersOwnClientWhenBothFieldsAreFilledIn() {
        let client = GoogleClient.effective(userID: " mine.apps.googleusercontent.com ", userSecret: "GOCSPX-mine\n", builtIn: builtIn)
        #expect(client == GoogleClient(id: "mine.apps.googleusercontent.com", secret: "GOCSPX-mine"))
    }

    @Test func fallsBackToTheBuiltInClientWhenAFieldIsEmpty() {
        #expect(GoogleClient.effective(userID: "", userSecret: "", builtIn: builtIn) == builtIn)
        #expect(GoogleClient.effective(userID: "mine", userSecret: " ", builtIn: builtIn) == builtIn)
    }

    @Test func hasNoClientWithoutEitherSource() {
        #expect(GoogleClient.effective(userID: "mine", userSecret: "", builtIn: nil) == nil)
    }

    @Test func refreshesOnlyTokensIssuedToTheSameClient() {
        #expect(builtIn.canRefresh(tokenIssuer: "builtin.apps.googleusercontent.com", userID: ""))
        #expect(!builtIn.canRefresh(tokenIssuer: "mine.apps.googleusercontent.com", userID: ""))
    }

    @Test func treatsUnrecordedTokensAsTheUsersOwnClient() {
        let mine = GoogleClient(id: "mine.apps.googleusercontent.com", secret: "GOCSPX-mine")
        #expect(mine.canRefresh(tokenIssuer: nil, userID: " mine.apps.googleusercontent.com "))
        #expect(!builtIn.canRefresh(tokenIssuer: nil, userID: "mine.apps.googleusercontent.com"))
        #expect(!builtIn.canRefresh(tokenIssuer: nil, userID: ""))
    }

    @Test func backfillsUnrecordedAccountsWithTheUsersOwnClient() {
        let issuers = GoogleClient.backfilledIssuers(
            accounts: ["old@example.com", "new@example.com"],
            existing: ["new@example.com": "builtin.apps.googleusercontent.com"],
            userID: " mine.apps.googleusercontent.com "
        )
        #expect(issuers == [
            "old@example.com": "mine.apps.googleusercontent.com",
            "new@example.com": "builtin.apps.googleusercontent.com",
        ])
    }

    @Test func backfillLeavesIssuersAloneWithoutAUserClient() {
        #expect(GoogleClient.backfilledIssuers(accounts: ["old@example.com"], existing: nil, userID: " ") == nil)
        #expect(GoogleClient.backfilledIssuers(accounts: ["a"], existing: ["a": "x"], userID: "") == ["a": "x"])
    }

    @Test func noticesASwitchToAnotherOwnClientAfterBackfill() {
        let issuers = GoogleClient.backfilledIssuers(accounts: ["old@example.com"], existing: nil, userID: "first")
        let second = GoogleClient(id: "second", secret: "s")
        #expect(!second.canRefresh(tokenIssuer: issuers?["old@example.com"], userID: "second"))
    }
}
