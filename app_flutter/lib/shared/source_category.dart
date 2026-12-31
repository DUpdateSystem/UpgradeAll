import '../l10n/gen/app_localizations.dart';

/// Top-level classification for Update sources / discovery channels.
enum SourceGroup { appStore, codeHosting }

/// Known code hosting / forge provider IDs.
const Set<String> kCodeHostingProviderIds = <String>{
  'github',
  'gitlab',
  'codeberg',
  'gitea',
  'forgejo',
  'gitee',
  'bitbucket',
  'sourceforge',
  'savannah',
  'launchpad',
  'azure_devops',
  'ourproject',
  'git',
};

/// Classifies a source/provider ID into either [SourceGroup.codeHosting] or
/// [SourceGroup.appStore]. Custom/self-hosted git forges are automatically
/// routed to [SourceGroup.codeHosting].
SourceGroup classifySourceGroup(String providerId) {
  // Self-hosted instances use IDs such as '<provider>:<slug>'.
  final normalized = providerId.trim().toLowerCase().split(':').first;
  if (kCodeHostingProviderIds.contains(normalized)) {
    return SourceGroup.codeHosting;
  }
  if (normalized.contains('git') ||
      normalized.contains('forge') ||
      normalized.contains('codeberg') ||
      normalized.contains('bitbucket')) {
    return SourceGroup.codeHosting;
  }
  return SourceGroup.appStore;
}

String sourceGroupLabel(SourceGroup group, AppLocalizations l10n) =>
    switch (group) {
      SourceGroup.appStore => l10n.sourceGroupAppStores,
      SourceGroup.codeHosting => l10n.sourceGroupCodeHosting,
    };
