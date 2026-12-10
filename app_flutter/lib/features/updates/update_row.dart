part of 'updates_page.dart';

/// One package row on the Updates page.
class UpdateRow extends StatelessWidget {
  const UpdateRow({
    super.key,
    required this.app,
    required this.eligibility,
    required this.selection,
    required this.task,
    required this.platformTag,
  });

  final AppSummary app;
  final UpdateEligibility eligibility;
  final UpdateSelectionController selection;
  final RuntimeTaskSnapshot? task;
  final String platformTag;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final mode = selection.mode;
    final checkbox = selection.checkboxValue(app, eligibility);
    final autoChecked =
        mode == SelectionMode.updateAll &&
        selection.autoSelected.contains(app.id);
    final manualMode = mode == SelectionMode.manual;
    final canToggle = manualMode && eligibility.selectable;

    final pin = app.pinVersion;
    String subtitle;
    if (pin != null) {
      subtitle = '${appSummaryLine(app, l10n)} • ${l10n.pinnedTo(pin)}';
    } else if (app.diagnostics.isNotEmpty) {
      subtitle = app.diagnostics.first.message;
    } else {
      subtitle = appSummaryLine(app, l10n);
    }

    final Widget? leading;
    if (checkbox == null) {
      leading = PackageAvatar(name: app.name);
    } else {
      leading = _SelectionCheckbox(
        key: AppKeys.rowCheckbox(app.id),
        value: checkbox,
        auto: autoChecked,
        enabled: canToggle,
        label: autoChecked ? l10n.autoSelected : null,
        onChanged: canToggle ? () => selection.toggle(app.id) : null,
      );
    }

    return ListTile(
      key: AppKeys.updateRow(app.id),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      leading: leading,
      title: Row(
        children: <Widget>[
          Flexible(child: Text(app.name, overflow: TextOverflow.ellipsis)),
          const SizedBox(width: 8),
          PlatformTag(
            key: AppKeys.platformTag(app.id),
            label: platformTagLabel(platformTag, l10n),
          ),
        ],
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(subtitle, maxLines: 2, overflow: TextOverflow.ellipsis),
          if (eligibility.needsPermissions && eligibility.updatable)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: StatusBadge(
                icon: Icons.shield_outlined,
                label: eligibility.permissionLabels.isEmpty
                    ? l10n.freeNetworkPermission
                    : l10n.permissionNew(
                        eligibility.permissionLabels.join(', '),
                      ),
                tone: StatusTone.tertiary,
              ),
            ),
        ],
      ),
      trailing: _trailing(context, l10n, scheme),
      onTap: manualMode
          ? (canToggle ? () => selection.toggle(app.id) : null)
          : () => PackageDetailPage.open(context, app),
      onLongPress: manualMode || !eligibility.selectable
          ? null
          : () => selection.enterManual(initial: app.id),
    );
  }

  Widget? _trailing(
    BuildContext context,
    AppLocalizations l10n,
    ColorScheme scheme,
  ) {
    final running = selection.autoSelected.contains(app.id);
    if (running || selection.localPhase.containsKey(app.id)) {
      return _RowProgress(
        key: AppKeys.rowStatus(app.id),
        localPhase: selection.localPhase[app.id],
        task: task,
      );
    }
    if (app.updateStatus == 'available' && app.pinVersion == null) {
      return Text(
        displayVersion(app.latestVersion, l10n),
        style: Theme.of(
          context,
        ).textTheme.labelLarge?.copyWith(color: scheme.primary),
      );
    }
    if (app.pinVersion != null) return const Icon(Icons.push_pin_outlined);
    return null;
  }
}

/// Checkbox that renders the "auto-selected by Update all" state in a gray,
/// disabled-looking style while still checked.
class _SelectionCheckbox extends StatelessWidget {
  const _SelectionCheckbox({
    super.key,
    required this.value,
    required this.auto,
    required this.enabled,
    this.onChanged,
    this.label,
  });

  final bool value;
  final bool auto;
  final bool enabled;
  final VoidCallback? onChanged;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final box = Checkbox(
      value: value,
      onChanged: enabled ? (_) => onChanged?.call() : null,
      fillColor: auto
          ? WidgetStatePropertyAll<Color>(scheme.outline)
          : null,
      checkColor: auto ? scheme.surface : null,
      side: auto ? BorderSide(color: scheme.outline, width: 2) : null,
    );
    return Semantics(
      label: label,
      child: SizedBox.square(dimension: 40, child: Center(child: box)),
    );
  }
}

/// Right-hand side of a row while an update runs: spinner → progress /
/// percentage → done / failed. Task state comes from the runtime store.
class _RowProgress extends StatelessWidget {
  const _RowProgress({super.key, required this.localPhase, required this.task});

  final LocalUpdatePhase? localPhase;
  final RuntimeTaskSnapshot? task;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final textStyle = theme.textTheme.labelMedium?.copyWith(
      color: scheme.onSurfaceVariant,
    );

    Widget spinner([double? value]) => SizedBox.square(
      dimension: 20,
      child: CircularProgressIndicator(strokeWidth: 2.5, value: value),
    );

    Widget text(String label, {Color? color}) => Text(
      label,
      style: textStyle?.copyWith(color: color),
      textAlign: TextAlign.end,
    );

    final t = task;
    if (t == null) {
      return switch (localPhase) {
        LocalUpdatePhase.error => Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(Icons.error_outline, color: scheme.error, size: 20),
            const SizedBox(width: 6),
            text(l10n.failed, color: scheme.error),
          ],
        ),
        LocalUpdatePhase.queued => Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[spinner(), const SizedBox(width: 8), text(l10n.queued)],
        ),
        _ => Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            spinner(),
            const SizedBox(width: 8),
            text(l10n.checking),
          ],
        ),
      };
    }

    if (isTaskFinished(t.status)) {
      final failed = t.status == 'failed';
      final cancelled = t.status == 'cancelled' || t.status == 'canceled';
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(
            failed
                ? Icons.error_outline
                : cancelled
                ? Icons.cancel_outlined
                : Icons.check_circle,
            size: 20,
            color: failed ? scheme.error : scheme.primary,
          ),
          const SizedBox(width: 6),
          text(
            failed
                ? l10n.failed
                : cancelled
                ? l10n.cancelled
                : l10n.done,
            color: failed ? scheme.error : null,
          ),
        ],
      );
    }

    final progress = t.progress;
    final total = progress?.total;
    final fraction = progress != null && total != null && total > 0
        ? (progress.current / total).clamp(0.0, 1.0)
        : null;
    final phaseLabel = switch (t.phase.category) {
      'install' => l10n.installing,
      'download' => l10n.downloading,
      _ => t.status == 'waiting_user' ? l10n.waitingUser : l10n.queued,
    };
    final detail = fraction != null
        ? '${l10n.percent((fraction * 100).floor())} · $phaseLabel'
        : phaseLabel;
    return SizedBox(
      width: 132,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: <Widget>[
          Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              spinner(fraction),
              const SizedBox(width: 8),
              Flexible(child: text(detail)),
            ],
          ),
          if (fraction != null) ...<Widget>[
            const SizedBox(height: 4),
            LinearProgressIndicator(
              value: fraction,
              minHeight: 4,
              borderRadius: BorderRadius.circular(2),
            ),
          ],
        ],
      ),
    );
  }
}
