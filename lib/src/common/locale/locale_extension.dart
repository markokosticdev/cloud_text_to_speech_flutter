import 'dart:ui';

import 'package:locale_names/locale_names.dart';

export 'package:locale_names/locale_names.dart';

extension DisplayNamesExt on Locale {
  String? get defaultDisplayScript {
    if (scriptCode != null) {
      final lookup = _getLookupExt();
      final scriptCode = this.scriptCode;
      return lookup[scriptCode];
    }
    return "";
  }

  String? get nativeDisplayScript {
    if (scriptCode != null) {
      final lookup = _getLookupExt(locale: this);
      final scriptCode = this.scriptCode;
      return lookup[scriptCode];
    }
    return "";
  }

  String? displayScriptIn(Locale locale) {
    if (scriptCode != null) {
      final lookup = _getLookupExt(locale: locale);
      final scriptCode = this.scriptCode;
      return lookup[scriptCode];
    }
    return "";
  }

  Map<String, String> _getLookupExt({Locale? locale}) {
    if (locale == null) {
      return _asStringMap(DisplayNames.tables['en']);
    }
    return _loadExt(locale.toString());
  }

  Map<String, String> _loadExt(String name) {
    final parts = name.split('_');
    final parent = parts.length > 1
        ? _loadExt(parts.sublist(0, parts.length - 1).join('_'))
        : _asStringMap(DisplayNames.tables['en']);
    final data = DisplayNames.tables[name];
    if (data != null) {
      parent.addAll(_asStringMap(data));
    }
    return parent;
  }

  Map<String, String> _asStringMap(Object? value) {
    if (value is Map<String, String>) return Map<String, String>.from(value);
    if (value is Map) return Map<String, String>.from(value);
    throw StateError('Locale display names are not a string map.');
  }
}
