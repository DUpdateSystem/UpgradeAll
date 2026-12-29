import 'package:material_ui/material_ui.dart';

import '../app/app_keys.dart';
import '../data/proposed_getter_api.dart';
import '../l10n/gen/app_localizations.dart';
import 'page_layout.dart';
import 'window_size.dart';

/// Centered empty / error / loading state following M3 guidance:
/// icon, headline, supporting text, optional action.
class StateView extends StatelessWidget {
  const StateView({
    super.key,
    required this.icon,
    required this.title,
    this.body,
    this.action,
    this.textKey,
  });

  const StateView.loading({super.key, this.textKey})
    : icon = null,
      title = null,
      body = null,
      action = null;

  final IconData? icon;
  final String? title;
  final String? body;
  final Widget? action;
  final Key? textKey;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (icon == null) {
      return Center(
        child: Semantics(
          label: AppLocalizations.of(context).loading,
          child: const CircularProgressIndicator(),
        ),
      );
    }
    return Center(
      child: SingleChildScrollView(
        primary: false,
        padding: EdgeInsets.all(narrowWindow(context) ? 8 : 32),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(icon, size: 48, color: theme.colorScheme.onSurfaceVariant),
              const SizedBox(height: 16),
              Text(
                title!,
                key: textKey,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium,
              ),
              if (body != null) ...<Widget>[
                const SizedBox(height: 8),
                Text(
                  body!,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
              if (action != null) ...<Widget>[
                const SizedBox(height: 20),
                action!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Letter avatar used until getter exposes package icons.
class PackageAvatar extends StatelessWidget {
  const PackageAvatar({super.key, required this.name, this.size = 40});

  final String name;
  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final palette = <(Color, Color)>[
      (scheme.primaryContainer, scheme.onPrimaryContainer),
      (scheme.secondaryContainer, scheme.onSecondaryContainer),
      (scheme.tertiaryContainer, scheme.onTertiaryContainer),
    ];
    final (bg, fg) = palette[name.hashCode.abs() % palette.length];
    final letter = name.isEmpty ? '?' : name.characters.first.toUpperCase();
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(size * 0.3),
        ),
        child: Text(
          letter,
          style: TextStyle(
            color: fg,
            fontSize: size * 0.45,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

enum StatusTone { primary, tertiary, error, neutral }

class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.label,
    this.tone = StatusTone.neutral,
    this.icon,
  });

  final String label;
  final StatusTone tone;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (bg, fg) = switch (tone) {
      StatusTone.primary => (
        scheme.primaryContainer,
        scheme.onPrimaryContainer,
      ),
      StatusTone.tertiary => (
        scheme.tertiaryContainer,
        scheme.onTertiaryContainer,
      ),
      StatusTone.error => (scheme.errorContainer, scheme.onErrorContainer),
      StatusTone.neutral => (
        scheme.surfaceContainerHighest,
        scheme.onSurfaceVariant,
      ),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (icon != null) ...<Widget>[
            Icon(icon, size: 14, color: fg),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(
                context,
              ).textTheme.labelMedium?.copyWith(color: fg),
            ),
          ),
        ],
      ),
    );
  }
}

/// Small outlined tag for a platform (android / cli / pc ...).
class PlatformTag extends StatelessWidget {
  const PlatformTag({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
      decoration: BoxDecoration(
        border: Border.all(color: scheme.outlineVariant),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: scheme.onSurfaceVariant,
          fontFamily: 'monospace',
        ),
      ),
    );
  }
}

class SectionHeader extends StatelessWidget {
  const SectionHeader(this.title, {super.key, this.trailing, this.subtitle});

  final String title;
  final Widget? trailing;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final narrow = narrowWindow(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
      child: Flex(
        direction: narrow ? Axis.vertical : Axis.horizontal,
        crossAxisAlignment: narrow
            ? CrossAxisAlignment.start
            : CrossAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Flexible(
            flex: narrow ? 0 : 1,
            fit: FlexFit.tight,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Semantics(
                  header: true,
                  child: Text(
                    title,
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

/// Dashed divider with a centered device/host display name:
/// `┄┄┄┄  xz-desktop  ┄┄┄┄`.
class DeviceDivider extends StatelessWidget {
  const DeviceDivider({super.key, required this.device});

  final DeviceSummary device;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context);
    final name = device.displayName.isEmpty
        ? l10n.localDevice
        : device.displayName;
    final label = device.local ? '$name · ${l10n.localDevice}' : name;
    final offline = device.connection == DeviceConnectionState.offline;
    return Semantics(
      header: true,
      label: label,
      excludeSemantics: true,
      child: Padding(
        key: AppKeys.deviceDivider(device.id),
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
        child: Row(
          children: <Widget>[
            Expanded(child: _DashedLine(color: scheme.outlineVariant)),
            Flexible(
              flex: 8,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(
                      device.local
                          ? Icons.smartphone
                          : offline
                          ? Icons.cloud_off_outlined
                          : Icons.devices_outlined,
                      size: 16,
                      color: scheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        label,
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(child: _DashedLine(color: scheme.outlineVariant)),
          ],
        ),
      ),
    );
  }
}

class _DashedLine extends StatelessWidget {
  const _DashedLine({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: const Size(double.infinity, 2),
      painter: _DashedLinePainter(color),
    );
  }
}

class _DashedLinePainter extends CustomPainter {
  _DashedLinePainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;
    const dash = 6.0;
    const gap = 5.0;
    var x = 0.0;
    while (x < size.width) {
      final end = (x + dash).clamp(0.0, size.width);
      canvas.drawLine(Offset(x, 1), Offset(end, 1), paint);
      x += dash + gap;
    }
  }

  @override
  bool shouldRepaint(_DashedLinePainter oldDelegate) =>
      oldDelegate.color != color;
}

/// Corner radius of cards and grouped rows (matches the card theme).
const double kGroupRadius = 16;

/// Inset rounded group of related rows, separated by hairlines
/// (Material grouped list / Apple HIG inset grouped list).
class GroupedCard extends StatelessWidget {
  const GroupedCard({
    super.key,
    required this.children,
    this.dividerIndent = 56,
  });

  final List<Widget> children;

  /// Start of the hairlines; 56 lines them up with text after a row icon.
  final double dividerIndent;

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) return const SizedBox.shrink();
    final narrow = narrowWindow(context);
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: narrow ? 4 : 16),
      child: Card(
        clipBehavior: Clip.antiAlias,
        margin: EdgeInsets.zero,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            for (final (i, child) in children.indexed) ...<Widget>[
              if (i > 0)
                Divider(height: 1, indent: narrow ? 16 : dividerIndent),
              child,
            ],
          ],
        ),
      ),
    );
  }
}

/// One row of a [GroupedCard]-style group, for lists long enough to need lazy
/// building.
class GroupedListItem extends StatelessWidget {
  const GroupedListItem({
    super.key,
    required this.first,
    required this.last,
    required this.child,
    this.dividerIndent = 56,
  });

  final bool first;
  final bool last;
  final Widget child;
  final double dividerIndent;

  @override
  Widget build(BuildContext context) {
    final narrow = narrowWindow(context);
    const radius = Radius.circular(kGroupRadius);
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: narrow ? 4 : 16),
      child: Material(
        color: Theme.of(context).cardTheme.color,
        clipBehavior: Clip.antiAlias,
        borderRadius: BorderRadius.vertical(
          top: first ? radius : Radius.zero,
          bottom: last ? radius : Radius.zero,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            if (!first) Divider(height: 1, indent: narrow ? 16 : dividerIndent),
            child,
          ],
        ),
      ),
    );
  }
}

/// Colored message card for something the user should know or act on.
///
/// [action] sits below the text on its own line so long labels never squeeze
/// the message.
class NoticeCard extends StatelessWidget {
  const NoticeCard({
    super.key,
    required this.icon,
    required this.title,
    this.body,
    this.action,
    this.onTap,
    this.tone = StatusTone.neutral,
  });

  final IconData icon;
  final String title;
  final String? body;
  final Widget? action;
  final VoidCallback? onTap;
  final StatusTone tone;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final (background, foreground) = switch (tone) {
      StatusTone.primary => (
        scheme.primaryContainer,
        scheme.onPrimaryContainer,
      ),
      StatusTone.tertiary => (
        scheme.tertiaryContainer,
        scheme.onTertiaryContainer,
      ),
      StatusTone.error => (scheme.errorContainer, scheme.onErrorContainer),
      StatusTone.neutral => (scheme.surfaceContainerLow, scheme.onSurface),
    };
    final narrow = narrowWindow(context);
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: narrow ? 4 : 16),
      child: Card(
        margin: EdgeInsets.zero,
        color: background,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.all(narrow ? 12 : 16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                if (!narrow) ...<Widget>[
                  Icon(icon, color: foreground),
                  const SizedBox(width: 16),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        title,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: foreground,
                        ),
                      ),
                      if (body != null) ...<Widget>[
                        const SizedBox(height: 4),
                        Text(
                          body!,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: foreground,
                          ),
                        ),
                      ],
                      if (action != null) ...<Widget>[
                        const SizedBox(height: 12),
                        action!,
                      ],
                    ],
                  ),
                ),
                if (onTap != null && action == null && !narrow) ...<Widget>[
                  const SizedBox(width: 8),
                  Icon(Icons.chevron_right, color: foreground),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Keeps single-pane content at a readable measure on wide windows
/// (M3 layout: body region with margins on expanded+ widths). Pages with a
/// [PageAppBar] must use the same width so the title lines up.
class ReadableWidth extends StatelessWidget {
  const ReadableWidth({
    super.key,
    required this.child,
    this.maxWidth = kPageContentWidth,
  });

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}

/// Title style for top-level destinations (Updates / Library / Tasks /
/// Sources).
///
/// Material Design 3 gives a medium top app bar a headlineMedium (28sp)
/// title, which is what the Updates page uses on phones. Every other top-level
/// bar is a single row whose default titleLarge (22sp) looked smaller than the
/// Updates title, so they share this style to keep one clear hierarchy: page title (28sp) > card / list item titles
/// (titleMedium, 16sp) > section headers (titleSmall, 14sp).
TextStyle? topLevelTitleTextStyle(BuildContext context) {
  final theme = Theme.of(context);
  return theme.textTheme.headlineMedium?.copyWith(
    color: theme.colorScheme.onSurface,
  );
}
