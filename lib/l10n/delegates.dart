import 'package:cupertino_ui/cupertino_ui.dart' as cupertino;
import 'package:flutter_localizations/flutter_localizations.dart' show GlobalWidgetsLocalizations;
import 'package:material_ui/material_ui.dart' as material;

import 'app_localizations.dart';

/// Since Flutter 3.47 Material and Cupertino live in their own packages, and
/// the localization delegates gen-l10n still emits come from the deprecated
/// flutter_localizations copies, which the new MaterialLocalizations type does
/// not accept (a Russian TextField threw "No MaterialLocalizations found").
/// Use this list everywhere instead of `L10n.localizationsDelegates`.
const appLocalizationsDelegates = <material.LocalizationsDelegate<dynamic>>[
  L10n.delegate,
  material.GlobalMaterialLocalizations.delegate,
  cupertino.GlobalCupertinoLocalizations.delegate,
  GlobalWidgetsLocalizations.delegate,
];
