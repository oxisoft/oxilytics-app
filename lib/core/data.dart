import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../api/client.dart';
import '../api/models.dart';
import 'state.dart';

/// Response cache in shared preferences, one namespace per server. Holds only
/// aggregated statistics the user already sees; never the token.
class PrefsCache implements ResponseCache {
  PrefsCache(this.prefs, this.serverId);
  final SharedPreferences prefs;
  final String serverId;
  String _k(String key) => 'cache.$serverId.$key';

  @override
  ({String body, DateTime at})? get(String key) {
    final raw = prefs.getString(_k(key));
    if (raw == null) return null;
    try {
      final m = jsonDecode(raw) as Map<String, dynamic>;
      return (body: m['b'] as String, at: DateTime.parse(m['t'] as String));
    } on Exception {
      return null;
    }
  }

  @override
  void put(String key, String body) =>
      prefs.setString(_k(key), jsonEncode({'b': body, 't': DateTime.now().toIso8601String()}));
}

/// Non-null while the screens show cached numbers because the server is unreachable.
class OfflineNotifier extends Notifier<DateTime?> {
  @override
  DateTime? build() => null;
  void set(DateTime? at) {
    if (state != at) state = at;
  }
}

final offlineProvider = NotifierProvider<OfflineNotifier, DateTime?>(OfflineNotifier.new);

final apiProvider = Provider<OxiClient?>((ref) {
  final s = ref.watch(serversProvider).active;
  if (s == null) return null;
  final c = OxiClient(
    baseUrl: s.url,
    token: s.token,
    cache: PrefsCache(ref.read(prefsProvider), s.id),
    onCacheUsed: (at) => Future.microtask(() => ref.read(offlineProvider.notifier).set(at)),
  );
  ref.onDispose(c.close);
  return c;
});

OxiClient _api(Ref ref) {
  final c = ref.watch(apiProvider);
  if (c == null) throw const ApiError(ApiErrorKind.unauthorized);
  return c;
}

final summaryProvider = FutureProvider.autoDispose.family<Summary, Query>((ref, q) => _api(ref).summary(q));
final seriesProvider = FutureProvider.autoDispose.family<Series, Query>((ref, q) => _api(ref).series(q));
final countriesProvider = FutureProvider.autoDispose.family<Countries, Query>((ref, q) => _api(ref).countries(q));
final productsProvider = FutureProvider.autoDispose.family<List<ProductRow>, Query>((ref, q) async {
  final rows = await _api(ref).products(q);
  final key = q.platform;
  int dl(ProductRow r) => key == null ? r.totals.downloads : (r.byPlatform[key]?.downloads ?? 0);
  rows.sort((a, b) => dl(b).compareTo(dl(a)));
  return key == null ? rows : rows.where((r) => r.platforms.contains(key)).toList();
});
final productSeriesProvider = FutureProvider.autoDispose.family<Series, Query>((ref, q) => _api(ref).series(q));

typedef ReviewQuery = ({Query q, List<int> ratings});
final reviewsProvider = FutureProvider.autoDispose.family<List<Review>, ReviewQuery>(
    (ref, rq) => _api(ref).reviews(rq.q, ratings: rq.ratings));

final syncStatusProvider = FutureProvider.autoDispose<SyncStatus>((ref) => _api(ref).syncStatus());
final syncRunsProvider = FutureProvider.autoDispose<List<SyncRun>>((ref) => _api(ref).syncRuns());
