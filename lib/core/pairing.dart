/// Pairing links and the server version handshake.
///
/// The web UI (My profile -> API tokens -> Pair a device, server >= 1.0.17)
/// shows `oxilytics://pair?server=<url>&token=<token>` as a QR code and as a
/// copyable link. The app reads it from the camera, a deep link or the
/// clipboard; all three end up here.
library;

/// Oldest server whose API the app is tested against (contract tests ship
/// with it). Older servers get a clear "update your server" message.
const minServerVersion = '1.0.17';

typedef Pairing = ({String server, String token});

Pairing? parsePairLink(String? raw) {
  if (raw == null) return null;
  final uri = Uri.tryParse(raw.trim());
  if (uri == null || uri.scheme != 'oxilytics' || uri.host != 'pair') return null;
  final server = uri.queryParameters['server']?.trim() ?? '';
  final token = uri.queryParameters['token']?.trim() ?? '';
  final s = Uri.tryParse(server);
  if (token.isEmpty || s == null || s.host.isEmpty || !(s.scheme == 'https' || s.scheme == 'http')) return null;
  return (server: server.replaceAll(RegExp(r'/+$'), ''), token: token);
}

List<int>? _semver(String v) {
  final m = RegExp(r'^v?(\d+)\.(\d+)\.(\d+)').firstMatch(v.trim());
  if (m == null) return null;
  return [for (var i = 1; i <= 3; i++) int.parse(m.group(i)!)];
}

/// True when [version] is a release older than [minServerVersion]. Development
/// builds ("dev", a commit hash) are not releases and are let through.
bool serverTooOld(String version, [String min = minServerVersion]) {
  final v = _semver(version), m = _semver(min)!;
  if (v == null) return false;
  for (var i = 0; i < 3; i++) {
    if (v[i] != m[i]) return v[i] < m[i];
  }
  return false;
}
