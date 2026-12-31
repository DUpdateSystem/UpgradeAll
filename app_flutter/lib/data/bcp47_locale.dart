/// BCP 47 language-tag validation, canonicalization, and fallback lookup for
/// localized text maps returned by Lua `on_error(err, ctx)` remediations.
///
/// Mirrors `getter_core::locale` so the client resolves
/// `{"en-US": ..., "zh-Hans": ..., "zh-Hant": ...}` maps exactly like getter.
library;

import 'dart:ui' show Locale;

/// A parsed BCP 47 language tag.
class LanguageTag {
  LanguageTag({
    required this.language,
    List<String>? extlangs,
    this.script,
    this.region,
    List<String>? variants,
    List<String>? tail,
  }) : extlangs = extlangs ?? <String>[],
       variants = variants ?? <String>[],
       tail = tail ?? <String>[];

  final String language;
  final List<String> extlangs;
  String? script;
  String? region;
  final List<String> variants;
  final List<String> tail;

  LanguageTag copy() => LanguageTag(
    language: language,
    extlangs: List<String>.of(extlangs),
    script: script,
    region: region,
    variants: List<String>.of(variants),
    tail: List<String>.of(tail),
  );

  /// Canonical string form, e.g. `zh-Hant-TW`, `pt-BR`, `en-US`.
  String canonical() {
    final parts = <String>[language, ...extlangs];
    if (script != null) parts.add(script!);
    if (region != null) parts.add(region!);
    parts
      ..addAll(variants)
      ..addAll(tail);
    return parts.join('-');
  }

  /// Script used for matching. Bare `zh` (and `zh` with an unknown region) is
  /// treated as Simplified Chinese (`Hans`).
  String? effectiveScript() {
    if (script != null) return script;
    return language == 'zh' ? 'Hans' : null;
  }
}

final RegExp _alpha = RegExp(r'^[A-Za-z]+$');
final RegExp _alnum = RegExp(r'^[A-Za-z0-9]+$');
final RegExp _digits3 = RegExp(r'^[0-9]{3}$');

bool _isVariant(String s) {
  if (!_alnum.hasMatch(s)) return false;
  final len = s.length;
  if (len >= 5 && len <= 8) return true;
  return len == 4 && RegExp(r'^[0-9]').hasMatch(s);
}

String _mapLegacyLanguage(String language) {
  switch (language) {
    case 'in':
      return 'id';
    case 'iw':
      return 'he';
    case 'ji':
      return 'yi';
  }
  return language;
}

String? _inferredChineseScript(String region) {
  switch (region) {
    case 'CN':
    case 'SG':
    case 'MY':
      return 'Hans';
    case 'TW':
    case 'HK':
    case 'MO':
      return 'Hant';
  }
  return null;
}

String _titleCase(String s) =>
    s.substring(0, 1).toUpperCase() + s.substring(1).toLowerCase();

/// Parses and canonicalizes a BCP 47 language tag.
///
/// Accepts `_` as a separator (`pt_BR`), ignores case, maps legacy `in` to
/// `id`, and infers the script for Chinese regional tags (`zh-CN` becomes
/// `zh-Hans-CN`, `zh-TW` becomes `zh-Hant-TW`). Returns `null` for empty or
/// malformed tags.
LanguageTag? parseLanguageTag(String tag) {
  final trimmed = tag.trim();
  if (trimmed.isEmpty) return null;
  final parts = trimmed.replaceAll('_', '-').split('-');
  if (parts.any((p) => p.isEmpty)) return null;

  final language = parts[0];
  if (!_alpha.hasMatch(language) ||
      language.length < 2 ||
      language.length > 8 ||
      language.length == 4) {
    return null;
  }
  final parsed = LanguageTag(
    language: _mapLegacyLanguage(language.toLowerCase()),
  );

  var index = 1;
  while (index < parts.length &&
      parsed.language.length <= 3 &&
      parsed.extlangs.length < 3 &&
      parts[index].length == 3 &&
      _alpha.hasMatch(parts[index])) {
    parsed.extlangs.add(parts[index].toLowerCase());
    index++;
  }
  if (index < parts.length &&
      parts[index].length == 4 &&
      _alpha.hasMatch(parts[index])) {
    parsed.script = _titleCase(parts[index]);
    index++;
  }
  if (index < parts.length &&
      ((parts[index].length == 2 && _alpha.hasMatch(parts[index])) ||
          _digits3.hasMatch(parts[index]))) {
    parsed.region = parts[index].toUpperCase();
    index++;
  }
  while (index < parts.length && _isVariant(parts[index])) {
    final variant = parts[index].toLowerCase();
    if (parsed.variants.contains(variant)) return null;
    parsed.variants.add(variant);
    index++;
  }
  while (index < parts.length) {
    final part = parts[index];
    if (part.length == 1 &&
        _alnum.hasMatch(part) &&
        part.toLowerCase() != 'x') {
      parsed.tail.add(part.toLowerCase());
      index++;
      final start = index;
      while (index < parts.length &&
          parts[index].length >= 2 &&
          parts[index].length <= 8 &&
          _alnum.hasMatch(parts[index])) {
        parsed.tail.add(parts[index].toLowerCase());
        index++;
      }
      if (index == start) return null;
    } else if (part.toLowerCase() == 'x') {
      parsed.tail.add('x');
      index++;
      final start = index;
      while (index < parts.length &&
          parts[index].isNotEmpty &&
          parts[index].length <= 8 &&
          _alnum.hasMatch(parts[index])) {
        parsed.tail.add(parts[index].toLowerCase());
        index++;
      }
      if (index == start) return null;
      break;
    } else {
      return null;
    }
  }
  if (index != parts.length) return null;

  if (parsed.language == 'zh' &&
      parsed.script == null &&
      parsed.region != null) {
    parsed.script = _inferredChineseScript(parsed.region!);
  }
  return parsed;
}

/// Canonical BCP 47 form of [tag], or `null` if malformed.
String? canonicalizeLanguageTag(String tag) =>
    parseLanguageTag(tag)?.canonical();

/// Full BCP 47 tag for a Flutter [locale] (e.g. `zh-Hans`, `zh-Hant`,
/// `pt-BR`, `en-US`), canonicalized. Returns `null` when [locale] is null.
String? localeToBcp47(Locale? locale) {
  if (locale == null) return null;
  final tag = locale.toLanguageTag();
  return canonicalizeLanguageTag(tag) ?? tag;
}

String? _findExact(
  List<MapEntry<LanguageTag, String>> parsed,
  String canonical,
) {
  for (final entry in parsed) {
    if (entry.key.canonical() == canonical) return entry.value;
  }
  return null;
}

/// Resolves the best matching value of a locale-keyed [entries] map for the
/// requested [localeTag] using BCP 47 fallback matching:
///
/// 1. exact canonical match;
/// 2. progressive subtag stripping (`zh-Hans-CN` -> `zh-Hans`; bare `zh`
///    counts as `zh-Hans`);
/// 3. same-language fallback (same script for Chinese, so `zh-Hant` does not
///    pick `zh-Hans` while English exists);
/// 4. `en-US` -> `en` -> any `en-*`;
/// 5. first available entry in canonical-key order.
String? resolveLocalized(Map<String, String> entries, String? localeTag) {
  final all = <MapEntry<String, String>>[];
  entries.forEach((k, v) {
    final value = v.trim();
    if (value.isNotEmpty) all.add(MapEntry(k, value));
  });
  if (all.isEmpty) return null;
  final parsed = <MapEntry<LanguageTag, String>>[];
  for (final entry in all) {
    final tag = parseLanguageTag(entry.key);
    if (tag != null) parsed.add(MapEntry(tag, entry.value));
  }

  final requested = localeTag == null ? null : parseLanguageTag(localeTag);
  if (requested != null) {
    final found = _lookupRequested(parsed, requested);
    if (found != null) return found;
  }
  final english = _lookupEnglish(parsed);
  if (english != null) return english;

  final sorted = List<MapEntry<String, String>>.of(all)
    ..sort(
      (a, b) => (canonicalizeLanguageTag(a.key) ?? a.key).compareTo(
        canonicalizeLanguageTag(b.key) ?? b.key,
      ),
    );
  return sorted.first.value;
}

String? _lookupRequested(
  List<MapEntry<LanguageTag, String>> parsed,
  LanguageTag requested,
) {
  final exact = _findExact(parsed, requested.canonical());
  if (exact != null) return exact;

  final stripped = requested.copy();
  while (true) {
    if (stripped.tail.isNotEmpty) {
      stripped.tail.clear();
    } else if (stripped.variants.isNotEmpty) {
      stripped.variants.removeLast();
    } else if (stripped.region != null) {
      stripped.region = null;
    } else if (stripped.script != null) {
      stripped.script = null;
    } else if (stripped.extlangs.isNotEmpty) {
      stripped.extlangs.removeLast();
    } else {
      break;
    }
    final candidate = stripped.canonical();
    if (candidate == requested.language && requested.language == 'zh') {
      if (requested.effectiveScript() == 'Hans') {
        final hans = _findExact(parsed, 'zh-Hans') ?? _findExact(parsed, 'zh');
        if (hans != null) return hans;
      }
      continue;
    }
    final found = _findExact(parsed, candidate);
    if (found != null) return found;
  }

  final same =
      parsed
          .where((e) => e.key.language == requested.language)
          .where(
            (e) =>
                requested.language != 'zh' ||
                e.key.effectiveScript() == requested.effectiveScript(),
          )
          .toList()
        ..sort((a, b) => a.key.canonical().compareTo(b.key.canonical()));
  if (same.isNotEmpty) return same.first.value;
  return null;
}

String? _lookupEnglish(List<MapEntry<LanguageTag, String>> parsed) {
  final us = _findExact(parsed, 'en-US');
  if (us != null) return us;
  final en = _findExact(parsed, 'en');
  if (en != null) return en;
  final english = parsed.where((e) => e.key.language == 'en').toList()
    ..sort((a, b) => a.key.canonical().compareTo(b.key.canonical()));
  return english.isEmpty ? null : english.first.value;
}
