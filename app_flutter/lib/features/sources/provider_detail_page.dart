import 'package:material_ui/material_ui.dart';

import '../../app/app_keys.dart';
import '../../app/services.dart';
import '../../data/getter_rpc.dart';
import '../../data/provider_setup_rpc.dart';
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
