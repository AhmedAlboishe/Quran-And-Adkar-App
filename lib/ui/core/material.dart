/// المدخل الوحيد لمكتبة Material في التطبيق.
///
/// انتقلت Material إلى حزمة `material_ui`، لكن get و quran_library ما زالتا
/// على النسخة المدمجة في Flutter، وخلط النسختين يكسر السمة والتنقل.
/// عند انتقالهما يكفي تغيير هذا السطر.
library;

import 'package:flutter/widgets.dart' show LocalizationsDelegate;
import 'package:flutter_localizations/flutter_localizations.dart';

// ignore: deprecated_member_use
export 'package:flutter/material.dart';

const List<LocalizationsDelegate<Object?>> materialLocalizations =
    // ignore: deprecated_member_use
    GlobalMaterialLocalizations.delegates;
