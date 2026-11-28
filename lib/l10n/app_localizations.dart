import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ru.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of L10n
/// returned by `L10n.of(context)`.
///
/// Applications need to include `L10n.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: L10n.localizationsDelegates,
///   supportedLocales: L10n.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the L10n.supportedLocales
/// property.
abstract class L10n {
  L10n(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static L10n of(BuildContext context) {
    return Localizations.of<L10n>(context, L10n)!;
  }

  static const LocalizationsDelegate<L10n> delegate = _L10nDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ru'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'OxiLytics'**
  String get appTitle;

  /// No description provided for @navDashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get navDashboard;

  /// No description provided for @navProducts.
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get navProducts;

  /// No description provided for @navReviews.
  ///
  /// In en, this message translates to:
  /// **'Reviews'**
  String get navReviews;

  /// No description provided for @navSync.
  ///
  /// In en, this message translates to:
  /// **'Sync'**
  String get navSync;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @connectTitle.
  ///
  /// In en, this message translates to:
  /// **'Connect your server'**
  String get connectTitle;

  /// No description provided for @connectLead.
  ///
  /// In en, this message translates to:
  /// **'OxiLytics reads the numbers from your own OxiLytics server. Nothing is sent anywhere else.'**
  String get connectLead;

  /// No description provided for @connectUrl.
  ///
  /// In en, this message translates to:
  /// **'Server address'**
  String get connectUrl;

  /// No description provided for @connectUrlHint.
  ///
  /// In en, this message translates to:
  /// **'https://stats.example.com'**
  String get connectUrlHint;

  /// No description provided for @connectToken.
  ///
  /// In en, this message translates to:
  /// **'API token'**
  String get connectToken;

  /// No description provided for @connectTokenHint.
  ///
  /// In en, this message translates to:
  /// **'Read-only token from My profile → API tokens'**
  String get connectTokenHint;

  /// No description provided for @connectName.
  ///
  /// In en, this message translates to:
  /// **'Name (optional)'**
  String get connectName;

  /// No description provided for @connectNameHint.
  ///
  /// In en, this message translates to:
  /// **'Work, Personal…'**
  String get connectNameHint;

  /// No description provided for @connectButton.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get connectButton;

  /// No description provided for @connectChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking…'**
  String get connectChecking;

  /// No description provided for @connectHelp.
  ///
  /// In en, this message translates to:
  /// **'To enter it by hand: in the OxiLytics web app open My profile → API tokens and create a read-only token for this device.'**
  String get connectHelp;

  /// No description provided for @connectAllowInsecure.
  ///
  /// In en, this message translates to:
  /// **'Allow plain HTTP (only for a server on your own network)'**
  String get connectAllowInsecure;

  /// No description provided for @errInvalidUrl.
  ///
  /// In en, this message translates to:
  /// **'Enter a full address starting with https://'**
  String get errInvalidUrl;

  /// No description provided for @errHttpsOnly.
  ///
  /// In en, this message translates to:
  /// **'Only https:// is allowed, except for local network servers with the switch below.'**
  String get errHttpsOnly;

  /// No description provided for @errUnauthorized.
  ///
  /// In en, this message translates to:
  /// **'The server rejected the token. Create a new one and try again.'**
  String get errUnauthorized;

  /// No description provided for @errNotOxiLytics.
  ///
  /// In en, this message translates to:
  /// **'This address does not answer like an OxiLytics server.'**
  String get errNotOxiLytics;

  /// No description provided for @errNetwork.
  ///
  /// In en, this message translates to:
  /// **'Cannot reach the server: {detail}'**
  String errNetwork(String detail);

  /// No description provided for @errServer.
  ///
  /// In en, this message translates to:
  /// **'The server answered with an error ({code}).'**
  String errServer(int code);

  /// No description provided for @errSetupMode.
  ///
  /// In en, this message translates to:
  /// **'The server is in setup mode: connect a store in the web app first.'**
  String get errSetupMode;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @period7.
  ///
  /// In en, this message translates to:
  /// **'7 days'**
  String get period7;

  /// No description provided for @period30.
  ///
  /// In en, this message translates to:
  /// **'30 days'**
  String get period30;

  /// No description provided for @period90.
  ///
  /// In en, this message translates to:
  /// **'90 days'**
  String get period90;

  /// No description provided for @period365.
  ///
  /// In en, this message translates to:
  /// **'12 months'**
  String get period365;

  /// No description provided for @platformAll.
  ///
  /// In en, this message translates to:
  /// **'All platforms'**
  String get platformAll;

  /// No description provided for @platformIos.
  ///
  /// In en, this message translates to:
  /// **'iOS'**
  String get platformIos;

  /// No description provided for @platformMacos.
  ///
  /// In en, this message translates to:
  /// **'macOS'**
  String get platformMacos;

  /// No description provided for @platformAndroid.
  ///
  /// In en, this message translates to:
  /// **'Android'**
  String get platformAndroid;

  /// No description provided for @kpiDownloads.
  ///
  /// In en, this message translates to:
  /// **'Downloads'**
  String get kpiDownloads;

  /// No description provided for @kpiRedownloads.
  ///
  /// In en, this message translates to:
  /// **'Redownloads'**
  String get kpiRedownloads;

  /// No description provided for @kpiUninstalls.
  ///
  /// In en, this message translates to:
  /// **'Uninstalls'**
  String get kpiUninstalls;

  /// No description provided for @kpiCrashes.
  ///
  /// In en, this message translates to:
  /// **'Crashes'**
  String get kpiCrashes;

  /// No description provided for @kpiRating.
  ///
  /// In en, this message translates to:
  /// **'Rating'**
  String get kpiRating;

  /// No description provided for @kpiReviews.
  ///
  /// In en, this message translates to:
  /// **'New reviews'**
  String get kpiReviews;

  /// No description provided for @vsPrevious.
  ///
  /// In en, this message translates to:
  /// **'vs previous {days} days'**
  String vsPrevious(int days);

  /// No description provided for @noPrevious.
  ///
  /// In en, this message translates to:
  /// **'no data for the previous period'**
  String get noPrevious;

  /// No description provided for @reviewsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{no reviews} =1{1 review} other{{count} reviews}}'**
  String reviewsCount(int count);

  /// No description provided for @onlyStore.
  ///
  /// In en, this message translates to:
  /// **'{store} only'**
  String onlyStore(String store);

  /// No description provided for @chartDownloads.
  ///
  /// In en, this message translates to:
  /// **'Downloads by platform'**
  String get chartDownloads;

  /// No description provided for @topProducts.
  ///
  /// In en, this message translates to:
  /// **'Top products'**
  String get topProducts;

  /// No description provided for @topCountries.
  ///
  /// In en, this message translates to:
  /// **'Top countries'**
  String get topCountries;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get seeAll;

  /// No description provided for @noData.
  ///
  /// In en, this message translates to:
  /// **'No data for this period yet.'**
  String get noData;

  /// No description provided for @asOf.
  ///
  /// In en, this message translates to:
  /// **'as of {time}'**
  String asOf(String time);

  /// No description provided for @offline.
  ///
  /// In en, this message translates to:
  /// **'Offline: showing saved numbers'**
  String get offline;

  /// No description provided for @productsTitle.
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get productsTitle;

  /// No description provided for @productsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No products yet. Link store listings into products in the web app.'**
  String get productsEmpty;

  /// No description provided for @productPlatforms.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 platform} few{{count} platforms} many{{count} platforms} other{{count} platforms}}'**
  String productPlatforms(int count);

  /// No description provided for @lastReview.
  ///
  /// In en, this message translates to:
  /// **'Last review {date}'**
  String lastReview(String date);

  /// No description provided for @reviewsTitle.
  ///
  /// In en, this message translates to:
  /// **'Reviews'**
  String get reviewsTitle;

  /// No description provided for @reviewsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No reviews in this period.'**
  String get reviewsEmpty;

  /// No description provided for @reviewNoText.
  ///
  /// In en, this message translates to:
  /// **'Rating without text'**
  String get reviewNoText;

  /// No description provided for @reviewVersion.
  ///
  /// In en, this message translates to:
  /// **'v{version}'**
  String reviewVersion(String version);

  /// No description provided for @filterAllRatings.
  ///
  /// In en, this message translates to:
  /// **'All ratings'**
  String get filterAllRatings;

  /// No description provided for @syncTitle.
  ///
  /// In en, this message translates to:
  /// **'Sync'**
  String get syncTitle;

  /// No description provided for @syncLast.
  ///
  /// In en, this message translates to:
  /// **'Last sync'**
  String get syncLast;

  /// No description provided for @syncNext.
  ///
  /// In en, this message translates to:
  /// **'Next scheduled sync'**
  String get syncNext;

  /// No description provided for @syncSucceeded.
  ///
  /// In en, this message translates to:
  /// **'Succeeded'**
  String get syncSucceeded;

  /// No description provided for @syncFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get syncFailed;

  /// No description provided for @syncRunning.
  ///
  /// In en, this message translates to:
  /// **'Running'**
  String get syncRunning;

  /// No description provided for @syncPartial.
  ///
  /// In en, this message translates to:
  /// **'Partly succeeded'**
  String get syncPartial;

  /// No description provided for @syncNever.
  ///
  /// In en, this message translates to:
  /// **'Never synced'**
  String get syncNever;

  /// No description provided for @syncApps.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} apps'**
  String syncApps(int done, int total);

  /// No description provided for @syncRows.
  ///
  /// In en, this message translates to:
  /// **'{count} rows'**
  String syncRows(int count);

  /// No description provided for @syncFailedBanner.
  ///
  /// In en, this message translates to:
  /// **'The last {store} sync failed'**
  String syncFailedBanner(String store);

  /// No description provided for @storeAppStore.
  ///
  /// In en, this message translates to:
  /// **'App Store'**
  String get storeAppStore;

  /// No description provided for @storeGooglePlay.
  ///
  /// In en, this message translates to:
  /// **'Google Play'**
  String get storeGooglePlay;

  /// No description provided for @syncHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get syncHistory;

  /// No description provided for @syncReadOnlyNote.
  ///
  /// In en, this message translates to:
  /// **'Syncs run on your server on schedule. Start one manually in the web app.'**
  String get syncReadOnlyNote;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsServers.
  ///
  /// In en, this message translates to:
  /// **'Servers'**
  String get settingsServers;

  /// No description provided for @settingsAddServer.
  ///
  /// In en, this message translates to:
  /// **'Add server'**
  String get settingsAddServer;

  /// No description provided for @settingsRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get settingsRemove;

  /// No description provided for @settingsRemoveConfirm.
  ///
  /// In en, this message translates to:
  /// **'Remove {name} from this device? The token stays valid until you revoke it in the web app.'**
  String settingsRemoveConfirm(String name);

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @settingsActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get settingsActive;

  /// No description provided for @settingsAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearance;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get languageSystem;

  /// No description provided for @settingsAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsAbout;

  /// No description provided for @aboutText.
  ///
  /// In en, this message translates to:
  /// **'Free and open source under the MIT licence. Read-only: this app never changes anything on your server.'**
  String get aboutText;

  /// No description provided for @aboutSource.
  ///
  /// In en, this message translates to:
  /// **'Source code'**
  String get aboutSource;

  /// No description provided for @aboutWebsite.
  ///
  /// In en, this message translates to:
  /// **'Website'**
  String get aboutWebsite;

  /// No description provided for @serverVersion.
  ///
  /// In en, this message translates to:
  /// **'Server {version}'**
  String serverVersion(String version);

  /// No description provided for @appVersion.
  ///
  /// In en, this message translates to:
  /// **'App {version}'**
  String appVersion(String version);

  /// No description provided for @pairTitle.
  ///
  /// In en, this message translates to:
  /// **'Pair with a QR code'**
  String get pairTitle;

  /// No description provided for @pairLead.
  ///
  /// In en, this message translates to:
  /// **'In the OxiLytics web app open My profile → API tokens → Pair a device.'**
  String get pairLead;

  /// No description provided for @pairScan.
  ///
  /// In en, this message translates to:
  /// **'Scan QR code'**
  String get pairScan;

  /// No description provided for @pairPaste.
  ///
  /// In en, this message translates to:
  /// **'Paste pairing link'**
  String get pairPaste;

  /// No description provided for @pairPasteNothing.
  ///
  /// In en, this message translates to:
  /// **'The clipboard has no OxiLytics pairing link. Copy it from the Pair a device window first.'**
  String get pairPasteNothing;

  /// No description provided for @pairOrManual.
  ///
  /// In en, this message translates to:
  /// **'or enter it by hand'**
  String get pairOrManual;

  /// No description provided for @pairCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get pairCancel;

  /// No description provided for @scanTitle.
  ///
  /// In en, this message translates to:
  /// **'Scan pairing code'**
  String get scanTitle;

  /// No description provided for @scanTorch.
  ///
  /// In en, this message translates to:
  /// **'Flashlight'**
  String get scanTorch;

  /// No description provided for @scanHint.
  ///
  /// In en, this message translates to:
  /// **'Point the camera at the QR code in the Pair a device window.'**
  String get scanHint;

  /// No description provided for @scanWrongCode.
  ///
  /// In en, this message translates to:
  /// **'That is not an OxiLytics pairing code. Open My profile → API tokens → Pair a device.'**
  String get scanWrongCode;

  /// No description provided for @scanNoPermission.
  ///
  /// In en, this message translates to:
  /// **'OxiLytics needs the camera to read the pairing code. Allow it in Settings, or paste the pairing link instead.'**
  String get scanNoPermission;

  /// No description provided for @scanUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The camera is not available. Paste the pairing link instead.'**
  String get scanUnavailable;

  /// No description provided for @errServerTooOld.
  ///
  /// In en, this message translates to:
  /// **'This server runs OxiLytics {version}. The app needs {min} or newer: update the server, then connect again.'**
  String errServerTooOld(String version, String min);
}

class _L10nDelegate extends LocalizationsDelegate<L10n> {
  const _L10nDelegate();

  @override
  Future<L10n> load(Locale locale) {
    return SynchronousFuture<L10n>(lookupL10n(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ru'].contains(locale.languageCode);

  @override
  bool shouldReload(_L10nDelegate old) => false;
}

L10n lookupL10n(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return L10nEn();
    case 'ru':
      return L10nRu();
  }

  throw FlutterError(
    'L10n.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
