/// Plain models for the OxiLytics HTTP API (server >= 1.0.16). Parsing is
/// lenient: unknown fields are ignored and missing numbers read as 0, so an
/// older or newer server never crashes the app.
library;

int _i(Object? v) => v is num ? v.toInt() : 0;
double? _d(Object? v) => v is num ? v.toDouble() : null;
String? _s(Object? v) => v is String ? v : null;
Map<String, dynamic> _m(Object? v) => v is Map<String, dynamic> ? v : const {};
List<dynamic> _l(Object? v) => v is List ? v : const [];
DateTime? _t(Object? v) => v is String ? DateTime.tryParse(v) : null;

class Totals {
  const Totals({this.downloads = 0, this.redownloads = 0, this.updates = 0, this.uninstalls = 0, this.crashes = 0, this.anrs = 0});
  factory Totals.fromJson(Object? j) {
    final m = _m(j);
    return Totals(
      downloads: _i(m['downloads']),
      redownloads: _i(m['redownloads']),
      updates: _i(m['updates']),
      uninstalls: _i(m['uninstalls']),
      crashes: _i(m['crashes']),
      anrs: _i(m['anrs']),
    );
  }
  final int downloads, redownloads, updates, uninstalls, crashes, anrs;

  int metric(String name) => switch (name) {
        'downloads' => downloads,
        'redownloads' => redownloads,
        'updates' => updates,
        'uninstalls' => uninstalls,
        'crashes' => crashes,
        'anrs' => anrs,
        _ => 0,
      };
}

Map<String, Totals> _byPlatform(Object? j) =>
    {for (final e in _m(j).entries) e.key: Totals.fromJson(e.value)};

class RatingStats {
  const RatingStats({this.count = 0, this.avg, this.histogram = const {}, this.byPlatform = const {}});
  factory RatingStats.fromJson(Object? j) {
    final m = _m(j);
    return RatingStats(
      count: _i(m['count']),
      avg: _d(m['avg']),
      histogram: {for (final e in _m(m['histogram']).entries) int.tryParse(e.key) ?? 0: _i(e.value)},
      byPlatform: {for (final e in _m(m['by_platform']).entries) e.key: (_i(_m(e.value)['count']), _d(_m(e.value)['avg']))},
    );
  }
  final int count;
  final double? avg;
  final Map<int, int> histogram;
  final Map<String, (int, double?)> byPlatform;
}

class Summary {
  const Summary({required this.from, required this.to, required this.totals, required this.prev, required this.byPlatform, required this.reviews});
  factory Summary.fromJson(Map<String, dynamic> j) => Summary(
        from: _s(j['from']) ?? '',
        to: _s(j['to']) ?? '',
        totals: Totals.fromJson(j['totals']),
        prev: Totals.fromJson(j['prev']),
        byPlatform: _byPlatform(j['by_platform']),
        reviews: RatingStats.fromJson(j['reviews']),
      );
  final String from, to;
  final Totals totals, prev;
  final Map<String, Totals> byPlatform;
  final RatingStats reviews;
}

class Series {
  const Series({required this.buckets, required this.lines});
  factory Series.fromJson(Map<String, dynamic> j) => Series(
        buckets: _l(j['buckets']).whereType<String>().toList(),
        lines: [
          for (final s in _l(j['series']))
            (key: _s(_m(s)['key']) ?? '', label: _s(_m(s)['label']) ?? '', values: _l(_m(s)['values']).map(_i).toList()),
        ],
      );
  final List<String> buckets;
  final List<({String key, String label, List<int> values})> lines;

  bool get isEmpty => lines.every((l) => l.values.every((v) => v == 0));
}

class StoreApp {
  const StoreApp({required this.id, required this.store, required this.name, required this.platform, this.iconUrl, this.ratingAvg, this.ratingCount});
  factory StoreApp.fromJson(Object? j) {
    final m = _m(j);
    return StoreApp(
      id: _i(m['id']),
      store: _s(m['store']) ?? '',
      name: _s(m['name']) ?? '',
      platform: _s(m['platform']) ?? '',
      iconUrl: _s(m['icon_url']),
      // Apple reports 0 for "no ratings yet"; treat it as no rating, not as zero stars.
      ratingAvg: (_d(m['rating_avg']) ?? 0) > 0 ? _d(m['rating_avg']) : null,
      ratingCount: m['rating_count'] is num ? _i(m['rating_count']) : null,
    );
  }
  final int id;
  final String store, name, platform;
  final String? iconUrl;
  final double? ratingAvg;
  final int? ratingCount;
}

class ProductRow {
  const ProductRow({required this.id, required this.name, required this.slug, this.iconUrl, required this.apps, required this.totals, required this.prev, required this.byPlatform, this.lastReviewAt});
  factory ProductRow.fromJson(Object? j) {
    final m = _m(j);
    final p = _m(m['product']);
    return ProductRow(
      id: _i(p['id']),
      name: _s(p['name']) ?? '',
      slug: _s(p['slug']) ?? '',
      iconUrl: _s(p['icon_url']),
      apps: _l(m['apps']).map(StoreApp.fromJson).toList(),
      totals: Totals.fromJson(m['totals']),
      prev: Totals.fromJson(m['prev']),
      byPlatform: _byPlatform(m['by_platform']),
      lastReviewAt: _t(m['last_review_at']),
    );
  }
  final int id;
  final String name, slug;
  final String? iconUrl;
  final List<StoreApp> apps;
  final Totals totals, prev;
  final Map<String, Totals> byPlatform;
  final DateTime? lastReviewAt;

  /// Store-reported average across the product's listings, weighted by count.
  double? get rating {
    var n = 0, sum = 0.0;
    for (final a in apps) {
      if (a.ratingAvg != null) {
        final c = (a.ratingCount ?? 1).clamp(1, 1 << 30);
        n += c;
        sum += a.ratingAvg! * c;
      }
    }
    return n == 0 ? null : sum / n;
  }

  String? get icon => iconUrl ?? apps.map((a) => a.iconUrl).whereType<String>().firstOrNull;
  Set<String> get platforms => apps.map((a) => a.platform).toSet();
}

class CountryRow {
  const CountryRow(this.country, this.value);
  final String country;
  final int value;
}

class Countries {
  const Countries(this.rows, this.total);
  factory Countries.fromJson(Map<String, dynamic> j) => Countries(
        _l(j['rows']).map((r) => CountryRow(_s(_m(r)['country']) ?? '??', _i(_m(r)['value']))).toList(),
        _i(j['total']),
      );
  final List<CountryRow> rows;
  final int total;
}

class Review {
  const Review({required this.id, required this.rating, this.title, this.body, this.author, this.country, this.appVersion, required this.createdAt, required this.appName, required this.platform, required this.store, this.reply});
  factory Review.fromJson(Object? j) {
    final m = _m(j);
    return Review(
      id: _i(m['id']),
      rating: _i(m['rating']),
      title: _s(m['title']),
      body: _s(m['body']),
      author: _s(m['author']),
      country: _s(m['country']),
      appVersion: _s(m['app_version']),
      createdAt: _t(m['created_at']) ?? DateTime.fromMillisecondsSinceEpoch(0),
      appName: _s(m['app_name']) ?? '',
      platform: _s(m['platform']) ?? '',
      store: _s(m['store']) ?? '',
      reply: _s(m['developer_reply']),
    );
  }
  final int id, rating;
  final String? title, body, author, country, appVersion, reply;
  final DateTime createdAt;
  final String appName, platform, store;
}

class SyncRun {
  const SyncRun({required this.id, required this.store, required this.status, this.startedAt, this.finishedAt, required this.appsDone, required this.appsTotal, required this.rows, this.error});
  factory SyncRun.fromJson(Object? j) {
    final m = _m(j);
    return SyncRun(
      id: _i(m['id']),
      store: _s(m['store']) ?? '',
      status: _s(m['status']) ?? '',
      startedAt: _t(m['started_at']),
      finishedAt: _t(m['finished_at']),
      appsDone: _i(m['apps_done']),
      appsTotal: _i(m['apps_total']),
      rows: _i(m['rows_metrics']) + _i(m['rows_reviews']),
      error: _s(m['error']),
    );
  }
  final int id, appsDone, appsTotal, rows;
  final String store, status;
  final DateTime? startedAt, finishedAt;
  final String? error;

  bool get failed => status == 'failed';
}

class StoreSync {
  const StoreSync({required this.store, required this.configured, this.last, this.running});
  final String store;
  final bool configured;
  final SyncRun? last, running;
}

class SyncStatus {
  const SyncStatus({this.nextScheduled, required this.stores});
  factory SyncStatus.fromJson(Map<String, dynamic> j) => SyncStatus(
        nextScheduled: _t(j['next_scheduled']),
        stores: [
          for (final e in _m(j['stores']).entries)
            StoreSync(
              store: e.key,
              configured: _m(e.value)['configured'] == true,
              last: _m(e.value)['last'] is Map ? SyncRun.fromJson(_m(e.value)['last']) : null,
              running: _m(e.value)['running'] is Map ? SyncRun.fromJson(_m(e.value)['running']) : null,
            ),
        ]..sort((a, b) => a.store.compareTo(b.store)),
      );
  final DateTime? nextScheduled;
  final List<StoreSync> stores;

  List<StoreSync> get failing => stores.where((s) => s.configured && s.running == null && (s.last?.failed ?? false)).toList();
}

class ServerInfo {
  const ServerInfo({required this.version, required this.userName, required this.userEmail});
  final String version, userName, userEmail;
}

List<T> parseList<T>(Object? j, T Function(Object?) f) => _l(j).map(f).toList();
List<dynamic> rowsOf(Object? j) => j is List ? j : _l(_m(j)['rows']);
