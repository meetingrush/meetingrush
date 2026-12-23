import MeetingRushCore
import SwiftUI

struct GoogleCalendarSettings: View {
    let coordinator: AppCoordinator
    let google: GoogleCalendarProvider

    var body: some View {
        Form {
            accounts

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

    private var accounts: some View {
        Section("Accounts") {
            if !google.hasBuiltInClient {
                Text("This build has no Google OAuth client. Add GOOGLE_CLIENT_ID and GOOGLE_CLIENT_SECRET to local.mk.")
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
