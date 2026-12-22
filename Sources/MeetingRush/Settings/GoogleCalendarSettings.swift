import MeetingRushCore
import SwiftUI

struct GoogleCalendarSettings: View {
    let coordinator: AppCoordinator
    let google: GoogleCalendarProvider

    var body: some View {
        Form {
            if google.hasBuiltInClient {
                accounts
                Section {
                    DisclosureGroup("Use your own OAuth client") {
                        clientFields
                    }
                } footer: {
                    SectionNote("A client entered here replaces the built-in one, and accounts connected with the other client must connect again. [Setup guide](https://github.com/meetingrush/meetingrush#using-your-own-oauth-client)")
                }
            } else {
                Section {
                    clientFields
                } header: {
                    Text("OAuth client")
                } footer: {
                    SectionNote("Use a Desktop app OAuth client from your own Google Cloud project. [Setup guide](https://github.com/meetingrush/meetingrush#using-your-own-oauth-client)")
                }
                accounts
            }

            ForEach(google.accounts, id: \.self) { account in
                let calendars = coordinator.calendars.filter { $0.source == GoogleCalendarProvider.sourceID && $0.account == account }
                if !calendars.isEmpty {
                    Section(account) {
                        CalendarChecklist(calendars: calendars, coordinator: coordinator)
                    }
                }
            }
        }
        .formStyle(.grouped)
    }

    @ViewBuilder
    private var clientFields: some View {
        TextField("Client ID", text: Binding(get: { google.clientID }, set: { google.clientID = $0 }))
        SecureField("Client secret", text: Binding(get: { google.clientSecret }, set: { google.clientSecret = $0 }))
    }

    private var accounts: some View {
        Section("Accounts") {
            if google.usesOwnClient {
                Text("Using your own OAuth client.")
                    .foregroundStyle(.secondary)
            }
            ForEach(google.accounts, id: \.self) { account in
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(account)
                        if let error = google.accountErrors[account] {
                            Text(error)
                                .font(.caption)
                                .foregroundStyle(.orange)
                        }
                    }
                    Spacer()
                    Button("Remove") { google.remove(account) }
                }
            }

            if google.isConnecting {
                HStack {
                    ProgressView()
                        .controlSize(.small)
                    Text("Finish signing in in your browser…")
                        .foregroundStyle(.secondary)
                    Spacer()
                    Button("Cancel") { google.cancelConnect() }
                }
            } else {
                Button("Connect Google Account…") { google.connect() }
                    .disabled(!google.canConnect)
            }

            if let error = google.connectError {
                Text(error)
                    .font(.callout)
                    .foregroundStyle(.red)
            }
        }
    }
}
