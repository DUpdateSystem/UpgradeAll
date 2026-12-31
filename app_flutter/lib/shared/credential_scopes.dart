/// Source classification (App Stores vs Code Hosting), tailored PAT creation
/// links & minimal read-only hints, and localized human-readable scope labels.
library;

import 'package:flutter/widgets.dart';

/// Top-level source category shown in Sources & Discover views.
enum SourceCategory {
  appStore,
  codeHosting,
}

const Set<String> _appStoreProviderIds = <String>{
  'fdroid',
  'izzyondroid',
  'google_play',
  'coolapk',
  'lsposed',
  'magisk',
};

/// Classifies a provider or `source_id` (including self-hosted `<provider>:<slug>`)
/// into [SourceCategory.appStore] or [SourceCategory.codeHosting].
SourceCategory classifySourceCategory(String providerOrSourceId) {
  final normalized = providerOrSourceId.trim().toLowerCase();
  final base = normalized.contains(':')
      ? normalized.split(':').first
      : normalized;
  if (_appStoreProviderIds.contains(base)) {
    return SourceCategory.appStore;
  }
  return SourceCategory.codeHosting;
}

/// Tailored PAT creation guidance for a code-hosting forge.
class ForgePatGuidance {
  const ForgePatGuidance({
    required this.url,
    required this.hintZh,
    required this.hintEn,
  });

  final String url;
  final String hintZh;
  final String hintEn;

  String localizedHint(BuildContext context) {
    final lang = Localizations.localeOf(context).languageCode.toLowerCase();
    return lang == 'zh' ? hintZh : hintEn;
  }
}

/// Returns the official PAT creation page URL and tailored minimal read-only
/// permission hint for [providerId] (and optional self-hosted [baseUrl]).
/// Never invents unsupported query parameters!
ForgePatGuidance? patGuidanceForProvider(
  String providerId, {
  String? baseUrl,
}) {
  final base = providerId.trim().toLowerCase().split(':').first;
  final origin = (baseUrl ?? '').trim().replaceFirst(RegExp(r'/+$'), '');
  switch (base) {
    case 'github':
      return const ForgePatGuidance(
        url:
            'https://github.com/settings/personal-access-tokens/new?name=UpgradeAll&description=Read-only+releases+and+starred+repositories&starring=read',
        hintZh: '已预填最小只读权限（公开仓库版本 + 读取星标仓库 starring:read），核对后生成即可。',
        hintEn:
            'Pre-filled with minimal read-only permissions (public releases + starring:read). Review and generate.',
      );
    case 'gitlab':
      final host = origin.isNotEmpty ? origin : 'https://gitlab.com';
      return ForgePatGuidance(
        url:
            '$host/-/user_settings/personal_access_tokens?name=UpgradeAll&scopes=read_api',
        hintZh: '已预填最小只读权限（read_api），可用于读取版本与星标项目。',
        hintEn:
            'Pre-filled with minimal read-only scope (read_api) for releases and starred projects.',
      );
    case 'codeberg':
      final host = origin.isNotEmpty ? origin : 'https://codeberg.org';
      return ForgePatGuidance(
        url: '$host/user/settings/applications',
        hintZh: '请在页面中仅勾选 read:repository（如需查看星标仓库，再勾选 read:user）。',
        hintEn:
            'Select only read:repository (plus read:user if viewing starred repositories).',
      );
    case 'gitea':
    case 'forgejo':
      final host = origin.isNotEmpty ? origin : 'https://gitea.com';
      return ForgePatGuidance(
        url: '$host/user/settings/applications',
        hintZh: '请在自托管节点页面中仅勾选 read:repository（如需查看星标仓库，再勾选 read:user）。',
        hintEn:
            'Select only read:repository (plus read:user for starred repositories) on your instance.',
      );
    case 'gitee':
      return const ForgePatGuidance(
        url: 'https://gitee.com/profile/personal_access_tokens/new',
        hintZh: '请在 Gitee 页面中仅勾选 projects（如需查看星标仓库，再勾选 user_info）。',
        hintEn:
            'Select only projects (plus user_info if viewing starred repositories).',
      );
    case 'bitbucket':
      return const ForgePatGuidance(
        url: 'https://bitbucket.org/account/settings/app-passwords/new',
        hintZh: '请在 Bitbucket 页面中仅勾选 Repositories: Read 只读权限（支持 Access Token 或 用户名:应用密码）。',
        hintEn:
            'Grant Repositories: Read only (supports Access Token or username:app_password).',
      );
    case 'azure_devops':
      final host = origin.isNotEmpty ? origin : 'https://dev.azure.com';
      return ForgePatGuidance(
        url: '$host/_usersSettings/tokens',
        hintZh: '请在 Azure DevOps 页面中仅勾选 Code (Read) 只读权限。',
        hintEn: 'Grant Code (Read) scope only on Azure DevOps.',
      );
    default:
      return null;
  }
}

/// Returns a human-readable localized description for a raw OAuth/PAT scope ID.
/// Raw scope IDs are shown separately only when the user clicks the info (`i`) toggle.
String localizedScopeLabel(BuildContext context, String rawScope) {
  final isZh =
      Localizations.localeOf(context).languageCode.toLowerCase() == 'zh';
  final key = rawScope.trim().toLowerCase();
  return switch (key) {
    'read_api' => isZh ? '只读 API 访问（读取版本与星标）' : 'Read-only API access (releases & stars)',
    'api' => isZh ? '完整 API 访问（含读写权限）' : 'Full API access (read & write)',
    'read_repository' || 'read:repository' || 'repository:read' || 'repository' =>
      isZh ? '读取仓库与发布版本' : 'Read repositories and releases',
    'public_repo' => isZh ? '读取公开仓库版本' : 'Read public repositories and releases',
    'repo' => isZh ? '访问公开与私有仓库' : 'Access public and private repositories',
    'read:user' || 'read_user' || 'user_info' =>
      isZh ? '读取个人账号与星标列表' : 'Read user profile and starred repositories',
    'starring:read' => isZh ? '读取星标仓库' : 'Read starred repositories',
    'projects' => isZh ? '读取项目与发布版本' : 'Read projects and releases',
    'code (read)' || 'vso.code' => isZh ? '只读代码与标签（Code Read）' : 'Read code and tags (Code Read)',
    _ => isZh ? '自定义权限项' : 'Custom permission scope',
  };
}
