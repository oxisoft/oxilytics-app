import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:oxilytics/api/client.dart';
import 'package:oxilytics/api/models.dart';

// Made-up numbers in the shape of OxiLytics 1.0.16 responses.
const _summary = {
  'from': '2026-01-01',
  'to': '2026-01-30',
  'totals': {'downloads': 162, 'redownloads': 27, 'updates': 23, 'uninstalls': 34, 'crashes': 3, 'anrs': 0},
  'prev': {'downloads': 300, 'redownloads': 32, 'updates': 2, 'uninstalls': 45, 'crashes': 3, 'anrs': 1},
  'by_platform': {
    'android': {'downloads': 40, 'uninstalls': 32, 'crashes': 3},
    'ios': {'downloads': 120, 'redownloads': 27},
    'macos': {'downloads': 2},
  },
  'reviews': {
    'count': 5,
    'avg': 4.8,
    'histogram': {'1': 0, '2': 0, '3': 0, '4': 1, '5': 4},
    'by_platform': {'android': {'count': 5, 'avg': 4.8}},
  },
};

const _products = [
  {
    'product': {'id': 10, 'name': 'Demo Notes', 'slug': 'demo-notes', 'icon_url': null},
    'apps': [
      {'id': 1, 'store': 'appstore', 'name': 'Demo Notes', 'platform': 'ios', 'icon_url': 'https://x/i.png', 'rating_avg': 4.0, 'rating_count': 10},
      {'id': 2, 'store': 'googleplay', 'name': 'Demo Notes', 'platform': 'android', 'rating_avg': 5.0, 'rating_count': 30},
    ],
    'totals': {'downloads': 12},
    'prev': {'downloads': 0},
    'by_platform': {'android': {'downloads': 2}, 'ios': {'downloads': 10}},
    'last_review_at': '2026-01-16T08:25:24Z',
  },
];

http.Response _json(Object body) =>
    http.Response(jsonEncode(body), 200, headers: {'content-type': 'application/json; charset=utf-8'});

void main() {
  test('summary parses totals, previous period and platform split', () {
    final s = Summary.fromJson(_summary);
    expect(s.totals.downloads, 162);
    expect(s.prev.downloads, 300);
    expect(s.byPlatform['ios']!.downloads, 120);
    expect(s.byPlatform['android']!.redownloads, 0, reason: 'missing fields read as 0');
    expect(s.reviews.histogram[5], 4);
    expect(s.reviews.byPlatform['android']!.$1, 5);
  });

  test('product rating is weighted by rating count; icon falls back to a listing', () {
    final p = ProductRow.fromJson(_products.first);
    expect(p.rating, closeTo((4.0 * 10 + 5.0 * 30) / 40, 1e-9));
    expect(p.icon, 'https://x/i.png');
    expect(p.platforms, {'ios', 'android'});
  });

  test('client sends the bearer token and only GET requests', () async {
    final seen = <http.Request>[];
    final c = OxiClient(
      baseUrl: 'https://stats.example.com',
      token: 'tok',
      httpClient: MockClient((r) async {
        seen.add(r);
        return switch (r.url.path) {
          '/api/version' => _json({'version': 'v1.0.16'}),
          '/api/me' => _json({'name': 'Ann', 'email': 'a@x'}),
          '/api/products' => _json(_products),
          _ => http.Response('nope', 404),
        };
      }),
    );
    final info = await c.probe();
    expect(info.version, 'v1.0.16');
    final rows = await c.products(const Query(days: 30, platform: 'ios'));
    expect(rows.single.name, 'Demo Notes');
    expect(seen.every((r) => r.method == 'GET'), isTrue);
    expect(seen.every((r) => r.headers['Authorization'] == 'Bearer tok'), isTrue);
    expect(seen.last.url.queryParameters['platform'], 'ios');
  });

  test('401 is reported as a rejected token, HTML as not-OxiLytics', () async {
    Future<ApiErrorKind> kindFor(http.Response res) async {
      final c = OxiClient(baseUrl: 'https://x', token: 't', httpClient: MockClient((_) async => res));
      try {
        await c.probe();
      } on ApiError catch (e) {
        return e.kind;
      }
      fail('no error');
    }

    expect(await kindFor(http.Response('', 401)), ApiErrorKind.unauthorized);
    expect(await kindFor(http.Response('<html>', 200, headers: {'content-type': 'text/html'})), ApiErrorKind.notOxiLytics);
  });

  test('network failure serves the cached answer and reports its time', () async {
    final cache = _MemCache();
    var online = true;
    DateTime? staleAt;
    var calls = 0;
    final c = OxiClient(
      baseUrl: 'https://x',
      token: 't',
      cache: cache,
      onCacheUsed: (at) {
        calls++;
        staleAt = at;
      },
      httpClient: MockClient((_) async {
        if (!online) throw http.ClientException('offline');
        return _json(_summary);
      }),
    );
    const q = Query(days: 30);
    expect((await c.summary(q)).totals.downloads, 162);
    expect(staleAt, isNull);
    online = false;
    expect((await c.summary(q)).totals.downloads, 162);
    expect(staleAt, isNotNull);
    expect(calls, 2);
  });

  test('query range ends yesterday and picks the bucket by length', () {
    const q = Query(days: 7);
    final r = q.range;
    final to = DateTime.parse(r.to), from = DateTime.parse(r.from);
    expect(to.difference(from).inDays, 6);
    expect(q.bucket, 'day');
    expect(const Query(days: 90).bucket, 'week');
    expect(const Query(days: 365).bucket, 'month');
  });
}

class _MemCache implements ResponseCache {
  final _m = <String, ({String body, DateTime at})>{};
  @override
  ({String body, DateTime at})? get(String key) => _m[key];
  @override
  void put(String key, String body) => _m[key] = (body: body, at: DateTime.now());
}
