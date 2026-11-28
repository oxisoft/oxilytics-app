import 'package:flutter_test/flutter_test.dart';
import 'package:oxilytics/core/pairing.dart';

void main() {
  group('parsePairLink', () {
    test('reads the link the web UI shows', () {
      final p = parsePairLink('oxilytics://pair?server=https%3A%2F%2Fanalytics.example.com&token=oxl_abc123');
      expect(p, isNotNull);
      expect(p!.server, 'https://analytics.example.com');
      expect(p.token, 'oxl_abc123');
    });
    test('keeps a sub-path and drops a trailing slash', () {
      final p = parsePairLink('oxilytics://pair?server=https%3A%2F%2Fexample.com%2Fstats%2F&token=t');
      expect(p!.server, 'https://example.com/stats');
    });
    test('tolerates surrounding whitespace from a paste', () {
      expect(parsePairLink('  oxilytics://pair?server=https://a.io&token=t \n'), isNotNull);
    });
    test('rejects anything that is not a pairing link', () {
      for (final bad in [
        null,
        '',
        'https://analytics.example.com',
        'oxilytics://other?server=https://a.io&token=t',
        'oxilytics://pair?server=https://a.io',
        'oxilytics://pair?token=t',
        'oxilytics://pair?server=ftp://a.io&token=t',
        'WIFI:S:home;T:WPA;P:secret;;',
      ]) {
        expect(parsePairLink(bad), isNull, reason: '$bad');
      }
    });
  });

  group('serverTooOld', () {
    test('compares releases numerically', () {
      expect(serverTooOld('1.0.16'), isTrue);
      expect(serverTooOld('v1.0.9'), isTrue);
      expect(serverTooOld('0.9.99'), isTrue);
      expect(serverTooOld('1.0.17'), isFalse);
      expect(serverTooOld('1.0.100'), isFalse);
      expect(serverTooOld('1.1.0'), isFalse);
      expect(serverTooOld('2.0.0-rc1'), isFalse);
    });
    test('lets development builds through', () {
      expect(serverTooOld('dev'), isFalse);
      expect(serverTooOld('abc1234'), isFalse);
    });
  });
}
