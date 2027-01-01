import 'package:material_ui/material_ui.dart';

import '../../app/app_keys.dart';
import '../../app/services.dart';
import '../../data/getter_rpc.dart';
import '../../data/provider_setup_rpc.dart';
import '../../data/system_packages_rpc.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../shared/package_platform.dart';
import 'system_packages_page.dart';
import '../../data/telegram_auth_rpc.dart';
import 'telegram_channel_setup_card.dart';
import '../../shared/page_layout.dart';
import '../../shared/widgets.dart';
import '../../shared/window_size.dart';
import 'provider_setup_section.dart';

/// Secondary page for one provider: mode selection, setup / credentials,
/// quick start, capabilities and provider-specific permissions.
class ProviderDetailPage extends StatelessWidget {
  const ProviderDetailPage({
    super.key,
    required this.client,
    required this.descriptor,
  });

  final ProviderSetupRpcClient client;
  final SetupDescriptor descriptor;

  @override
  Widget build(BuildContext context) {
    final grants = AppServices.of(context).grants;
    return Scaffold(
      key: AppKeys.providerDetailRoute,
      appBar: PageAppBar(title: Text(descriptor.displayName)),
      body: SafeSystemInsets(
        child: ReadableWidth(
          child: SingleChildScrollView(
            padding: const EdgeInsets.only(top: 12, bottom: 32),
            child: ListenableBuilder(
              listenable: grants,
              builder: (context, _) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  if (descriptor.providerId == 'telegram' &&
                      AppServices.of(context).getter is GetterRpcClient)
                    TelegramChannelSetupCard(
                      authClient: TelegramAuthRpcClient(
                        AppServices.of(context).getter as GetterRpcClient,
                      ),
                    ),
                  if (SystemPackageManager.tryParse(descriptor.providerId)
                      case final SystemPackageManager manager)
                    if (AppServices.of(context).getter
                        case final GetterRpcClient rpc)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                        child: Card(
                          child: ListTile(
                            key: const Key('provider_system_packages'),
                            leading: const Icon(Icons.inventory_2_outlined),
                            title: Text(
                              AppLocalizations.of(context).syspkgTitle,
                            ),
                            subtitle: Text(
                              platformLabels(
                                descriptor.platforms.isNotEmpty
                                    ? descriptor.platforms
                                    : manager.platforms,
                                AppLocalizations.of(context),
                              ),
                            ),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () => Navigator.of(context).push<void>(
                              MaterialPageRoute<void>(
                                builder: (_) => SystemPackagesPage(
                                  client: SystemPackagesRpcClient(rpc),
                                  initialManager: manager,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ProviderSetupSection(
                    client: client,
                    onlyProviderId: descriptor.providerId,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
