import 'package:flutter_test/flutter_test.dart';
import 'package:upgradeall/data/getter_rpc.dart';
import 'package:upgradeall/data/platform_packages_rpc.dart';
import 'package:upgradeall/features/discover/discover_page.dart';
import 'package:upgradeall/l10n/gen/app_localizations_en.dart';
import 'package:upgradeall/l10n/gen/app_localizations_zh.dart';

class _FakeRpc implements GetterRpcClient {
  _FakeRpc(this.handler);

  final Map<String, Object?> Function(String method, Map<String, Object?> params)
      handler;

  String? lastMethod;
  Map<String, Object?>? lastParams;

  @override
  Future<Object?> jsonRpc(
    String method, [
    Map<String, Object?> params = const <String, Object?>{},
  ]) async {
    lastMethod = method;
    lastParams = params;
    return handler(method, params);
  }
}

void main() {
  test('PlatformPackageProvider declares canonical platform tags', () {
    expect(PlatformPackageProvider.windowsApps.platforms, <String>['windows']);
    expect(PlatformPackageProvider.winget.platforms, <String>['windows']);
    expect(PlatformPackageProvider.scoop.platforms, <String>['windows']);
    expect(PlatformPackageProvider.chocolatey.platforms, <String>['windows']);
    expect(PlatformPackageProvider.msys2.platforms, <String>['windows']);
    expect(PlatformPackageProvider.macosApps.platforms, <String>['macos']);
    expect(
      PlatformPackageProvider.homebrew.platforms,
      <String>['linux', 'macos'],
    );
  });

  test('PlatformPackagesRpcClient lists, checks, and upgrades packages', () async {
    final rpc = _FakeRpc((method, params) {
      if (method == 'platform.packages.list') {
        return <String, Object?>{
          'provider': 'homebrew',
          'packages': <Object?>[
            <String, Object?>{
              'provider': 'homebrew',
              'id': 'ripgrep',
              'name': 'ripgrep',
              'version': '14.1.1',
              'architecture': 'x86_64',
              'metadata': <String, Object?>{'tap': 'homebrew/core'},
            },
          ],
        };
      }
      if (method == 'platform.packages.check') {
        return <String, Object?>{
          'provider': 'chocolatey',
          'candidates': <Object?>[
            <String, Object?>{
              'provider': 'chocolatey',
              'id': 'git.install',
              'name': 'Git (Install)',
              'version': '2.47.1',
              'download_url':
                  'https://community.chocolatey.org/api/v2/package/git.install/2.47.1',
              'sha256': 'HASH2471==',
            },
          ],
        };
      }
      return <String, Object?>{
        'provider': 'winget',
        'execution': <String, Object?>{
          'status': 0,
          'stdout': 'Successfully upgraded',
          'stderr': '',
          'method': 'windows_uac',
          'escalated': true,
        },
      };
    });

    final client = PlatformPackagesRpcClient(rpc);

    final installed = await client.listInstalled(PlatformPackageProvider.homebrew);
    expect(rpc.lastMethod, 'platform.packages.list');
    expect(installed, hasLength(1));
    expect(installed.first.id, 'ripgrep');
    expect(installed.first.metadata['tap'], 'homebrew/core');

    final candidates = await client.checkCandidates(
      PlatformPackageProvider.chocolatey,
      'git.install',
    );
    expect(rpc.lastMethod, 'platform.packages.check');
    expect(candidates.single.version, '2.47.1');
    expect(candidates.single.sha256, 'HASH2471==');

    final exec = await client.upgrade(
      PlatformPackageProvider.winget,
      'Microsoft.PowerToys',
    );
    expect(rpc.lastMethod, 'platform.packages.upgrade');
    expect(exec.succeeded, isTrue);
    expect(exec.escalated, isTrue);
    expect(exec.method, 'windows_uac');
  });

  test('Discover categories expose localized Windows & macOS labels', () {
    final en = AppLocalizationsEn();
    final zh = AppLocalizationsZh();
    expect(discoverCategoryLabel('homebrew', en), 'Homebrew');
    expect(discoverCategoryLabel('winget', en), 'WinGet');
    expect(discoverCategoryLabel('scoop', en), 'Scoop');
    expect(discoverCategoryLabel('chocolatey', en), 'Chocolatey');
    expect(discoverCategoryLabel('msys2', en), 'MSYS2');
    expect(discoverCategoryLabel('windows_apps', en), 'Windows Apps');
    expect(discoverCategoryLabel('macos_apps', en), 'macOS Apps');
    expect(discoverCategoryLabel('windows_apps', zh), 'Windows 应用');
    expect(discoverCategoryLabel('macos_apps', zh), 'macOS 应用');
    expect(
      kDiscoverCategoryOrder,
      containsAll(<String>[
        'homebrew',
        'winget',
        'scoop',
        'chocolatey',
        'msys2',
        'windows_apps',
        'macos_apps',
      ]),
    );
  });
}
