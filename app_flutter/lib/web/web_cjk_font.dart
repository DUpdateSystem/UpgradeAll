import 'web_cjk_font_stub.dart'
    if (dart.library.js_interop) 'web_cjk_font_web.dart';

/// Regex matching CJK Unified Ideographs and common CJK punctuation.
final RegExp _cjkPattern = RegExp(
  r'[\u3000-\u303F\u3400-\u4DBF\u4E00-\u9FFF\uFF00-\uFFEF]',
);

/// Returns true when [text] contains any CJK character.
bool containsCjk(String text) => _cjkPattern.hasMatch(text);

/// Lazily loads the self-hosted web-only Noto Sans CJK SC Level-1 fallback font
/// (`fonts/NotoSansSC-L1.otf`) into Flutter's `FontLoader('NotoSansSC')`.
///
/// No-op on non-web platforms (Android/Linux use system CJK fonts) and
/// deduplicated so the font is fetched at most once per page load.
Future<void> ensureWebCjkFontLoaded() => ensureWebCjkFontLoadedImpl();
