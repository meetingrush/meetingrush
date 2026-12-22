# MeetingRush

A macOS menu bar app that takes over the screen shortly before a meeting starts, with buttons to join the call, snooze or dismiss.
It reads events from Calendar.app, so it sees every account added there (iCloud, Exchange/Microsoft 365, Google), and can also read Google Calendar directly.
Google Meet, Teams and Zoom links are found in the event, including links wrapped by Outlook Safe Links.
The menu lists the next few meetings, and Settings chooses which calendars alert.

Requires macOS 14 or later.

## Install

```sh
brew install --cask meetingrush/tap/meetingrush
```

The app installs into `/Applications` and runs on Apple silicon and Intel Macs with macOS 14 or later.

## Google Calendar

MeetingRush can read Google Calendar through Google's API, which also picks up Meet links reliably.
Open **Settings → Google Calendar** and click **Connect Google Account…**.
Released builds include MeetingRush's own OAuth client, so there's nothing to set up.
While the app is unverified, Google shows a "Google hasn't verified this app" warning when you connect, and Google limits it to 100 users in total.

MeetingRush only asks for read-only calendar access.
A Google Workspace admin may need to allow the client before a work account can connect.
If the same account is also added to Calendar.app, each meeting still alerts once.

### Using your own OAuth client

Builds without the built-in client, such as `make run`, need your own, and you can use one in any build:

1. In the [Google Cloud console](https://console.cloud.google.com/), create a project.
2. Under **APIs & Services → Library**, enable the **Google Calendar API**.
3. Under **Google Auth Platform**, fill in **Branding** (an app name and your email) and set **Audience** to **External**.
   Then either add yourself as a test user, in which case Google signs you out every 7 days, or click **Publish app**, which shows a "Google hasn't verified this app" warning when you connect and doesn't expire.
4. Under **Clients**, create a client of type **Desktop app** and copy its client ID and secret.
5. In MeetingRush, open **Settings → Google Calendar**, expand **Use your own OAuth client** if it's shown, paste both, and click **Connect Google Account…**.

Your own client replaces the built-in one, so accounts connected with the other client must connect again.
To test the built-in client locally, add `GOOGLE_CLIENT_ID` and `GOOGLE_CLIENT_SECRET` to an untracked `local.mk`.

## Build and run

The app builds with the Xcode Command Line Tools alone (`xcode-select --install`):

```sh
make run       # build dist.noindex/MeetingRush.app and launch it
make install   # copy it to ~/Applications
```

macOS asks for calendar access on first launch.
Launch the bundle (`make run` or `open`), not the bare binary, or the permission is attributed to your terminal instead of the app.

Running the tests needs full Xcode, because the Command Line Tools ship without a working test framework:

```sh
make test
```

The app target avoids SwiftUI macros (`@State`, `@Entry`, `@Previewable`) for the same reason: their plugin is missing from the Command Line Tools, which would stop the app building without Xcode.
Use `@Observable` models and `@AppStorage` instead.

## Troubleshooting

Alert scheduling is logged.
To see why an alert did or didn't fire:

```sh
log show --last 4h --predicate 'subsystem == "dev.meetingrush.MeetingRush"' --style compact
```

## Signing during development

`make` signs ad-hoc by default.
An ad-hoc signature changes with every build, so macOS may ask for calendar access again after each rebuild.
Signing with the same Apple Development identity that releases use keeps the signature stable.
Create it as in [setup step 1](docs/RELEASING.md#1-create-the-signing-certificate), then add it to an untracked `local.mk`:

```make
CODESIGN_IDENTITY := Apple Development: Your Name (XXXXXXXXXX)
```

Dev builds still skip the hardened runtime and the signing timestamp, so they build offline and debuggers can attach.

`local.mk` can also override `BUNDLE_ID`.
Changing it resets the calendar permission and settings.

## Layout

| Path                            | Contents                                                                                                      |
| ------------------------------- | ------------------------------------------------------------------------------------------------------------- |
| `Sources/MeetingRushCore`       | Calendar-agnostic logic: the `Meeting` model, the `CalendarProvider` protocol, link detection, alert planning |
| `Sources/MeetingRush`           | The app: menu bar, full-screen overlay, settings, and the EventKit provider                                   |
| `Tests/MeetingRushCoreTests`    | Swift Testing tests for the core                                                                              |
| `Resources/Icons`               | Menu bar and app icons: SVG sources plus the generated PDF and `.icns`; `make icons` regenerates them         |
| `scripts/bundle.sh`             | Builds and signs the `.app` bundle                                                                            |
| `.github/workflows/release.yml` | Builds, signs and publishes the release zip the cask installs                                                 |

New calendar sources implement `CalendarProvider` and are added to the list passed to `AppCoordinator` in `MeetingRushApp.swift`.

## Releasing

Releases are built by GitHub Actions and installed through the cask in [meetingrush/homebrew-tap](https://github.com/meetingrush/homebrew-tap).
See [docs/RELEASING.md](docs/RELEASING.md).

## Licence

MeetingRush is free software, released under the GNU General Public License v3.0 or later.
See [LICENSE](LICENSE).
