import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../api/client.dart' show Query;

/// One paired OxiLytics server. The token lives only in the OS keychain.
class Server {
  const Server({required this.id, required this.name, required this.url, required this.token, this.version = ''});
  factory Server.fromJson(Map<String, dynamic> j) => Server(
        id: j['id'] as String,
        name: j['name'] as String,
        url: j['url'] as String,
        token: j['token'] as String,
        version: (j['version'] as String?) ?? '',
      );
  final String id, name, url, token, version;
  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'url': url, 'token': token, 'version': version};
  String get host => Uri.tryParse(url)?.host ?? url;
}

class ServersState {
  const ServersState({this.servers = const [], this.activeId});
  final List<Server> servers;
  final String? activeId;
  Server? get active => servers.where((s) => s.id == activeId).firstOrNull ?? servers.firstOrNull;
}

/// Overridden in main() with the instance loaded before runApp.
final prefsProvider = Provider<SharedPreferences>((ref) => throw UnimplementedError());
final secureProvider = Provider<FlutterSecureStorage>((ref) => const FlutterSecureStorage());
final initialServersProvider = Provider<List<Server>>((ref) => const []);

class ServersNotifier extends Notifier<ServersState> {
  static const _key = 'servers.v1';
  static const _activeKey = 'servers.active';

  @override
  ServersState build() => ServersState(
        servers: ref.read(initialServersProvider),
        activeId: ref.read(prefsProvider).getString(_activeKey),
      );

  static Future<List<Server>> load(FlutterSecureStorage s) async {
    try {
      final raw = await s.read(key: _key);
      if (raw == null) return const [];
      return (jsonDecode(raw) as List).cast<Map<String, dynamic>>().map(Server.fromJson).toList();
    } on Exception {
      return const [];
    }
  }

  Future<void> _save(List<Server> list, String? active) async {
    await ref.read(secureProvider).write(key: _key, value: jsonEncode(list.map((s) => s.toJson()).toList()));
    final p = ref.read(prefsProvider);
    if (active == null) {
      await p.remove(_activeKey);
    } else {
      await p.setString(_activeKey, active);
    }
    state = ServersState(servers: list, activeId: active);
  }

  Future<void> add(Server s) => _save([...state.servers.where((x) => x.url != s.url), s], s.id);
  Future<void> select(String id) => _save(state.servers, id);
  Future<void> remove(String id) {
    final rest = state.servers.where((s) => s.id != id).toList();
    return _save(rest, state.activeId == id ? rest.firstOrNull?.id : state.activeId);
  }
}

final serversProvider = NotifierProvider<ServersNotifier, ServersState>(ServersNotifier.new);

// ---- appearance + language -------------------------------------------------

class Prefs {
  const Prefs({this.theme = ThemeMode.system, this.locale});
  final ThemeMode theme;
  final Locale? locale; // null = follow the system
}

class PrefsNotifier extends Notifier<Prefs> {
  @override
  Prefs build() {
    final p = ref.read(prefsProvider);
    final t = p.getString('theme');
    final l = p.getString('locale');
    return Prefs(
      theme: ThemeMode.values.where((m) => m.name == t).firstOrNull ?? ThemeMode.system,
      locale: l == null ? null : Locale(l),
    );
  }

  Future<void> setTheme(ThemeMode m) async {
    await ref.read(prefsProvider).setString('theme', m.name);
    state = Prefs(theme: m, locale: state.locale);
  }

  Future<void> setLocale(Locale? l) async {
    final p = ref.read(prefsProvider);
    l == null ? await p.remove('locale') : await p.setString('locale', l.languageCode);
    state = Prefs(theme: state.theme, locale: l);
  }
}

final appPrefsProvider = NotifierProvider<PrefsNotifier, Prefs>(PrefsNotifier.new);

// ---- shared filter ---------------------------------------------------------

class QueryNotifier extends Notifier<Query> {
  @override
  Query build() => Query(days: ref.read(prefsProvider).getInt('period') ?? 30);

  void setDays(int d) {
    ref.read(prefsProvider).setInt('period', d);
    state = state.copyWith(days: d);
  }

  void setPlatform(String? p) => state = p == null ? state.copyWith(clearPlatform: true) : state.copyWith(platform: p);
}

final queryProvider = NotifierProvider<QueryNotifier, Query>(QueryNotifier.new);

// ---- pairing hand-over -----------------------------------------------------

/// A pairing link that arrived from outside (deep link). The connect screen
/// takes it, fills the form and connects; null when nothing is waiting.
class PendingPairNotifier extends Notifier<({String server, String token})?> {
  @override
  ({String server, String token})? build() => null;
  void offer(({String server, String token}) p) => state = p;
  void clear() => state = null;
}

final pendingPairProvider = NotifierProvider<PendingPairNotifier, ({String server, String token})?>(PendingPairNotifier.new);
