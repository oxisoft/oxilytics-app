import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'models.dart';

enum ApiErrorKind { unauthorized, notOxiLytics, setupMode, network, server }

class ApiError implements Exception {
  const ApiError(this.kind, {this.code = 0, this.detail = ''});
  final ApiErrorKind kind;
  final int code;
  final String detail;
  @override
  String toString() => 'ApiError($kind, $code, $detail)';
}

/// Read-only client for one OxiLytics server. Only GET requests exist here on
/// purpose: the app never changes anything on the server.
class OxiClient {
  OxiClient({required this.baseUrl, required this.token, http.Client? httpClient, this.cache, this.onCacheUsed})
      : _http = httpClient ?? http.Client();

  final String baseUrl;
  final String token;
  final http.Client _http;

  /// Last good answer per request, used when the network fails (offline mode).
  final ResponseCache? cache;

  /// Called with the time of the cached answer when one was served instead
  /// of a live one; called with null after a live answer.
  final void Function(DateTime? cachedAt)? onCacheUsed;

  static const timeout = Duration(seconds: 20);

  Future<Object?> getJson(String path, [Map<String, String>? query]) async {
    final key = Uri(path: path, queryParameters: query).toString();
    try {
      final body = await _fetch(path, query);
      cache?.put(key, body);
      onCacheUsed?.call(null);
      return jsonDecode(body);
    } on ApiError catch (e) {
      if (e.kind == ApiErrorKind.network) {
        final hit = cache?.get(key);
        if (hit != null) {
          onCacheUsed?.call(hit.at);
          return jsonDecode(hit.body);
        }
      }
      rethrow;
    }
  }

  Future<String> _fetch(String path, Map<String, String>? query) async {
    final uri = Uri.parse(baseUrl).replace(
      path: '/api$path',
      queryParameters: (query == null || query.isEmpty) ? null : query,
    );
    http.Response res;
    try {
      res = await _http.get(uri, headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      }).timeout(timeout);
    } on TimeoutException {
      throw const ApiError(ApiErrorKind.network, detail: 'timeout');
    } on http.ClientException catch (e) {
      throw ApiError(ApiErrorKind.network, detail: e.message);
    } on Exception catch (e) {
      // SocketException / HandshakeException on native, without importing dart:io (web build).
      throw ApiError(ApiErrorKind.network, detail: e.toString());
    }
    if (res.statusCode == 401 || res.statusCode == 403) {
      throw ApiError(ApiErrorKind.unauthorized, code: res.statusCode);
    }
    if (res.statusCode == 409 || res.statusCode == 503) {
      final body = utf8.decode(res.bodyBytes);
      if (body.contains('setup')) throw ApiError(ApiErrorKind.setupMode, code: res.statusCode);
    }
    if (res.statusCode >= 400) throw ApiError(ApiErrorKind.server, code: res.statusCode);
    final type = res.headers['content-type'] ?? '';
    if (!type.contains('json')) throw ApiError(ApiErrorKind.notOxiLytics, code: res.statusCode);
    final body = utf8.decode(res.bodyBytes);
    try {
      jsonDecode(body);
    } on FormatException {
      throw ApiError(ApiErrorKind.notOxiLytics, code: res.statusCode);
    }
    return body;
  }

  Future<Map<String, dynamic>> _obj(String path, [Map<String, String>? q]) async {
    final j = await getJson(path, q);
    if (j is! Map<String, dynamic>) throw const ApiError(ApiErrorKind.notOxiLytics);
    return j;
  }

  /// Proves the address is an OxiLytics server and the token works.
  Future<ServerInfo> probe() async {
    final v = await _obj('/version');
    if (v['version'] is! String) throw const ApiError(ApiErrorKind.notOxiLytics);
    final me = await _obj('/me');
    return ServerInfo(
      version: v['version'] as String,
      userName: (me['name'] as String?) ?? '',
      userEmail: (me['email'] as String?) ?? '',
    );
  }

  Future<Summary> summary(Query q) async => Summary.fromJson(await _obj('/metrics/summary', q.params));

  Future<Series> series(Query q, {String metric = 'downloads', String group = 'platform'}) async =>
      Series.fromJson(await _obj('/metrics/series', {...q.params, 'metric': metric, 'group': group, 'bucket': q.bucket}));

  Future<Countries> countries(Query q, {int limit = 6}) async =>
      Countries.fromJson(await _obj('/metrics/countries', {...q.params, 'limit': '$limit'}));

  Future<List<ProductRow>> products(Query q) async =>
      rowsOf(await getJson('/products', q.params)).map(ProductRow.fromJson).toList();

  Future<List<Review>> reviews(Query q, {List<int> ratings = const [], int perPage = 50}) async {
    final j = await getJson('/reviews', {
      ...q.params,
      if (ratings.isNotEmpty) 'rating': ratings.join(','),
      'per_page': '$perPage',
    });
    return rowsOf(j).map(Review.fromJson).toList();
  }

  Future<SyncStatus> syncStatus() async => SyncStatus.fromJson(await _obj('/sync/status'));

  Future<List<SyncRun>> syncRuns({int limit = 20}) async =>
      rowsOf(await getJson('/sync/runs', {'page': '1'})).map(SyncRun.fromJson).take(limit).toList();

  void close() => _http.close();
}

/// Period + platform scope shared by every screen.
class Query {
  const Query({required this.days, this.platform, this.productId});
  final int days;
  final String? platform;
  final int? productId;

  /// The server's data ends yesterday (stores publish with a delay).
  ({String from, String to}) get range {
    final now = DateTime.now().toUtc();
    final to = DateTime.utc(now.year, now.month, now.day).subtract(const Duration(days: 1));
    final from = to.subtract(Duration(days: days - 1));
    return (from: _ymd(from), to: _ymd(to));
  }

  String get bucket => days <= 31 ? 'day' : (days <= 120 ? 'week' : 'month');

  Map<String, String> get params => {
        'from': range.from,
        'to': range.to,
        'platform': ?platform,
        if (productId != null) 'product_id': '$productId',
      };

  Query copyWith({int? days, String? platform, bool clearPlatform = false, int? productId}) => Query(
        days: days ?? this.days,
        platform: clearPlatform ? null : (platform ?? this.platform),
        productId: productId ?? this.productId,
      );

  @override
  bool operator ==(Object other) =>
      other is Query && other.days == days && other.platform == platform && other.productId == productId;
  @override
  int get hashCode => Object.hash(days, platform, productId);

  static String _ymd(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}

abstract class ResponseCache {
  ({String body, DateTime at})? get(String key);
  void put(String key, String body);
}
