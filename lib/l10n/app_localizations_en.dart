// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class L10nEn extends L10n {
  L10nEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'OxiLytics';

  @override
  String get navDashboard => 'Dashboard';

  @override
  String get navProducts => 'Products';

  @override
  String get navReviews => 'Reviews';

  @override
  String get navSync => 'Sync';

  @override
  String get navSettings => 'Settings';

  @override
  String get connectTitle => 'Connect your server';

  @override
  String get connectLead =>
      'OxiLytics reads the numbers from your own OxiLytics server. Nothing is sent anywhere else.';

  @override
  String get connectUrl => 'Server address';

  @override
  String get connectUrlHint => 'https://stats.example.com';

  @override
  String get connectToken => 'API token';

  @override
  String get connectTokenHint => 'Read-only token from My profile → API tokens';

  @override
  String get connectName => 'Name (optional)';

  @override
  String get connectNameHint => 'Work, Personal…';

  @override
  String get connectButton => 'Connect';

  @override
  String get connectChecking => 'Checking…';

  @override
  String get connectHelp =>
      'To enter it by hand: in the OxiLytics web app open My profile → API tokens and create a read-only token for this device.';

  @override
  String get connectAllowInsecure =>
      'Allow plain HTTP (only for a server on your own network)';

  @override
  String get errInvalidUrl => 'Enter a full address starting with https://';

  @override
  String get errHttpsOnly =>
      'Only https:// is allowed, except for local network servers with the switch below.';

  @override
  String get errUnauthorized =>
      'The server rejected the token. Create a new one and try again.';

  @override
  String get errNotOxiLytics =>
      'This address does not answer like an OxiLytics server.';

  @override
  String errNetwork(String detail) {
    return 'Cannot reach the server: $detail';
  }

  @override
  String errServer(int code) {
    return 'The server answered with an error ($code).';
  }

  @override
  String get errSetupMode =>
      'The server is in setup mode: connect a store in the web app first.';

  @override
  String get retry => 'Retry';

  @override
  String get period7 => '7 days';

  @override
  String get period30 => '30 days';

  @override
  String get period90 => '90 days';

  @override
  String get period365 => '12 months';

  @override
  String get platformAll => 'All platforms';

  @override
  String get platformIos => 'iOS';

  @override
  String get platformMacos => 'macOS';

  @override
  String get platformAndroid => 'Android';

  @override
  String get kpiDownloads => 'Downloads';

  @override
  String get kpiRedownloads => 'Redownloads';

  @override
  String get kpiUninstalls => 'Uninstalls';

  @override
  String get kpiCrashes => 'Crashes';

  @override
  String get kpiRating => 'Rating';

  @override
  String get kpiReviews => 'New reviews';

  @override
  String vsPrevious(int days) {
    return 'vs previous $days days';
  }

  @override
  String get noPrevious => 'no data for the previous period';

  @override
  String reviewsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reviews',
      one: '1 review',
      zero: 'no reviews',
    );
    return '$_temp0';
  }

  @override
  String onlyStore(String store) {
    return '$store only';
  }

  @override
  String get chartDownloads => 'Downloads by platform';

  @override
  String get topProducts => 'Top products';

  @override
  String get topCountries => 'Top countries';

  @override
  String get seeAll => 'See all';

  @override
  String get noData => 'No data for this period yet.';

  @override
  String asOf(String time) {
    return 'as of $time';
  }

  @override
  String get offline => 'Offline: showing saved numbers';

  @override
  String get productsTitle => 'Products';

  @override
  String get productsEmpty =>
      'No products yet. Link store listings into products in the web app.';

  @override
  String productPlatforms(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count platforms',
      many: '$count platforms',
      few: '$count platforms',
      one: '1 platform',
    );
    return '$_temp0';
  }

  @override
  String lastReview(String date) {
    return 'Last review $date';
  }

  @override
  String get reviewsTitle => 'Reviews';

  @override
  String get reviewsEmpty => 'No reviews in this period.';

  @override
  String get reviewNoText => 'Rating without text';

  @override
  String reviewVersion(String version) {
    return 'v$version';
  }

  @override
  String get filterAllRatings => 'All ratings';

  @override
  String get syncTitle => 'Sync';

  @override
  String get syncLast => 'Last sync';

  @override
  String get syncNext => 'Next scheduled sync';

  @override
  String get syncSucceeded => 'Succeeded';

  @override
  String get syncFailed => 'Failed';

  @override
  String get syncRunning => 'Running';

  @override
  String get syncPartial => 'Partly succeeded';

  @override
  String get syncNever => 'Never synced';

  @override
  String syncApps(int done, int total) {
    return '$done of $total apps';
  }

  @override
  String syncRows(int count) {
    return '$count rows';
  }

  @override
  String syncFailedBanner(String store) {
    return 'The last $store sync failed';
  }

  @override
  String get storeAppStore => 'App Store';

  @override
  String get storeGooglePlay => 'Google Play';

  @override
  String get syncHistory => 'History';

  @override
  String get syncReadOnlyNote =>
      'Syncs run on your server on schedule. Start one manually in the web app.';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsServers => 'Servers';

  @override
  String get settingsAddServer => 'Add server';

  @override
  String get settingsRemove => 'Remove';

  @override
  String settingsRemoveConfirm(String name) {
    return 'Remove $name from this device? The token stays valid until you revoke it in the web app.';
  }

  @override
  String get cancel => 'Cancel';

  @override
  String get settingsActive => 'Active';

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get languageSystem => 'System';

  @override
  String get settingsAbout => 'About';

  @override
  String get aboutText =>
      'Free and open source under the MIT licence. Read-only: this app never changes anything on your server.';

  @override
  String get aboutSource => 'Source code';

  @override
  String get aboutWebsite => 'Website';

  @override
  String serverVersion(String version) {
    return 'Server $version';
  }

  @override
  String appVersion(String version) {
    return 'App $version';
  }

  @override
  String get pairTitle => 'Pair with a QR code';

  @override
  String get pairLead =>
      'In the OxiLytics web app open My profile → API tokens → Pair a device.';

  @override
  String get pairScan => 'Scan QR code';

  @override
  String get pairPaste => 'Paste pairing link';

  @override
  String get pairPasteNothing =>
      'The clipboard has no OxiLytics pairing link. Copy it from the Pair a device window first.';

  @override
  String get pairOrManual => 'or enter it by hand';

  @override
  String get pairCancel => 'Cancel';

  @override
  String get scanTitle => 'Scan pairing code';

  @override
  String get scanTorch => 'Flashlight';

  @override
  String get scanHint =>
      'Point the camera at the QR code in the Pair a device window.';

  @override
  String get scanWrongCode =>
      'That is not an OxiLytics pairing code. Open My profile → API tokens → Pair a device.';

  @override
  String get scanNoPermission =>
      'OxiLytics needs the camera to read the pairing code. Allow it in Settings, or paste the pairing link instead.';

  @override
  String get scanUnavailable =>
      'The camera is not available. Paste the pairing link instead.';

  @override
  String errServerTooOld(String version, String min) {
    return 'This server runs OxiLytics $version. The app needs $min or newer: update the server, then connect again.';
  }
}
