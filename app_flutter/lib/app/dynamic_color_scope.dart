import 'package:dynamic_color/dynamic_color.dart';
import 'package:material_ui/material_ui.dart';

/// Resolves platform dynamic color (Android 12+ wallpaper palette, or the
/// desktop accent color) and hands light/dark schemes to [builder].
///
/// Unlike `DynamicColorBuilder`, any platform failure (including missing
/// plugins in tests / web) silently falls back to the seed scheme.
class DynamicColorScope extends StatefulWidget {
  const DynamicColorScope({super.key, required this.builder});

  final Widget Function(
    BuildContext context,
    ColorScheme? light,
    ColorScheme? dark,
  )
  builder;

  @override
  State<DynamicColorScope> createState() => _DynamicColorScopeState();
}

class _DynamicColorScopeState extends State<DynamicColorScope> {
  ColorScheme? _light;
  ColorScheme? _dark;

  @override
  void initState() {
    super.initState();
    _resolve();
  }

  Future<void> _resolve() async {
    try {
      final palette = await DynamicColorPlugin.getCorePalette();
      if (!mounted) return;
      if (palette != null) {
        setState(() {
          _light = palette.toColorScheme();
          _dark = palette.toColorScheme(brightness: Brightness.dark);
        });
        return;
      }
    } catch (_) {
      // Unsupported platform / plugin unavailable.
    }
    try {
      final accent = await DynamicColorPlugin.getAccentColor();
      if (!mounted || accent == null) return;
      setState(() {
        _light = ColorScheme.fromSeed(seedColor: accent);
        _dark = ColorScheme.fromSeed(
          seedColor: accent,
          brightness: Brightness.dark,
        );
      });
    } catch (_) {
      // Fall back to the seed scheme.
    }
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _light, _dark);
}
