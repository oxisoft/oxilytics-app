import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/pairing.dart';
import 'core/state.dart';
import 'l10n/app_localizations.dart';
import 'l10n/delegates.dart';
import 'screens/connect_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/products_screen.dart';
import 'screens/reviews_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/sync_screen.dart';
import 'theme/app_theme.dart';
import 'ui/shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  var servers = await ServersNotifier.load(const FlutterSecureStorage());
  // Development / screenshot builds only: `--dart-define=OXI_DEV_SERVER=<url>`
  // starts connected to that server without storing anything.
  const devUrl = String.fromEnvironment('OXI_DEV_SERVER');
  if (devUrl.isNotEmpty && servers.isEmpty) {
    servers = [
      const Server(
        id: 'dev',
        name: String.fromEnvironment('OXI_DEV_NAME', defaultValue: 'Dev server'),
        url: devUrl,
        token: String.fromEnvironment('OXI_DEV_TOKEN', defaultValue: 'dev'),
      ),
    ];
  }
  runApp(ProviderScope(
    overrides: [
      prefsProvider.overrideWithValue(prefs),
      initialServersProvider.overrideWithValue(servers),
    ],
    child: const OxiLyticsApp(),
  ));
}

final _router = GoRouter(
  initialLocation: '/',
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, nav) => Shell(nav: nav),
      branches: [
        StatefulShellBranch(routes: [GoRoute(path: '/', builder: (_, _) => const DashboardScreen())]),
        StatefulShellBranch(routes: [GoRoute(path: '/products', builder: (_, _) => const ProductsScreen())]),
        StatefulShellBranch(routes: [GoRoute(path: '/reviews', builder: (_, _) => const ReviewsScreen())]),
        StatefulShellBranch(routes: [GoRoute(path: '/sync', builder: (_, _) => const SyncScreen())]),
        StatefulShellBranch(routes: [GoRoute(path: '/settings', builder: (_, _) => const SettingsScreen())]),
      ],
    ),
  ],
);

class OxiLyticsApp extends ConsumerStatefulWidget {
  const OxiLyticsApp({super.key});
  @override
  ConsumerState<OxiLyticsApp> createState() => _OxiLyticsAppState();
}

class _OxiLyticsAppState extends ConsumerState<OxiLyticsApp> {
  StreamSubscription<Uri>? _links;

  @override
  void initState() {
    super.initState();
    // oxilytics://pair links opened from the camera app, a browser or a chat.
    if (!kIsWeb) {
      try {
        _links = AppLinks().uriLinkStream.listen((uri) {
          final p = parsePairLink(uri.toString());
          if (p != null) ref.read(pendingPairProvider.notifier).offer(p);
        }, onError: (_) {});
      } on Object {
        // Platform without deep link support (tests, Linux dev runs).
      }
    }
  }

  @override
  void dispose() {
    _links?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final prefs = ref.watch(appPrefsProvider);
    final hasServer = ref.watch(serversProvider.select((s) => s.active != null));
    final pending = ref.watch(pendingPairProvider) != null;
    final light = buildTheme(Brightness.light);
    final dark = buildTheme(Brightness.dark);
    if (!hasServer || pending) {
      return MaterialApp(
        onGenerateTitle: (c) => L10n.of(c).appTitle,
        debugShowCheckedModeBanner: false,
        theme: light,
        darkTheme: dark,
        themeMode: prefs.theme,
        locale: prefs.locale,
        supportedLocales: L10n.supportedLocales,
        localizationsDelegates: appLocalizationsDelegates,
        home: ConnectScreen(fromLink: pending && hasServer),
      );
    }
    return MaterialApp.router(
      onGenerateTitle: (c) => L10n.of(c).appTitle,
      debugShowCheckedModeBanner: false,
      theme: light,
      darkTheme: dark,
      themeMode: prefs.theme,
      locale: prefs.locale,
      supportedLocales: L10n.supportedLocales,
      localizationsDelegates: appLocalizationsDelegates,
      routerConfig: _router,
    );
  }
}
