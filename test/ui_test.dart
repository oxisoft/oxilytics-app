import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oxilytics/core/state.dart';
import 'package:oxilytics/l10n/app_localizations.dart';
import 'package:oxilytics/l10n/delegates.dart';
import 'package:oxilytics/screens/connect_screen.dart';
import 'package:oxilytics/theme/app_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('every English string has a Russian translation', () {
    Map<String, dynamic> keys(String f) => (jsonDecode(File(f).readAsStringSync()) as Map<String, dynamic>)..removeWhere((k, _) => k.startsWith('@'));
    final en = keys('lib/l10n/app_en.arb').keys.toSet();
    final ru = keys('lib/l10n/app_ru.arb').keys.toSet();
    expect(en.difference(ru), isEmpty);
    expect(ru.difference(en), isEmpty);
  });

  for (final (locale, title) in const [('en', 'Connect your server'), ('ru', 'Подключите свой сервер')]) {
    for (final b in Brightness.values) {
      testWidgets('connect screen renders in $locale / ${b.name}', (t) async {
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        await t.pumpWidget(ProviderScope(
          overrides: [prefsProvider.overrideWithValue(prefs)],
          child: MaterialApp(
            theme: buildTheme(b),
            locale: Locale(locale),
            supportedLocales: L10n.supportedLocales,
            localizationsDelegates: appLocalizationsDelegates,
            home: const ConnectScreen(),
          ),
        ));
        await t.pump();
        expect(find.text(title), findsOneWidget);
        expect(t.takeException(), isNull);
      });
    }
  }
}
