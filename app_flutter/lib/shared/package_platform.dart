/// Platform tag of a getter package (`android`, `cli`, `pc`, ...).
///
/// Device/host segmentation is separate — see `device_segments.dart`. Platform
/// tags are shown as a filter chip and per-row tag.
library;

import '../l10n/gen/app_localizations.dart';

String platformTagOf(String packageId, {String? explicit}) {
  if (explicit != null && explicit.isNotEmpty) return explicit.toLowerCase();
  final head = packageId.split('/').first.toLowerCase();
  return head.isEmpty ? 'other' : head;
}

String platformTagLabel(String tag, AppLocalizations l10n) => switch (tag) {
  'android' => 'Android',
  'cli' => 'CLI',
  'pc' => 'PC',
  'linux' => 'Linux',
  'windows' => 'Windows',
  'macos' => 'macOS',
  'freebsd' => l10n.platformFreeBsd,
  _ => l10n.platformOther,
};

String platformLabels(List<String> platforms, AppLocalizations l10n) =>
    platforms.map((tag) => platformTagLabel(tag, l10n)).join(' · ');

int platformTagOrder(String tag) => switch (tag) {
  'android' => 0,
  'cli' => 1,
  'pc' => 2,
  'linux' => 3,
  'windows' => 4,
  'macos' => 5,
  'freebsd' => 6,
  _ => 9,
};
