# OxiLytics app

Your App Store and Google Play numbers on the go. A free, open-source companion
app for [OxiLytics](https://oxilytics.com), the self-hosted analytics server for
App Store Connect and Google Play.

**Status:** early development (beta coming). iPhone, iPad, Android, macOS,
Windows and Linux from one Flutter code base.

## What it does

- **Dashboard:** downloads, redownloads, uninstalls, crashes and rating for any
  period, with the per-platform split under every number and the change against
  the previous period.
- **Downloads by platform** as a stacked chart, top products, top countries.
- **Products:** every app with its iOS, macOS and Android listings rolled into
  one row.
- **Reviews** from both stores in one inbox, filtered by rating.
- **Sync status** of your server, with a red banner when the last sync failed.
- **Several servers** in one app, light and dark theme following the system,
  English and Russian.

## Privacy

The app is **read-only** and talks to one place only: the OxiLytics server you
connect it to. It holds no store keys, never starts a sync and never changes
anything on the server. There is no analytics, crash reporting, advertising or
push service inside. The server token is kept in the operating system keychain;
the last numbers are cached on the device so the app works offline.

## Connecting

1. In the OxiLytics web app open **My profile → API tokens** and create a
   read-only token for this device.
2. In the app enter the server address and the token.

Pairing by QR code arrives with the next OxiLytics server release.

## Development

```sh
flutter pub get
flutter analyze
flutter test
flutter run
```

Strings live in `lib/l10n/app_<lang>.arb` (English is the template). Every key
must exist in every language; `test/ui_test.dart` checks that. Use
`appLocalizationsDelegates` from `lib/l10n/delegates.dart`, not
`L10n.localizationsDelegates` (see the comment there).

For UI work against a real server without typing a token:

```sh
flutter run -d linux --dart-define=OXI_DEV_SERVER=https://stats.example.com \
  --dart-define=OXI_DEV_TOKEN=<read-only token>
```

## Licence

MIT, see [LICENSE](LICENSE). Developed by [OxiSoft](https://oxisoft.io).
