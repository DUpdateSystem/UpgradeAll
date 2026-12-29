part of 'updates_page.dart';

/// One package row on the Updates page.
class UpdateRow extends StatelessWidget {
  const UpdateRow({
    super.key,
    required this.app,
    required this.eligibility,
    required this.selection,
    required this.task,
    this.speed,
    required this.platformTag,
    this.onAuthorize,
  });

  final AppSummary app;
  final UpdateEligibility eligibility;
  final UpdateSelectionController selection;
  final RuntimeTaskSnapshot? task;
  final DownloadSpeedSample? speed;
  final String platformTag;

  /// Opens the explicit permission confirmation for missing permission ids.
  final Future<void> Function(List<PendingGrant> lines)? onAuthorize;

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
    } else if (appProblemDiagnostics(app).isNotEmpty) {
      final diagnostic = appProblemDiagnostics(app).first;
      final permissionText = diagnosticDisplayMessage(diagnostic, l10n);
      subtitle = permissionText != diagnostic.message
          ? permissionText
          : appDiagnosticText(
              l10n,
              code: diagnostic.code,
              message: diagnostic.message,
            );
    } else if (isAppNotCheckedYet(app)) {
      subtitle = app.updateStatus == 'not_installed'
          ? <String>[
              appSummaryLine(app, l10n),
              l10n.diagNotCheckedYet,
            ].join(' • ')
          : l10n.diagNotCheckedYet;
    } else {
      subtitle = appSummaryLine(app, l10n);
    }

    final localPhase = selection.localPhase[app.id];
    final showProgress =
        selection.autoSelected.contains(app.id) || localPhase != null;
    final activeTask = task != null && !isTaskFinished(task!.status)
        ? task
        : null;
    final normalized = normalizeTaskProgress(activeTask?.progress);
    final visualPhase = (activeTask != null || showProgress)
        ? resolveTaskVisualPhase(
            activeTask,
            checkingLocally:
                localPhase == LocalUpdatePhase.checking ||
                localPhase == LocalUpdatePhase.queued,
            failedLocally: localPhase == LocalUpdatePhase.error,
          )
        : null;
    final showAvatarRing =
        visualPhase != null && isTaskVisualPhaseActive(visualPhase);

    final transferSubtitle = _activeTransferLine(
      l10n: l10n,
      visualPhase: visualPhase,
      normalized: normalized,
      speed: speed,
    );

    final Widget? leading;
    if (checkbox == null) {
      leading = PlayStoreAvatarProgress(
        size: 40,
        phase: showAvatarRing ? visualPhase : null,
        progress: normalized?.fraction,
        child: PackageAvatar(name: app.name, size: 40),
      );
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

    final missingPermissions = permissionRequiredIdsOfApp(app);
    final authorize = onAuthorize;
    final showAuthorize =
        missingPermissions != null && authorize != null && pin == null;
    if (showAuthorize) {
      subtitle = permissionRequiredRowText(missingPermissions, l10n);
    }

    final narrow = narrowWindow(context);
    final trailing = _trailing(context, l10n, scheme);
    return ListTile(
      key: AppKeys.updateRow(app.id),
      contentPadding: EdgeInsets.symmetric(
        horizontal: narrow ? 8 : 16,
        vertical: 2,
      ),
      leading: narrow ? null : leading,
      title: Wrap(
        spacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: <Widget>[
          if (narrow) leading,
          Text(app.name, overflow: TextOverflow.ellipsis),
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
          if (transferSubtitle != null)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                transferSubtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: scheme.primary,
                  fontFeatures: const <FontFeature>[
                    FontFeature.tabularFigures(),
                  ],
                ),
              ),
            ),
          if (showAuthorize)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: AuthorizePermissionButton(
                key: AppKeys.authorizePermission(app.id),
                onPressed: () => authorize(
                  pendingGrantsForPermissionIds(
                    missingPermissions,
                    sectionId: app.id,
                    sectionTitle: app.name,
                  ),
                ),
              ),
            ),
          if (eligibility.needsPermissions && eligibility.updatable)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: StatusBadge(
                icon: Icons.shield_outlined,
                label: eligibility.permissionLabels.isEmpty
                    ? l10n.freeNetworkPermission
                    : l10n.permissionNew(
                        eligibility.permissionLabels
                            .map((id) => permissionDisplayName(id, l10n))
                            .join(', '),
                      ),
                tone: StatusTone.tertiary,
              ),
            ),
          if (narrow) ?trailing,
        ],
      ),
      trailing: narrow ? null : trailing,
      onTap: manualMode
          ? (canToggle ? () => selection.toggle(app.id) : null)
          : () => PackageDetailPage.open(context, app),
      onLongPress: manualMode || !eligibility.selectable
          ? null
          : () => selection.enterManual(initial: app.id),
    );
  }

  String? _activeTransferLine({
    required AppLocalizations l10n,
    required TaskVisualPhase? visualPhase,
    required NormalizedTaskProgress? normalized,
    required DownloadSpeedSample? speed,
  }) {
    if (visualPhase == null || !isTaskVisualPhaseActive(visualPhase)) {
      return null;
    }
    if (visualPhase == TaskVisualPhase.downloading) {
      final metrics = formatTransferMetrics(
        normalized: normalized,
        l10n: l10n,
        bytesPerSecond: speed?.bytesPerSecond,
        eta: speed?.eta,
      );
      if (metrics != null) {
        if (speed?.isStalled == true) {
          return '$metrics • ${l10n.speedStalled}';
        }
        return metrics;
      }
      if (speed?.isStalled == true) return l10n.speedStalled;
      return l10n.downloading;
    }
    return taskVisualPhaseLabel(visualPhase, l10n);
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
        speed: speed,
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
      fillColor: auto ? WidgetStatePropertyAll<Color>(scheme.outline) : null,
      checkColor: auto ? scheme.surface : null,
      side: auto ? BorderSide(color: scheme.outline, width: 2) : null,
    );
    return Semantics(
      label: label,
      child: SizedBox.square(dimension: 48, child: Center(child: box)),
    );
  }
}

/// Right-hand side of a row while an update runs: preparing ring → determinate
/// progress + explicit percentage (& speed when known) → done / failed.
class _RowProgress extends StatelessWidget {
  const _RowProgress({
    super.key,
    required this.localPhase,
    required this.task,
    this.speed,
  });

  final LocalUpdatePhase? localPhase;
  final RuntimeTaskSnapshot? task;
  final DownloadSpeedSample? speed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final textStyle = theme.textTheme.labelMedium?.copyWith(
      color: scheme.onSurfaceVariant,
      fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
    );

    Widget spinner([double? value]) => SizedBox.square(
      dimension: 28,
      child: CircularProgressIndicator(
        strokeWidth: 3,
        strokeCap: StrokeCap.round,
        value: value,
      ),
    );

    Widget text(String label, {Color? color}) => Text(
      label,
      style: textStyle?.copyWith(color: color),
      textAlign: TextAlign.end,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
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
        _ => Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 72),
              child: text(l10n.preparing),
            ),
            const SizedBox(width: 8),
            spinner(),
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

    final normalized = normalizeTaskProgress(t.progress);
    final fraction = normalized?.fraction;
    final percent = normalized?.percent;
    final visualPhase = resolveTaskVisualPhase(t);
    final bps = speed?.bytesPerSecond;
    final speedLabel = (bps != null && bps.isFinite && bps > 0)
        ? formatSpeed(bps)
        : null;

    // Active task. The ring stays a fixed 28×28 CircularProgressIndicator so
    // layout never jumps when transitioning from indeterminate preparing to
    // determinate downloading. Exact % sits to its left; real measured speed
    // appears below % when byte/bit progress provides throughput.
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 44, maxWidth: 80),
          child: percent == null
              ? text(taskVisualPhaseLabel(visualPhase, l10n))
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: <Widget>[
                    Text(
                      l10n.percent(percent),
                      textAlign: TextAlign.end,
                      style: textStyle?.copyWith(
                        color: scheme.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (speedLabel != null)
                      Text(
                        speedLabel,
                        textAlign: TextAlign.end,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                          fontFeatures: const <FontFeature>[
                            FontFeature.tabularFigures(),
                          ],
                        ),
                      ),
                  ],
                ),
        ),
        const SizedBox(width: 8),
        SizedBox.square(
          dimension: 28,
          child: TweenAnimationBuilder<double>(
            tween: Tween<double>(end: fraction ?? 0),
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
            builder: (context, animated, _) => CircularProgressIndicator(
              strokeWidth: 3,
              strokeCap: StrokeCap.round,
              value: fraction == null ? null : animated,
            ),
          ),
        ),
      ],
    );
  }
}
