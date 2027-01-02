// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appTitle => 'UpgradeAll';

  @override
  String get navUpdates => 'Atualizações';

  @override
  String get navLibrary => 'Biblioteca';

  @override
  String get navTasks => 'Tarefas';

  @override
  String get navSources => 'Fontes';

  @override
  String get settings => 'Definições';

  @override
  String get addPackage => 'Adicionar app';

  @override
  String updatesAvailable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count atualizações disponíveis',
      one: '1 atualização disponível',
      zero: 'Todas as apps estão atualizadas',
    );
    return '$_temp0';
  }

  @override
  String get updateAll => 'Atualizar tudo';

  @override
  String updateSelected(int count) {
    return 'Atualizar ($count)';
  }

  @override
  String get selectPackages => 'Selecionar apps';

  @override
  String get selectAll => 'Selecionar tudo';

  @override
  String get cancelSelection => 'Cancelar seleção';

  @override
  String selectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count selecionado',
      zero: 'Selecionar apps',
    );
    return '$_temp0';
  }

  @override
  String get needsPermissions => 'Necessita permissões';

  @override
  String get needsPermissionsBody =>
      'Atualizar tudo ignora estas. Marque-as para as incluir.';

  @override
  String permissionNew(String names) {
    return 'Novas permissões: $names';
  }

  @override
  String get freeNetworkPermission => 'Acesso à Internet para scripts da app';

  @override
  String get autoSelected => 'Selecionado automaticamente por Atualizar tudo';

  @override
  String get checking => 'A verificar…';

  @override
  String get queued => 'Na fila';

  @override
  String get downloading => 'A transferir';

  @override
  String get installing => 'A instalar';

  @override
  String get waitingUser => 'Confirmar instalação';

  @override
  String get done => 'Concluído';

  @override
  String get failed => 'Falhou';

  @override
  String get cancelled => 'Cancelado';

  @override
  String percent(int value) {
    return '$value%';
  }

  @override
  String progressBytes(String current, String total) {
    return '$current / $total';
  }

  @override
  String get checkForUpdates => 'Verificar atualizações';

  @override
  String get sectionAvailable => 'Atualizações disponíveis';

  @override
  String get sectionPinned => 'Fixado';

  @override
  String get sectionAttention => 'Necessita atenção';

  @override
  String get sectionUpToDate => 'Atualizado';

  @override
  String summaryNotInstalled(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pacotes não instalados',
      one: '1 pacote não instalado',
    );
    return '$_temp0';
  }

  @override
  String get updateStatusUnknown => 'Estado desconhecido';

  @override
  String summaryUnknown(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pacotes com estado desconhecido',
      one: '1 pacote com estado desconhecido',
    );
    return '$_temp0';
  }

  @override
  String showUpToDate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mostrar $count pacotes atualizados',
      one: 'Mostrar 1 pacote atualizado',
    );
    return '$_temp0';
  }

  @override
  String get getterUnavailable =>
      'Não foi possível carregar a lista de aplicações';

  @override
  String get startupDiagnostics => 'Problemas de arranque';

  @override
  String get setUpInstalledApps => 'Configurar aplicações instaladas';

  @override
  String get setUpInstalledAppsBody =>
      'Escolher aplicações instaladas para o UpgradeAll monitorizar';

  @override
  String get importLegacy => 'Importar do UpgradeAll 0.x';

  @override
  String get importLegacyBody =>
      'Restaurar aplicações monitorizadas e rever relatórios de migração';

  @override
  String get legacyRecoveryNote =>
      'A sua antiga base de dados e preferências ainda estão neste dispositivo. Reveja as permissões das fontes, inicie sessão novamente e introduza de novo a sua palavra-passe WebDAV. A instalação automática e as definições personalizadas de download não foram migradas.';

  @override
  String get searchPackages => 'Pesquisar aplicações';

  @override
  String get filterAll => 'Todas';

  @override
  String get filterUpdates => 'Atualizações';

  @override
  String get filterPinned => 'Fixado';

  @override
  String get filterNetwork => 'Rede';

  @override
  String get filterNotInstalled => 'Não instalada';

  @override
  String get platformFilter => 'Plataforma';

  @override
  String get platformOther => 'Outro';

  @override
  String get localDevice => 'Este dispositivo';

  @override
  String get remoteDeviceOffline => 'Offline';

  @override
  String get libraryEmpty => 'Nenhuma aplicação corresponde';

  @override
  String get libraryEmptyBody =>
      'Experimente outro filtro ou adicione uma aplicação.';

  @override
  String installedVersionLine(String installed, String latest) {
    return '$installed instalada • $latest disponível';
  }

  @override
  String upToDateLine(String installed) {
    return '$installed instalada • atualizada';
  }

  @override
  String noCandidatesLine(String installed) {
    return '$installed instalada • nenhuma versão mais recente encontrada';
  }

  @override
  String get notInstalledLine => 'Não instalada';

  @override
  String get versionUnknown => 'desconhecido';

  @override
  String get statusAvailable => 'Atualização disponível';

  @override
  String get statusUpToDate => 'Atualizado';

  @override
  String get statusNoCandidates => 'Nenhuma versão mais recente encontrada';

  @override
  String get statusNotInstalled => 'Não instalada';

  @override
  String pinnedTo(String version) {
    return 'Fixado em $version';
  }

  @override
  String get installedLabel => 'Instalado';

  @override
  String get latestLabel => 'Mais recente';

  @override
  String get packageIdLabel => 'Nome do pacote da app';

  @override
  String get detailChangelog => 'Novidades';

  @override
  String get detailVersions => 'Versões';

  @override
  String get detailSources => 'Fontes';

  @override
  String get detailDiagnostics => 'Coisas a verificar';

  @override
  String get detailSecurity => 'Avisos de segurança';

  @override
  String get noAdvisories => 'Nenhum aviso conhecido para a versão instalada';

  @override
  String get networkAccessRequired => 'Acesso à rede necessário';

  @override
  String get update => 'Atualizar';

  @override
  String get checkUpdate => 'Verificar atualização';

  @override
  String get pinVersion => 'Fixar versão';

  @override
  String get unpinVersion => 'Desfazer fixação';

  @override
  String get pinDialogTitle => 'Fixar numa versão';

  @override
  String get pinDialogBody =>
      'O UpgradeAll não sugerirá versões mais recentes do que a fixada.';

  @override
  String noUpdateTask(String status) {
    return 'Não é necessária nenhuma atualização neste momento.';
  }

  @override
  String get selectPackage => 'Selecione uma app para ver detalhes';

  @override
  String get tasksEmpty => 'Sem tarefas';

  @override
  String get tasksEmptyBody =>
      'Downloads e instalações iniciados a partir de Atualizações aparecem aqui.';

  @override
  String get tasksUnavailable =>
      'As tarefas não estão disponíveis neste momento';

  @override
  String get tasksActive => 'Ativo';

  @override
  String get tasksFinished => 'Concluído';

  @override
  String get cancel => 'Cancelar';

  @override
  String get pause => 'Pausar';

  @override
  String get resume => 'Retomar';

  @override
  String get retry => 'Tentar novamente';

  @override
  String get clearFinished => 'Limpar concluídos';

  @override
  String get sourcesRepositories => 'Fontes de apps';

  @override
  String get sourcesRepositoriesBody =>
      'Quando a mesma app provém de várias fontes, a fonte listada mais acima tem prioridade.';

  @override
  String priority(int value) {
    return 'Prioridade $value';
  }

  @override
  String get sourcesProviders => 'Tipos de fontes';

  @override
  String get sourcesProvidersBody =>
      'Os tipos de sites e serviços que o UpgradeAll pode verificar para atualizações.';

  @override
  String get sourcesGenerate => 'Adicionar apps automaticamente';

  @override
  String get sourcesGenerateBody =>
      'Verificar apps instalados, F-Droid ou GitHub e adicioná-los';

  @override
  String get repositoryLocal => 'Adicionado neste dispositivo';

  @override
  String get repositoryOfficial => 'Catálogo oficial de apps';

  @override
  String get repositoryAutogen => 'Gerado a partir do seu dispositivo';

  @override
  String get repositoryOther => 'Outra fonte';

  @override
  String get loading => 'A carregar…';

  @override
  String get errorTitle => 'Algo correu mal';

  @override
  String get settingsAppearance => 'Aparência';

  @override
  String get themeMode => 'Tema';

  @override
  String get themeSystem => 'Seguir o sistema';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeDark => 'Escuro';

  @override
  String get dynamicColor => 'Cor dinâmica';

  @override
  String get dynamicColorBody =>
      'Usar cores do papel de parede (Material You) quando a plataforma as fornecer';

  @override
  String get language => 'Língua';

  @override
  String get languageSystem => 'Seguir o sistema';

  @override
  String get settingsUpdates => 'Atualizações';

  @override
  String get backgroundChecks => 'Verificações em segundo plano';

  @override
  String get backgroundChecksBody =>
      'Verificar periodicamente os apps acompanhados para atualizações.';

  @override
  String get notifyUpdates => 'Notificar sobre atualizações';

  @override
  String get settingsData => 'Dados e migração';

  @override
  String get nodeIdTitle => 'ID do nó deste dispositivo';

  @override
  String get nodeIdEdit => 'Ver ou alterar o UUID deste dispositivo';

  @override
  String get nodeIdRandom => 'Gerar ID aleatório';

  @override
  String get nodeIdConfirm => 'Confirmar';

  @override
  String get nodeIdInvalid =>
      'Introduza um UUIDv4 válido ou gere um ID aleatório.';

  @override
  String get nodeIdUnavailable =>
      'Não foi possível ler o ID atual. Confirme um novo ID para o substituir.';

  @override
  String get nodeIdError =>
      'A operação com o ID do nó falhou. Tente novamente.';

  @override
  String get nodeIdSaved => 'ID do nó guardado.';

  @override
  String get backupNodeIdNote =>
      'As cópias de segurança incluem o ID do nó deste dispositivo. O restauro do ID é opcional.';

  @override
  String get restoreNodeId => 'Restaurar o ID do nó?';

  @override
  String get restoreNodeIdHelp => 'Quando devo restaurar o ID?';

  @override
  String get restoreNodeIdUse =>
      'Restaure o ID apenas se estiver a substituir o dispositivo antigo ou a restaurá-lo a partir de uma cópia de segurança.';

  @override
  String get nodeIdWarning =>
      'Não utilize o mesmo ID em dois dispositivos. Tal pode causar comportamentos imprevisíveis.';

  @override
  String get restoreBackupTitle => 'Restaurar a cópia de segurança?';

  @override
  String get restoreBackupAction => 'Restaurar';

  @override
  String get restoreBackupBody =>
      'Os ficheiros de configuração correspondentes do Getter serão substituídos. Os ficheiros que não constem da cópia de segurança serão mantidos.';

  @override
  String restoreBackupFiles(int count) {
    return 'Ficheiros: $count';
  }

  @override
  String get logs => 'Registos';

  @override
  String get logsEmpty => 'Ainda não há registos';

  @override
  String get settingsAbout => 'Sobre';

  @override
  String get aboutBody =>
      'Mantém os seus apps atualizados, como faz uma loja de apps.';

  @override
  String get previewBadge => 'Pré-visualização';

  @override
  String get addPackageInputLabel => 'Link ou nome do pacote da app';

  @override
  String get addPackageInputHint =>
      'https://github.com/owner/repo · android/app/org.fdroid.fdroid';

  @override
  String addPackageDetected(String provider) {
    return 'Fonte reconhecida: $provider';
  }

  @override
  String get addPackageUnknown => 'Nenhuma fonte reconhece isto';

  @override
  String get addPackageContinue => 'Continuar';

  @override
  String get addPackageOtherWays => 'Outras formas de adicionar';

  @override
  String get addScanInstalled => 'Digitalizar aplicações instaladas';

  @override
  String get addScanInstalledBody =>
      'Comparar aplicações neste dispositivo com o F-Droid e outros catálogos';

  @override
  String get addFromGithub => 'A partir de um repositório GitHub';

  @override
  String get addFromGithubBody => 'Acompanhar lançamentos de owner/repo';

  @override
  String get devices => 'Dispositivos';

  @override
  String get devicesBody =>
      'Guardar um endereço não estabelece ligação ao dispositivo. Remover o endereço não anula o emparelhamento.';

  @override
  String get addDevice => 'Adicionar dispositivo';

  @override
  String get deviceInventory => 'Inventário guardado';

  @override
  String get deviceInventoryUnknown =>
      'Ainda não foi guardado nenhum inventário deste dispositivo.';

  @override
  String get deviceInventoryEmpty => 'O inventário guardado está vazio.';

  @override
  String get deviceInventoryError =>
      'Não foi possível ler o inventário guardado.';

  @override
  String get deviceInventoryStale =>
      'Esta cópia local pode estar desatualizada.';

  @override
  String deviceInventoryCaptured(String time, int revision) {
    return 'Recolha: $time · Revisão $revision';
  }

  @override
  String deviceInventoryVersions(String installed, String latest) {
    return 'Instalada: $installed · Mais recente: $latest';
  }

  @override
  String deviceInventoryEffective(String version) {
    return 'Versão instalada usada na comparação: $version';
  }

  @override
  String get deviceUnpair => 'Desemparelhar';

  @override
  String get deviceUnpairWarning =>
      'Este dispositivo irá revogar o acesso do outro dispositivo e cancelar a subscrição do inventário. Por predefinição, os endereços guardados serão removidos.';

  @override
  String get deviceUnpairKeepAddresses =>
      'Manter os endereços como dispositivos com emparelhamento pendente';

  @override
  String get deviceSubscription => 'Subscrição do inventário';

  @override
  String get deviceSubscriptionHint =>
      'Subscreva aqui o inventário do dispositivo emparelhado. O outro dispositivo tem de autorizar o acesso em separado. O cancelamento da subscrição mantém a cópia local existente.';

  @override
  String get deviceSubscribed => 'Com subscrição';

  @override
  String get deviceNotSubscribed => 'Sem subscrição';

  @override
  String get deviceSubscribe => 'Subscrever';

  @override
  String get deviceUnsubscribe => 'Cancelar subscrição';

  @override
  String get deviceSubscriptionError =>
      'Não foi possível confirmar o estado da subscrição. Volte a abrir a subscrição do inventário para o verificar.';

  @override
  String get devicePermissions => 'Permissões do dispositivo';

  @override
  String get devicePermissionsHint =>
      'Escolha o que o dispositivo emparelhado pode fazer aqui. Desmarque todas as permissões para manter o emparelhamento sem conceder acesso.';

  @override
  String get devicePermissionsSaveError =>
      'Não foi possível confirmar a alteração. Volte a abrir as permissões do dispositivo para verificar as definições atuais.';

  @override
  String get peerReconcileTitle => 'Intervalo de verificação dos inventários';

  @override
  String get peerReconcileHint =>
      'Verifique os inventários subscritos nos dispositivos ligados. Esta definição não inicia ligações.';

  @override
  String get peerReconcileSeconds => 'Intervalo em segundos';

  @override
  String get peerReconcileOff =>
      'Introduza 0 para desativar as verificações periódicas. Os inventários continuam a ser verificados ao estabelecer ligação ou ao receber avisos de alterações.';

  @override
  String get peerReconcileInvalid =>
      'Introduza um número inteiro entre 0 e 4294967295.';

  @override
  String get peerReconcileError =>
      'Não foi possível confirmar o intervalo. Volte a abrir esta definição para verificar o valor guardado.';

  @override
  String get pairingDefaults => 'Permissões de emparelhamento predefinidas';

  @override
  String get pairingSelection => 'Verificar dispositivo e permissões';

  @override
  String get pairingDefaultsHint =>
      'Escolha as permissões pré-selecionadas para novos dispositivos. As permissões existentes não serão alteradas.';

  @override
  String get pairingSelectionHint =>
      'Compare ambas as impressões digitais com as apresentadas no outro dispositivo. Escolha o que o outro dispositivo pode fazer neste.';

  @override
  String get pairingLocalFingerprint => 'Este dispositivo · SHA-256';

  @override
  String get pairingPeerFingerprint => 'Outro dispositivo · SHA-256';

  @override
  String get pairingScan => 'Ler código QR';

  @override
  String get pairingScanMatch =>
      'A impressão digital do outro dispositivo corresponde. Verifique também a sua nesse dispositivo.';

  @override
  String get pairingScanMismatch =>
      'O código não corresponde à impressão digital do outro dispositivo. Se as impressões forem diferentes, não emparelhe.';

  @override
  String get pairingScanUnavailable =>
      'Sem resultado. Verifique manualmente ou tente novamente.';

  @override
  String get pairingVerified =>
      'Verifiquei ambas as impressões digitais no outro dispositivo.';

  @override
  String get pairingInventory => 'Ler a lista de aplicações deste dispositivo';

  @override
  String get pairingCache => 'Guardar dados partilhados em cache';

  @override
  String get pairingForward =>
      'Reencaminhar (apenas para compatibilidade, dispensável para o encaminhamento de rede)';

  @override
  String get pairingControl => 'Solicitar ações remotas';

  @override
  String get pairingContinue => 'Confirmar emparelhamento';

  @override
  String get pairingLoadError =>
      'Não foi possível carregar as permissões de emparelhamento.';

  @override
  String get pairingSaveError =>
      'Não foi possível guardar as permissões predefinidas.';

  @override
  String get deviceName => 'Nome do dispositivo';

  @override
  String get deviceAddress => 'Endereço (host:port)';

  @override
  String get devicePair => 'Emparelhar';

  @override
  String get deviceSaveLater => 'Guardar só o endereço';

  @override
  String get editDevice => 'Editar dispositivo';

  @override
  String get devicePending => 'Indisponível · Emparelhamento pendente';

  @override
  String get devicePaired => 'Emparelhado · Estado da ligação desconhecido';

  @override
  String get removeDeviceAddress => 'Remover endereço e manter emparelhamento';

  @override
  String get devicePairError =>
      'O emparelhamento está indisponível. Nada foi guardado. Para manter o endereço, selecione «Guardar só o endereço».';

  @override
  String get peerUnreachable =>
      'Não foi possível contactar o dispositivo. Nada foi guardado. Para manter o endereço, selecione «Guardar só o endereço».';

  @override
  String get deviceIdentityMismatch =>
      'A identidade do dispositivo não corresponde à esperada. Verifique o dispositivo e a respetiva chave.';

  @override
  String get deviceBindingMismatch =>
      'Os registos de emparelhamento diferem. Verifique novamente as duas impressões digitais em ambos os dispositivos.';

  @override
  String get deviceUnconfirmed =>
      'O emparelhamento não foi confirmado. Verifique ambos os dispositivos antes de tentar novamente.';

  @override
  String get deviceInvalid =>
      'Verifique o nome e o endereço do dispositivo (host:port).';

  @override
  String get deviceLoadError =>
      'Não foi possível carregar a lista de dispositivos.';

  @override
  String get deviceSaveError =>
      'Não foi possível guardar as alterações ao dispositivo.';

  @override
  String get deviceRpcUrl => 'Endereço do dispositivo';

  @override
  String get localEndpoint => 'Neste dispositivo';

  @override
  String get removeDevice => 'Remover dispositivo';

  @override
  String get add => 'Adicionar';

  @override
  String deviceCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dispositivos',
      one: '1 dispositivo',
    );
    return '$_temp0';
  }

  @override
  String get grantAll => 'Conceder todos';

  @override
  String get grantAllPending => 'Conceder todos pendentes';

  @override
  String get authorizeAndUpdate => 'Autorizar e atualizar';

  @override
  String get grantConfirmTitle => 'Conceder estas permissões?';

  @override
  String get grantConfirmBody =>
      'Nada é concedido até confirmar. Fontes internas não são pré-autorizadas.';

  @override
  String get permissionGranted => 'Concedido';

  @override
  String get permissionPending => 'Pendente';

  @override
  String revokePermission(String name) {
    return 'Revogar $name';
  }

  @override
  String get grantBuiltinSources => 'Conceder fontes internas';

  @override
  String get builtinSourcesBody =>
      'GitHub e F-Droid necessitam da mesma concessão de permissões que qualquer outra fonte. Não estão pré-autorizados.';

  @override
  String get sourceRequestedPermissions => 'Permissões solicitadas';

  @override
  String get sourceKindBuiltin => 'Incorporado';

  @override
  String get sourceKindExtra => 'Extra';

  @override
  String get settingsConfiguration => 'Definições avançadas & scripts';

  @override
  String get configurationTitle => 'Definições avançadas';

  @override
  String get configurationBody =>
      'Canais de atualização, definições de download, listas de aplicações e scripts personalizados.';

  @override
  String get configRpcUnavailableTitle => 'As definições não estão disponíveis';

  @override
  String get configRpcUnavailableBody =>
      'Ligue-se a um serviço UpgradeAll em execução para alterar definições, gerir scripts ou sincronizar fontes.';

  @override
  String get configModeSimple => 'Simples';

  @override
  String get configModeAdvanced => 'Avançado';

  @override
  String get configReadonly => 'Apenas leitura';

  @override
  String get configAdvancedCardTitle => 'Edição avançada';

  @override
  String configAdvancedCardBody(String path) {
    return '$path foi personalizado manualmente, por isso os controlos simples estão ocultos para manter as suas alterações intactas.';
  }

  @override
  String get configOpenRawFile => 'Abrir no editor';

  @override
  String get configOpenFile => 'Abrir ficheiro';

  @override
  String get configConflictBanner =>
      'Este ficheiro foi alterado noutro local. Recarregue-o antes de guardar.';

  @override
  String get configReload => 'Recarregar';

  @override
  String get configSave => 'Guardar';

  @override
  String configSaved(String path) {
    return 'Guardado $path';
  }

  @override
  String get configRawEditorSlice2bNote =>
      'Editor de texto simples que avisa se o ficheiro foi alterado noutro local.';

  @override
  String get configValidationErrors => 'Problemas encontrados';

  @override
  String get configMakeConfSection => 'Definições gerais de atualização';

  @override
  String get configFilesSection => 'Ficheiros de definições';

  @override
  String get configAcceptKeywords => 'Canais de atualização';

  @override
  String get configFeatures => 'Opções extra';

  @override
  String get configFeatureLocked => 'Sempre ligado';

  @override
  String get configMakeOpts => 'Transferências e compilações paralelas';

  @override
  String configMakeOptsOutOfRange(String raw, int max) {
    return 'Valor atual $raw excede o máximo do deslizador $max e é preservado inalterado até o mudar.';
  }

  @override
  String configMakeOptsCurrent(String raw) {
    return 'Atual: $raw';
  }

  @override
  String get configMirrors => 'Espelhos de download';

  @override
  String get configAddMirror => 'Adicionar URL do espelho';

  @override
  String get configProxySection => 'Proxy';

  @override
  String get configHttpProxy => 'Proxy HTTP';

  @override
  String get configHttpsProxy => 'Proxy HTTPS';

  @override
  String get configSaveProxy => 'Guardar proxy';

  @override
  String get configHooksTitle => 'Scripts personalizados';

  @override
  String get configHooksBody =>
      'Scripts que correm automaticamente em determinados momentos, como após sincronizar fontes ou instalar uma aplicação. Pode ligar ou desligar ficheiros inteiros ou etapas individuais.';

  @override
  String get configHooksExposedPhases =>
      'Momentos em que os scripts podem correr';

  @override
  String get configHooksEmpty => 'Ainda não há scripts personalizados.';

  @override
  String get configHooksFileEnabled => 'Ficheiro ativado';

  @override
  String get configHooksFileHidden => 'Desligado';

  @override
  String get configHooksMayAbort => 'Pode parar a operação';

  @override
  String get configEntriesEmpty => 'Nada aqui ainda.';

  @override
  String get configAddAtom => 'Adicionar app';

  @override
  String get configAddSet => 'Adicionar conjunto';

  @override
  String get configSetName => 'Nome do conjunto';

  @override
  String get configAtomLabel =>
      'Nome do pacote da app (ex.: android/app/org.example)';

  @override
  String get configTags => 'Etiquetas';

  @override
  String get configAddTag => 'Adicionar etiqueta';

  @override
  String get configTagFavorite => 'Favorito';

  @override
  String get configNotes => 'Notas';

  @override
  String get configEditNote => 'Editar nota';

  @override
  String get configNoteHint => 'Deixar vazio para remover a nota';

  @override
  String configEntryVersion(String version) {
    return 'Versão: $version';
  }

  @override
  String configEntryPinned(String version) {
    return 'Fixo: $version';
  }

  @override
  String get configMaskNotice =>
      'As aplicações ignoradas são ignoradas ao verificar atualizações. Isto é separado de fixar uma versão.';

  @override
  String get configWorld => 'Aplicações rastreadas';

  @override
  String get configWorldSets => 'Grupos de aplicações';

  @override
  String get configWorldSetsHint => 'Grupos nomeados de aplicações rastreadas.';

  @override
  String get configRepoSync => 'Fontes de sincronização';

  @override
  String get configRepoSyncRunning => 'A sincronizar fontes…';

  @override
  String configRepoSyncDone(int synced, int skipped, int failed) {
    return 'Sincronizado $synced · Ignorado $skipped · Falhou $failed';
  }

  @override
  String get configRepoSyncPartialFailure =>
      'Algumas fontes falharam ao sincronizar';

  @override
  String get configRepoSyncSynced => 'Sincronizado';

  @override
  String get configRepoSyncSkipped => 'Ignorado';

  @override
  String get configRepoSyncFailed => 'Falhou';

  @override
  String get configRepoSyncChanged => 'Alterado';

  @override
  String get configRepoSyncEmpty => 'Nenhuma fonte foi sincronizada.';

  @override
  String configLoadFailed(String error) {
    return 'Falha ao carregar: $error';
  }

  @override
  String get configClose => 'Fechar';

  @override
  String get configCancel => 'Cancelar';

  @override
  String get configDelete => 'Eliminar';

  @override
  String configLine(int line) {
    return 'Linha $line';
  }

  @override
  String configSavedFormatted(String path) {
    return 'Guardado e formatado $path';
  }

  @override
  String get configEditorUndo => 'Desfazer';

  @override
  String get configEditorRedo => 'Refazer';

  @override
  String get configEditorWrap => 'Quebra de linha';

  @override
  String get configEditorComplete => 'Completo';

  @override
  String get configEditorDocs => 'Documentação';

  @override
  String get configEditorCheck => 'Verificar';

  @override
  String get configEditorFormatOnSave => 'Formatar (U8)';

  @override
  String get configEditorFormatOnSaveNote =>
      'Ao guardar, o ficheiro é organizado automaticamente (indentação, aspas e finais de linha consistentes).';

  @override
  String get configEditorNoDiagnostics => 'Nenhum problema';

  @override
  String configEditorErrorCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count erros',
      one: '1 erro',
    );
    return '$_temp0';
  }

  @override
  String configEditorWarningCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count avisos',
      one: '1 aviso',
    );
    return '$_temp0';
  }

  @override
  String configEditorCursorPos(int line, int column) {
    return 'Ln $line, Col $column';
  }

  @override
  String get configEditorNoCompletions => 'Nenhuma sugestão no cursor.';

  @override
  String get configEditorNoHover => 'Sem descrição para este ponto.';

  @override
  String get configEditorHoverType => 'Tipo';

  @override
  String get configEditorHoverDefault => 'Padrão';

  @override
  String get configEditorHoverInvariants => 'Regras';

  @override
  String get configEditorSyntaxLua => 'Script';

  @override
  String get configEditorSyntaxIni => 'Ficheiro de definições';

  @override
  String get configEditorSyntaxDiff => 'Alterações';

  @override
  String get configEditorSyntaxPortage => 'Lista de aplicações';

  @override
  String get configEditorSyntaxPlain => 'Texto simples';

  @override
  String get pending => 'Pendente…';

  @override
  String get preparing => 'A preparar…';

  @override
  String get verifying => 'A verificar…';

  @override
  String get paused => 'Pausado';

  @override
  String etaRemaining(String eta) {
    return '$eta restante';
  }

  @override
  String get speedStalled => 'A aguardar dados…';

  @override
  String get setupSectionTitle => 'Configuração da fonte';

  @override
  String get setupSectionBody =>
      'Configure fontes incorporadas e de terceiros. Iniciar sessão é opcional, e as palavras-passe guardadas permanecem em armazenamento seguro neste dispositivo.';

  @override
  String get setupPrivacyNone => 'Sem conta';

  @override
  String get setupPrivacyAnonymous => 'Anónimo';

  @override
  String get setupPrivacyAccount => 'Conta';

  @override
  String get setupStateReady => 'Pronto';

  @override
  String get setupStateUnconfigured => 'Necessita configuração';

  @override
  String get setupStateNeedsReauth => 'Necessita iniciar sessão';

  @override
  String get setupStateRateLimited => 'Taxa limitada';

  @override
  String get setupStateNeedsRoot => 'Necessita root';

  @override
  String get setupStateUnavailable => 'Indisponível';

  @override
  String get setupStateError => 'Erro';

  @override
  String setupRetryAfter(int seconds) {
    return 'Tentar novamente em ${seconds}s';
  }

  @override
  String get setupRecommended => 'Recomendado';

  @override
  String get setupQuickStart => 'Ativar sem iniciar sessão';

  @override
  String get setupConfigure => 'Configurar';

  @override
  String get setupSwitchMode => 'Alterar método de início de sessão';

  @override
  String get setupReset => 'Repor';

  @override
  String setupResetConfirmTitle(String provider) {
    return 'Repor $provider?';
  }

  @override
  String get setupResetConfirmBody =>
      'Apaga detalhes de início de sessão guardados e repõe esta fonte.';

  @override
  String setupResetDone(String provider) {
    return '$provider repor';
  }

  @override
  String setupQuickStartDone(String provider) {
    return '$provider está pronto';
  }

  @override
  String get setupThirdPartyBadge => 'De terceiros';

  @override
  String get setupEmpty => 'Nenhuma fonte pode ser configurada neste momento.';

  @override
  String setupLoadFailed(String error) {
    return 'Não foi possível carregar a configuração da fonte: $error';
  }

  @override
  String setupStepRunning(String action) {
    return 'A executar $action…';
  }

  @override
  String get setupStepRun => 'Executar';

  @override
  String get setupFieldRequired => 'Este campo é obrigatório.';

  @override
  String get setupFieldInvalidPattern =>
      'O valor não corresponde ao formato exigido.';

  @override
  String get setupFieldHelpLink => 'Link de ajuda';

  @override
  String get setupCopy => 'Copiar';

  @override
  String get setupCopied => 'Copiado';

  @override
  String get setupCopyUrl => 'Copiar URL';

  @override
  String get setupOpenWebSignIn => 'Abrir início de sessão';

  @override
  String get setupWebLoginCancelled =>
      'O início de sessão foi cancelado. Pode tentar novamente a qualquer momento.';

  @override
  String get setupWebLoginUnavailable =>
      'O início de sessão na WebView da aplicação não está disponível neste anfitrião. Copie o URL para concluir externamente e depois continue.';

  @override
  String get setupDeviceCodeLabel => 'Código de verificação';

  @override
  String setupDeviceExpiresIn(int seconds) {
    return 'Expira em ${seconds}s';
  }

  @override
  String setupDevicePollInterval(int seconds) {
    return 'Verifica a cada ${seconds}s';
  }

  @override
  String get setupHostCapabilityOptional => 'Opcional';

  @override
  String get setupHostCapabilityCheck => 'Marcar este dispositivo';

  @override
  String get setupHostCapabilityGranted => 'Disponível neste dispositivo';

  @override
  String get setupHostCapabilityMissing => 'Não disponível neste dispositivo';

  @override
  String get setupChoiceRequired => 'Selecione uma opção para continuar.';

  @override
  String get setupRetry => 'Tentar novamente';

  @override
  String setupUseFallback(String mode) {
    return 'Mudar para $mode';
  }

  @override
  String get setupDone => 'Concluído';

  @override
  String get setupClose => 'Fechar';

  @override
  String get setupPreferences => 'Preferências';

  @override
  String get setupCapabilities => 'Capacidades';

  @override
  String get setupActiveMode => 'Método de início de sessão atual';

  @override
  String setupErrorCode(String code) {
    return 'Código de erro: $code';
  }

  @override
  String get setupStoredSecretsNotice =>
      'Palavras-passe e chaves de início de sessão vão diretamente para o armazenamento seguro neste dispositivo e nunca são escritas em ficheiros de definições simples.';

  @override
  String get setupRefresh => 'Atualizar';

  @override
  String get logsEmptyBody =>
      'A atividade de verificações de atualização, transferências e sincronizações aparece aqui.';

  @override
  String get logsUnavailable =>
      'Registos de atividade não estão disponíveis nesta ligação.';

  @override
  String get logsRefresh => 'Recarregar registos';

  @override
  String get logsTail => 'Carregar novos registos';

  @override
  String get logsCopy => 'Copiar registos';

  @override
  String get logsClear => 'Limpar registos';

  @override
  String get logsClearConfirmTitle => 'Limpar registos?';

  @override
  String get logsClearConfirmBody =>
      'Isto remove todas as mensagens de registo armazenadas na memória.';

  @override
  String get logsCancel => 'Cancelar';

  @override
  String logsCleared(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mensagens de registo',
      one: '1 mensagem de registo',
    );
    return 'Limpo $_temp0';
  }

  @override
  String logsCopied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mensagens de registo',
      one: '1 mensagem de registo',
    );
    return 'Copiado $_temp0';
  }

  @override
  String get logsLevelAll => 'Todas';

  @override
  String get logsLevelInfo => 'Informação e superior';

  @override
  String get logsLevelWarn => 'Avisos e erros';

  @override
  String get logsLevelError => 'Apenas erros';

  @override
  String get logsSearchHint => 'Filtrar por destino, mensagem ou campos';

  @override
  String logsStats(int buffered, int capacity) {
    return '$buffered de $capacity em buffer';
  }

  @override
  String logsDropped(int count) {
    return '$count descartado desde o último inquérito';
  }

  @override
  String get logsLoadFailed => 'Não foi possível carregar os registos';

  @override
  String get logsRetry => 'Tentar novamente';

  @override
  String get logsNoMatch => 'Nenhum registo corresponde aos filtros atuais';

  @override
  String get filterMagisk => 'Magisk';

  @override
  String get magiskTrackedHeader => 'Módulos Magisk rastreados';

  @override
  String get magiskInstalledHeader => 'Módulos instalados não rastreados';

  @override
  String get magiskNoTracked => 'Nenhum módulo Magisk rastreado.';

  @override
  String get magiskRefresh => 'Atualizar módulos instalados';

  @override
  String get magiskUnavailableTitle => 'Módulos instalados indisponíveis';

  @override
  String get magiskUnavailableBody =>
      'Módulos Magisk/KernelSU/APatch instalados só podem ser listados num dispositivo Android enraizado com um gestor de módulos. Módulos Magisk rastreados continuam a ser mostrados acima.';

  @override
  String get magiskInstalledEmpty => 'Nenhum módulo Magisk está instalado.';

  @override
  String get magiskAllInstalledTracked =>
      'Todos os módulos instalados já estão rastreados.';

  @override
  String get magiskInstalledOnDevice => 'Instalado';

  @override
  String get magiskEnabled => 'Ativado';

  @override
  String get magiskDisabled => 'Desativado';

  @override
  String get magiskPendingReboot => 'Reinício pendente';

  @override
  String get magiskRemoveMarked => 'Marcado para remoção';

  @override
  String get magiskNotTracked => 'Não monitorizado';

  @override
  String get trackingOptionsTitle => 'Preferências de atualização';

  @override
  String get trackingUnavailable =>
      'As preferências de atualização não estão disponíveis nesta ligação.';

  @override
  String get trackingLoadFailed =>
      'Não foi possível carregar as preferências de atualização';

  @override
  String get trackingNotTracked =>
      'Esta aplicação não está a ser monitorizada, por isso não tem preferências de atualização.';

  @override
  String trackingSaveFailed(String error) {
    return 'Não foi possível guardar: $error';
  }

  @override
  String get trackingPinTitle => 'Definir a versão atual manualmente';

  @override
  String get trackingPinBody =>
      'Se o UpgradeAll não conseguir ler corretamente a versão instalada desta aplicação, insira a versão que tem atualmente. O UpgradeAll irá compará-la ao procurar atualizações. Isto não impede as atualizações.';

  @override
  String get trackingPinLabel => 'Versão atual';

  @override
  String get trackingPinSet => 'Guardar versão';

  @override
  String get trackingPinClear => 'Usar versão detetada';

  @override
  String get trackingPinInvalid => 'Introduza uma versão sem espaços.';

  @override
  String get trackingEntryMissing =>
      'Não foi possível encontrar onde esta aplicação está monitorizada.';

  @override
  String get trackingBetaTitle => 'Incluir versões beta';

  @override
  String get trackingBetaBody =>
      'Também oferecer versões beta desta aplicação como atualizações.';

  @override
  String get trackingPrereleaseTitle => 'Incluir versões de pré-visualização';

  @override
  String get trackingPrereleaseBody =>
      'Também oferecer versões de pré-visualização (pré-lançamento) desta aplicação. As versões Beta e de pré-visualização são escolhidas separadamente.';

  @override
  String get trackingMaskTitle => 'Ignorar atualizações para esta aplicação';

  @override
  String get trackingMaskBody =>
      'Parar de oferecer atualizações para esta aplicação. Pode ativar isto novamente a qualquer momento.';

  @override
  String get trackingMaskInherited =>
      'As atualizações para esta aplicação são ignoradas devido a uma regra geral. Altere-a no editor de texto.';

  @override
  String get trackingTagsLabel => 'Etiquetas';

  @override
  String get trackingTagsHelp => 'Separe as etiquetas com vírgulas.';

  @override
  String get trackingNoteLabel => 'Nota';

  @override
  String get trackingSaveTagsNotes => 'Guardar etiquetas e nota';

  @override
  String get trackingOpenInEditor => 'Abrir no editor de texto';

  @override
  String trackingAdvancedFile(String path) {
    return 'As definições para $path foram personalizadas manualmente';
  }

  @override
  String get trackingAdvancedBody =>
      'Controlo simples está oculto para definições editadas manualmente. Altere-as no editor de texto.';

  @override
  String get discoverTitle => 'Descobrir aplicações';

  @override
  String get discoverReload => 'Recarregar';

  @override
  String get discoverSearchHint => 'Pesquisar aplicações nas suas fontes';

  @override
  String get discoverCategoryCoolapk => 'CoolApk';

  @override
  String get discoverTrack => 'Rastrear';

  @override
  String get discoverUntrack => 'Deixar de rastrear';

  @override
  String get discoverTrackedBadge => 'Rastreado';

  @override
  String discoverTracked(String name) {
    return 'A rastrear agora $name';
  }

  @override
  String discoverUntracked(String name) {
    return 'Parou de rastrear $name';
  }

  @override
  String discoverResultCount(int visible, int total) {
    return '$visible de $total aplicações';
  }

  @override
  String get discoverNoMatches => 'Nenhuma aplicação corresponde';

  @override
  String get discoverEmptyTitle => 'Ainda não há aplicações das suas fontes';

  @override
  String get discoverEmptyBody =>
      'Adicione e sincronize a fonte oficial de aplicações para explorar as suas aplicações.';

  @override
  String get discoverEmptyConfiguredBody =>
      'A fonte oficial está configurada, mas não foram encontradas apps. Sincronize-a e depois recarregue.';

  @override
  String get discoverUnavailableTitle => 'Não é possível navegar pelas fontes';

  @override
  String get discoverUnavailableBody =>
      'Esta ligação não consegue listar apps das suas fontes.';

  @override
  String get discoverLoadFailed =>
      'Não foi possível carregar apps das suas fontes';

  @override
  String get discoverOfficialTitle => 'Fonte oficial de apps';

  @override
  String get discoverOfficialBody =>
      'Adicione a fonte oficial da app UpgradeAll (DUpdateSystem/UpgradeAll-rules) e sincronize-a.';

  @override
  String get discoverOfficialConfigured => 'Adicionado';

  @override
  String get discoverOfficialAdd => 'Adicionar e sincronizar';

  @override
  String get discoverOfficialSync => 'Sincronizar';

  @override
  String discoverOfficialAdded(String alias) {
    return 'Adicionado e sincronizado $alias';
  }

  @override
  String discoverOfficialSynced(String alias) {
    return 'Sincronizado $alias';
  }

  @override
  String discoverOfficialSyncFailed(String alias, String error) {
    return 'Sincronização de $alias falhou: $error';
  }

  @override
  String get discoverRepoSynced => 'sincronizado';

  @override
  String get discoverRepoNotSynced => 'não sincronizado';

  @override
  String discoverRepoBranch(String branch) {
    return 'ramo $branch';
  }

  @override
  String discoverRepoBranchMismatch(String actual, String expected) {
    return 'Esta fonte está em $actual, mas está configurada para seguir $expected. Sincronize para mudar.';
  }

  @override
  String discoverRepoPackageCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count aplicações',
      one: '1 app',
    );
    return '$_temp0';
  }

  @override
  String discoverInvalidPackages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count apps não puderam ser lidas',
      one: '1 app não pôde ser lida',
    );
    return '$_temp0';
  }

  @override
  String get authorizePermission => 'Autorizar';

  @override
  String get permissionNameNetwork => 'Acesso à rede';

  @override
  String permissionNameNetworkHost(String host) {
    return 'Acesso à rede para $host';
  }

  @override
  String permissionNameSource(String source) {
    return 'Utilizar a fonte $source';
  }

  @override
  String permissionNameBridge(String bridge) {
    return 'Utilização da $bridge ponte';
  }

  @override
  String permissionNameOther(String id) {
    return 'Permissão $id';
  }

  @override
  String get permissionRequiredNetwork =>
      'Permissão de acesso à rede necessária';

  @override
  String permissionRequiredNamed(String names) {
    return 'Permissão necessária: $names';
  }

  @override
  String get permissionRequiredGeneric => 'Permissão necessária';

  @override
  String permissionRequiredTapToAuthorize(String summary) {
    return '$summary. Toque em Autorizar para rever e conceder.';
  }

  @override
  String get permissionRequiredDetailBody =>
      'Este pacote não pode ser verificado até que conceda a permissão em falta. Nada é concedido até confirmar.';

  @override
  String get authorizeAttention => 'Autorizar';

  @override
  String get summaryNeedsIntervention => 'Ação necessária';

  @override
  String summaryNeedsAttentionBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pacotes necessitam de atenção',
      one: '1 pacote necessita de atenção',
    );
    return '$_temp0';
  }

  @override
  String get autogenPasteUrlQuickFill => 'Cole o URL para preenchimento rápido';

  @override
  String get autogenSupportedSources => 'Adicionar de';

  @override
  String get autogenGithubSource => 'Projeto GitHub';

  @override
  String get autogenGitlabSource => 'Projeto GitLab';

  @override
  String get autogenCodebergSource => 'Projeto Codeberg';

  @override
  String get autogenGiteaSource => 'Projeto Gitea / Forgejo';

  @override
  String get autogenGitSource => 'Repositório Git (etiquetas / .zip)';

  @override
  String get autogenGitSourceBody =>
      'Acompanhar etiquetas Git remotas e transferir o código-fonte num ficheiro .zip';

  @override
  String get autogenGiteaHost => 'Host Gitea / Forgejo';

  @override
  String get autogenGitRemoteUrl => 'URL do repositório Git remoto';

  @override
  String get autogenGitRemoteUrlHelp =>
      'Suporta https://, http://, git://, ssh:// e git@host:owner/repo.git';

  @override
  String get autogenGitSourceIdOptional =>
      'ID da fonte para associar a chave SSH (opcional)';

  @override
  String get autogenGitIsolatedSshKeys =>
      'Utilizar apenas chaves SSH isoladas para esta fonte';

  @override
  String autogenForgeSourceBody(String forge) {
    return 'Acompanhar uma app Android publicada em $forge lançamentos';
  }

  @override
  String get autogenInstalledSourceTitle => 'Apps neste dispositivo';

  @override
  String get autogenInstalledSourceBody =>
      'Encontre apps instalados que o UpgradeAll pode manter atualizado, incluindo apps do F-Droid';

  @override
  String get autogenUrlLabel => 'URL do projeto';

  @override
  String get autogenUrlNotMatched =>
      'Este URL não corresponde a um projeto GitHub ou GitLab';

  @override
  String autogenForgeFormDescription(String forge) {
    return 'Introduza o $forge projeto e o nome do pacote Android da sua app.';
  }

  @override
  String get autogenPickInstalledApp => 'Escolha uma app instalada';

  @override
  String get autogenSearchInstalledApps => 'Pesquise por nome de app ou pacote';

  @override
  String get autogenIncludeSystemApps => 'Incluir apps do sistema';

  @override
  String get autogenNoInstalledApps =>
      'Nenhuma app instalada disponível. Pode digitar o nome do pacote manualmente.';

  @override
  String autogenOwnerLabel(String forge) {
    return '$forge proprietário';
  }

  @override
  String autogenRepositoryLabel(String forge) {
    return '$forge repositório';
  }

  @override
  String get autogenCheckRepository => 'Verificar';

  @override
  String get autogenRepoChecking => 'A verificar…';

  @override
  String get autogenRepoExists => 'O repositório existe';

  @override
  String get autogenRepoNotFound => 'Repositório não encontrado';

  @override
  String get autogenRepoCheckNeedsInput =>
      'Introduza primeiro o proprietário e o repositório';

  @override
  String get autogenRepoCheckFailed =>
      'Não foi possível verificar o repositório';

  @override
  String get autogenGitlabHost =>
      'Host GitLab (opcional, para alojamento próprio)';

  @override
  String get autogenDisplayNameOptional => 'Nome a mostrar (opcional)';

  @override
  String get autogenPreview => 'Pré-visualização';

  @override
  String get autogenInputIncomplete =>
      'Introduza o proprietário, o repositório e o nome do pacote Android.';

  @override
  String autogenPreviewSummary(int candidates, int skipped) {
    String _temp0 = intl.Intl.pluralLogic(
      candidates,
      locale: localeName,
      other: '$candidates aplicações para adicionar',
      one: '1 aplicação para adicionar',
      zero: 'Não existem novas aplicações para adicionar',
    );
    String _temp1 = intl.Intl.pluralLogic(
      skipped,
      locale: localeName,
      other: ' · $skipped não adicionado',
      zero: '',
    );
    return '$_temp0$_temp1';
  }

  @override
  String get backgroundLoading =>
      'A carregar definições de verificação em segundo plano…';

  @override
  String get backgroundAndroidOnly =>
      'Verificações periódicas em segundo plano e notificações estão disponíveis no Android.';

  @override
  String get backgroundInterval => 'Intervalo de verificação';

  @override
  String backgroundEveryHours(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: 'A cada $hours horas',
      one: 'A cada hora',
    );
    return '$_temp0';
  }

  @override
  String get backgroundWifiOnly => 'Apenas Wi-Fi';

  @override
  String get backgroundWifiOnlyBody =>
      'Realizar verificações em segundo plano apenas em redes não tarifadas.';

  @override
  String get backgroundChargingOnly => 'Apenas durante o carregamento';

  @override
  String get backgroundNotify => 'Notificar sobre atualizações';

  @override
  String get backgroundNotifyBody =>
      'Mostrar uma notificação quando uma verificação em segundo plano encontrar atualizações.';

  @override
  String get backgroundNotifications => 'Notificações';

  @override
  String get backgroundNotificationsAllowed => 'Permitidas';

  @override
  String get backgroundNotificationsBlocked => 'Bloqueadas';

  @override
  String get backgroundNotificationsAllowedBody =>
      'O UpgradeAll pode mostrar notificações de atualização e de descarregamento.';

  @override
  String get backgroundNotificationsBlockedBody =>
      'As notificações estão bloqueadas. As verificações em segundo plano continuam a ser feitas, mas nenhuma notificação é mostrada.';

  @override
  String get backgroundAllow => 'Permitir';

  @override
  String get backgroundWaiting => 'A aguardar…';

  @override
  String get backgroundRunNow => 'Verificar agora';

  @override
  String get backgroundRunNowBody =>
      'Executar uma única verificação de atualizações em segundo plano.';

  @override
  String get backgroundRunScheduled =>
      'Verificação em segundo plano agendada. Os resultados aparecerão como notificação.';

  @override
  String get backgroundRunUnavailable =>
      'As verificações em segundo plano não estão disponíveis nesta plataforma.';

  @override
  String backgroundLastCheck(int updates, int checked) {
    String _temp0 = intl.Intl.pluralLogic(
      updates,
      locale: localeName,
      other: 'Última verificação: $updates atualizações',
      one: 'Última verificação: 1 atualização',
      zero: 'Última verificação: sem atualizações',
    );
    String _temp1 = intl.Intl.pluralLogic(
      checked,
      locale: localeName,
      other: '$checked aplicações',
      one: '1 app',
    );
    return '$_temp0 em $_temp1';
  }

  @override
  String backgroundLastCheckFailed(String error) {
    return 'Falha na última verificação: $error';
  }

  @override
  String get installMethodTitle => 'Como instalar aplicações';

  @override
  String get installMethodSystem => 'Instalador do sistema';

  @override
  String get installMethodShizuku => 'Shizuku';

  @override
  String get installMethodRoot => 'Root';

  @override
  String get installMethodSystemBody =>
      'O Android pede-lhe para confirmar cada instalação.';

  @override
  String get installMethodShizukuBody =>
      'Instala sem premir confirmar, usando a aplicação Shizuku. Não é necessário root.';

  @override
  String get installMethodRootBody =>
      'Instala silenciosamente usando acesso root.';

  @override
  String get installShizukuNotReady =>
      'Shizuku está selecionado, mas ainda não está pronto.';

  @override
  String installShizukuNotReadyDetail(String detail) {
    return 'Shizuku está selecionado, mas ainda não está pronto: $detail';
  }

  @override
  String get installRootNotReady =>
      'Root está selecionado, mas o acesso root não está disponível. As instalações irão falhar até que o acesso root seja concedido.';

  @override
  String get installShizukuTitle => 'Shizuku';

  @override
  String get installRootTitle => 'Acesso root';

  @override
  String get installShizukuUnavailable =>
      'O estado do Shizuku não está disponível nesta plataforma.';

  @override
  String get installGrant => 'Conceder';

  @override
  String get statusReady => 'Pronto';

  @override
  String get statusPermissionRequired => 'Permissão necessária';

  @override
  String get statusPermissionDenied => 'Permissão negada';

  @override
  String get statusNotRunning => 'Não está em execução';

  @override
  String get statusAvailableLabel => 'Disponível';

  @override
  String get statusUnavailableLabel => 'Indisponível';

  @override
  String get shizukuReady => 'Shizuku está pronto.';

  @override
  String get shizukuReadyRoot => 'Shizuku está pronto (a executar como root).';

  @override
  String get shizukuPermissionDenied =>
      'A permissão do Shizuku foi negada. Permita o UpgradeAll na aplicação Shizuku.';

  @override
  String get shizukuPermissionRequired =>
      'Shizuku está em execução. Conceda permissão ao UpgradeAll para instalar com o Shizuku.';

  @override
  String get shizukuNotRunning =>
      'Shizuku está instalado mas não está em execução. Inicie o Shizuku e tente novamente.';

  @override
  String get shizukuNotInstalled => 'Shizuku não está instalado.';

  @override
  String get installAutoDelete =>
      'Apagar ficheiro descarregado após a instalação';

  @override
  String get installAutoDeleteBody =>
      'Apenas os ficheiros de instalação descarregados e guardados pelo UpgradeAll na sua própria cache de downloads são removidos, e apenas após uma instalação bem-sucedida.';

  @override
  String get deviceEdit => 'Editar dispositivo';

  @override
  String get deviceEditAction => 'Editar';

  @override
  String get deviceViewPackages => 'Ver aplicações';

  @override
  String get deviceAddressHelp =>
      'Introduza host:porta, tcp://host:porta ou http(s)://host:porta';

  @override
  String get deviceTokenLabel => 'Palavra-passe de acesso (opcional)';

  @override
  String get deviceTokenHelp =>
      'Apenas necessário se o outro dispositivo exigir uma palavra-passe. Guardada de forma segura neste dispositivo.';

  @override
  String get deviceTestConnection => 'Testar ligação';

  @override
  String get deviceInvalidAddress =>
      'Introduza um endereço de dispositivo válido, por exemplo tcp://192.168.1.20:7420.';

  @override
  String get deviceNameRequired => 'Introduza um nome de dispositivo.';

  @override
  String deviceConnectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count aplicações rastreadas',
      one: '1 aplicação rastreada',
      zero: 'nenhuma aplicação rastreada',
    );
    return 'Ligado: $_temp0.';
  }

  @override
  String get discoverBrowse => 'Navegar por aplicações a partir de fontes';

  @override
  String get discoverBrowseBody =>
      'Encontre aplicações nas fontes que adicionou e rastreie-as.';

  @override
  String get setupPermissionsGranted => 'Permissões concedidas';

  @override
  String setupPermissionsPending(int count) {
    return '$count permissões pendentes';
  }

  @override
  String deviceConnectedCountShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count aplicações rastreadas',
      one: '1 aplicação rastreada',
      zero: 'nenhuma aplicação rastreada',
    );
    return 'Ligado · $_temp0';
  }

  @override
  String deviceUnreachable(String reason) {
    return 'Não foi possível ligar: $reason';
  }

  @override
  String deviceUnreachableShort(String reason) {
    return 'Não foi possível ligar · $reason';
  }

  @override
  String get deviceUnknownError => 'erro desconhecido';

  @override
  String get deviceInvalidEndpointStatus => 'Endereço de dispositivo inválido.';

  @override
  String get deviceNotTested => 'Ainda não testado.';

  @override
  String get deviceNoPackages =>
      'Nenhuma aplicação rastreada neste dispositivo.';

  @override
  String get close => 'Fechar';

  @override
  String get save => 'Guardar';

  @override
  String get backupLocalSection => 'Fazer backup para um ficheiro';

  @override
  String get backupLocalBody =>
      'Guarda as suas definições, fontes, scripts personalizados e aplicações rastreadas. Palavras-passe, chaves de autenticação e outros segredos são mantidos em armazenamento seguro neste dispositivo e não são incluídos nos backups para sua segurança.';

  @override
  String get backupExport => 'Exportar backup';

  @override
  String get backupRestoreFile => 'Restaurar a partir de ficheiro';

  @override
  String get backupNeedsService =>
      'O backup não está disponível porque o serviço UpgradeAll não está ligado.';

  @override
  String get restoreNeedsService =>
      'A restauração não está disponível porque o serviço UpgradeAll não está ligado.';

  @override
  String get backupNothingToSave => 'Ainda não há nada para fazer backup.';

  @override
  String backupReadFailed(String error) {
    return 'Não foi possível ler as suas definições: $error';
  }

  @override
  String get backupExportCancelled => 'Exportação cancelada.';

  @override
  String get backupExportFailed => 'Exportação falhou.';

  @override
  String backupTextTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ficheiros',
      one: '1 ficheiro',
    );
    return 'Backup ($_temp0)';
  }

  @override
  String get backupTextNote =>
      'Escolher um ficheiro só está disponível no Android. Copie este texto de backup e guarde-o num local seguro.';

  @override
  String get backupPasteTitle => 'Colar backup';

  @override
  String get backupPasteHint =>
      'Cole o conteúdo de um ficheiro de backup do UpgradeAll';

  @override
  String get continueAction => 'Continuar';

  @override
  String get restoreCancelled => 'Restauração cancelada.';

  @override
  String get restoreOpenFailed =>
      'Não foi possível abrir o ficheiro de backup.';

  @override
  String get restoreConfirmTitle => 'Restaurar backup?';

  @override
  String restoreConfirmBody(String source, int count, String created) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ficheiros',
      one: '1 ficheiro',
    );
    return '$source contém $_temp0$created.\n\nO restauro substitui as definições correspondentes neste dispositivo. As definições que não estejam na cópia de segurança são mantidas.';
  }

  @override
  String restoreCreatedAt(String date) {
    return ' (criado $date)';
  }

  @override
  String get restoreAction => 'Restaurar';

  @override
  String get restoreSourceFile => 'O backup';

  @override
  String restoreSourceWebdav(String name) {
    return 'O backup WebDAV $name';
  }

  @override
  String restoreDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ficheiros',
      one: '1 ficheiro',
    );
    return 'Restaurado $_temp0.';
  }

  @override
  String restorePartial(int restored, int failed, String details) {
    String _temp0 = intl.Intl.pluralLogic(
      restored,
      locale: localeName,
      other: '$restored ficheiros',
      one: '1 ficheiro',
    );
    String _temp1 = intl.Intl.pluralLogic(
      failed,
      locale: localeName,
      other: '$failed falhou',
      one: '1 falhou',
    );
    return 'Restaurado $_temp0, $_temp1: $details';
  }

  @override
  String get backupInvalidEmpty => 'O ficheiro está vazio.';

  @override
  String get backupInvalidTooLarge =>
      'O ficheiro de backup é demasiado grande.';

  @override
  String get backupInvalidJson =>
      'Este não é um backup UpgradeAll válido (o ficheiro está danificado ou não é um backup).';

  @override
  String get backupInvalidFormat => 'Este não é um backup UpgradeAll válido.';

  @override
  String get backupInvalidNotBackup =>
      'Este ficheiro não é um backup UpgradeAll.';

  @override
  String backupInvalidVersion(String version) {
    return 'Este backup foi feito por uma versão mais recente do UpgradeAll (versão $version). Atualize o UpgradeAll e tente novamente.';
  }

  @override
  String get backupInvalidNoFiles => 'O backup não tem lista de ficheiros.';

  @override
  String get backupInvalidBadEntry => 'O backup contém conteúdo danificado.';

  @override
  String get backupInvalidEntryFields =>
      'O backup contém uma parte sem caminho ou conteúdo.';

  @override
  String backupInvalidPath(String path) {
    return 'O backup contém um ficheiro que não pertence às definições do UpgradeAll: $path';
  }

  @override
  String backupInvalidDuplicate(String path) {
    return 'O backup lista $path duas vezes.';
  }

  @override
  String get backupInvalidEmptyFiles => 'O backup não contém ficheiros.';

  @override
  String get webdavSection => 'WebDAV (armazenamento online)';

  @override
  String get webdavUnavailable =>
      'O backup WebDAV está disponível apenas na aplicação Android.';

  @override
  String get webdavUrl => 'Endereço do servidor';

  @override
  String get webdavPath => 'Pasta no servidor (opcional)';

  @override
  String get webdavFilename => 'Nome do ficheiro de backup';

  @override
  String get webdavUsername => 'Nome de utilizador (opcional)';

  @override
  String get webdavPassword => 'Palavra-passe (opcional)';

  @override
  String get webdavPasswordStored =>
      'Uma palavra-passe está guardada com segurança neste dispositivo. Deixe em branco para a manter.';

  @override
  String get webdavPasswordNotStored =>
      'Guardado de forma segura neste dispositivo.';

  @override
  String get webdavRemovePassword => 'Remover palavra-passe guardada';

  @override
  String get webdavUpload => 'Fazer backup para WebDAV';

  @override
  String get webdavRestore => 'Restaurar a partir do WebDAV';

  @override
  String get webdavList => 'Mostrar backups';

  @override
  String get webdavSaved => 'Definições do WebDAV guardadas.';

  @override
  String get webdavPasswordRemoved =>
      'Palavra-passe do WebDAV guardada removida.';

  @override
  String get webdavConnected => 'Ligado ao servidor WebDAV.';

  @override
  String get webdavConnectFailed =>
      'Não foi possível ligar ao servidor WebDAV.';

  @override
  String webdavUploaded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ficheiros',
      one: '1 ficheiro',
    );
    return 'Backup carregado ($_temp0).';
  }

  @override
  String get webdavUploadFailed => 'Falha no carregamento para WebDAV.';

  @override
  String get webdavDownloadFailed =>
      'Não foi possível descarregar o backup do WebDAV.';

  @override
  String get webdavListFailed =>
      'Não foi possível listar os backups do WebDAV.';

  @override
  String get webdavNoBackups =>
      'Não foram encontrados backups na pasta do WebDAV.';

  @override
  String webdavFoundBackups(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count backups encontrados. Toque num para restaurar.',
      one: '1 backup encontrado. Toque para restaurar.',
    );
    return '$_temp0';
  }

  @override
  String get configFileMakeConf => 'Definições gerais de atualização';

  @override
  String get configFileMakeConfBody =>
      'Atualizar canais, opções extra, espelhos e proxies';

  @override
  String get configFileMakeGlobals => 'Definições por defeito';

  @override
  String get configFileMakeGlobalsBody =>
      'Predefinições incorporadas usadas quando não alterou uma definição';

  @override
  String get configFileMakeDefaults => 'Definições por defeito';

  @override
  String get configFileMakeDefaultsBody =>
      'Predefinições fornecidas pelas definições por defeito selecionadas';

  @override
  String get configFileEnv => 'Definições do ambiente';

  @override
  String get configFileEnvBody =>
      'Definições extra passadas para downloads e scripts';

  @override
  String get configFileBashrc => 'Instalar scripts';

  @override
  String get configFileBashrcBody =>
      'Scripts que são executados enquanto uma aplicação está a ser preparada ou instalada';

  @override
  String get configFileEnvHook => 'Scripts de ambiente por aplicação';

  @override
  String get configFileEnvHookBody =>
      'Scripts que alteram definições para aplicações específicas';

  @override
  String get configFilePostsync => 'Scripts após sincronização';

  @override
  String get configFilePostsyncBody =>
      'Scripts que são executados após as fontes serem sincronizadas';

  @override
  String get configFileRepoPostsync =>
      'Scripts específicos de fonte após sincronização';

  @override
  String get configFileRepoPostsyncBody =>
      'Scripts que uma fonte executa depois de ser sincronizada';

  @override
  String get configFilePatch => 'Correcções';

  @override
  String get configFilePatchBody =>
      'Alterações personalizadas aplicadas às aplicações antes de instalar';

  @override
  String get configFilePackageMask => 'Aplicações ignoradas';

  @override
  String get configFilePackageMaskBody =>
      'Aplicações e versões que são ignoradas ao verificar actualizações';

  @override
  String get configFilePackageUnmask =>
      'Aplicações que deixaram de ser ignoradas';

  @override
  String get configFilePackageUnmaskBody =>
      'Aplicações que devem receber actualizações novamente mesmo que uma regra geral as ignore';

  @override
  String get configFileAcceptKeywords => 'Canais de actualização por aplicação';

  @override
  String get configFileAcceptKeywordsBody =>
      'Quais canais de lançamento cada aplicação aceita, como versões beta';

  @override
  String get configFilePackageUse => 'Opções por aplicação';

  @override
  String get configFilePackageUseBody =>
      'Opções que se aplicam apenas a aplicações específicas';

  @override
  String get configFilePackageEnv => 'Definições por aplicação';

  @override
  String get configFilePackageEnvBody =>
      'Ficheiros de definições usados apenas para aplicações específicas';

  @override
  String get configFilePackageLicense => 'Licenças por aplicação';

  @override
  String get configFilePackageLicenseBody =>
      'Quais licenças são aceites para aplicações específicas';

  @override
  String get configFileMirrors => 'Espelhos de download';

  @override
  String get configFileMirrorsBody => 'Servidores de download alternativos';

  @override
  String get configFileWorldBody =>
      'As aplicações que o UpgradeAll mantém atualizadas';

  @override
  String get configFileWorldSetsBody => 'Grupos de aplicações monitorizadas';

  @override
  String configFileSet(String name) {
    return 'Grupo de aplicações: $name';
  }

  @override
  String get configFileSetBody => 'Aplicações neste grupo';

  @override
  String get configFileReposConf => 'Fontes de apps';

  @override
  String get configFileReposConfBody =>
      'De onde são descarregadas as listas de aplicações';

  @override
  String get configFilePermissions => 'Permissões da fonte';

  @override
  String get configFilePermissionsBody =>
      'Quais permissões autorizou para fontes e scripts';

  @override
  String get configFileOther => 'Outro ficheiro de definições';

  @override
  String get configKeywordStable => 'Lançamentos estáveis';

  @override
  String get configKeywordBeta => 'Lançamentos Beta';

  @override
  String get configKeywordPrerelease => 'Lançamentos Preview';

  @override
  String get configKeywordAll => 'Todos os canais';

  @override
  String get configFeatureUserpriv =>
      'Executar builds com permissões limitadas';

  @override
  String get configFeatureTest => 'Executar testes de aplicações ao construir';

  @override
  String get configFeatureUnknownWarn => 'Avisar sobre opções desconhecidas';

  @override
  String get hookPhasePkgPretend => 'Antes de verificar uma instalação';

  @override
  String get hookPhasePkgSetup => 'Antes de preparar uma instalação';

  @override
  String get hookPhasePkgNofetch => 'Quando falta um download';

  @override
  String get hookPhaseSrcUnpack => 'Ao desempacotar';

  @override
  String get hookPhaseSrcPrepare => 'Ao preparar ficheiros';

  @override
  String get hookPhaseSrcInstall => 'Ao instalar ficheiros';

  @override
  String get hookPhasePkgPreinst => 'Pouco antes de instalar';

  @override
  String get hookPhasePkgPostinst => 'Logo após instalar';

  @override
  String get hookPhasePostsync => 'Após sincronizar fontes';

  @override
  String get hookPhaseRepoPostsync => 'Após sincronizar uma fonte';

  @override
  String hookErrors(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count erros',
      one: '1 erro',
    );
    return '$_temp0';
  }

  @override
  String get diagSeverityError => 'Erro';

  @override
  String get diagSeverityWarning => 'Aviso';

  @override
  String get diagSeverityInfo => 'Informação';

  @override
  String diagPosition(int line, int column) {
    return 'Linha $line, coluna $column';
  }

  @override
  String get configMessageUnknown =>
      'UpgradeAll reportou um problema com este ficheiro.';

  @override
  String get cfgMsgConfigAcceptKeywordsDescription =>
      'Quais canais de lançamento aceitar, como versões estáveis, beta ou de pré-visualização.';

  @override
  String get cfgMsgConfigAcceptLicenseDescription =>
      'Quais licenças são aceites.';

  @override
  String get cfgMsgConfigDistdirDescription =>
      'Pasta onde os ficheiros descarregados são armazenados.';

  @override
  String get cfgMsgConfigEmergeDefaultOptsDescription =>
      'Opções por defeito usadas ao instalar.';

  @override
  String get cfgMsgConfigFeaturesDescription =>
      'Opções extra que alteram como as instalações e compilações são executadas.';

  @override
  String get cfgMsgConfigFeaturesTestDescription =>
      'Executar os testes da aplicação durante a compilação.';

  @override
  String get cfgMsgConfigFeaturesUnknownFeaturesWarnDescription =>
      'Avisar quando uma opção não é reconhecida.';

  @override
  String get cfgMsgConfigFeaturesUserprivDescription =>
      'Executar compilações com permissões limitadas por segurança.';

  @override
  String get cfgMsgConfigGentooMirrorsDescription =>
      'Servidores alternativos usados para downloads.';

  @override
  String get cfgMsgConfigMakeoptsDescription =>
      'Quantos trabalhos podem ser executados ao mesmo tempo.';

  @override
  String get cfgMsgConfigNotesDescription =>
      'Uma nota pessoal anexada a uma aplicação rastreada.';

  @override
  String get cfgMsgConfigPortageLogdirDescription =>
      'Pasta onde os logs de compilação são armazenados.';

  @override
  String get cfgMsgConfigPortageTmpdirDescription =>
      'Pasta usada para ficheiros temporários durante a compilação.';

  @override
  String get cfgMsgConfigReposConfPriorityDescription =>
      'Quando as fontes se sobrepõem, ganha aquela com maior prioridade.';

  @override
  String get cfgMsgConfigReposConfSyncHooksOnlyOnChangeDescription =>
      'Executar scripts pós-sincronização apenas quando a fonte realmente mudou.';

  @override
  String get cfgMsgConfigTagsDescription =>
      'Etiquetas que adiciona às aplicações monitorizadas.';

  @override
  String get cfgMsgConfigUseDescription =>
      'Funcionalidades opcionais para ativar ou desativar.';

  @override
  String get cfgMsgConfigUseOrderDescription =>
      'A ordem em que as definições das funcionalidades são aplicadas.';

  @override
  String get cfgMsgHookApiEapplyUserDescription =>
      'Aplica os seus patches a uma aplicação.';

  @override
  String get cfgMsgHookApiGetterBuiltinDescription =>
      'Funções auxiliares integradas para scripts.';

  @override
  String get cfgMsgHookCtxAbortDescription => 'Interrompe a operação atual.';

  @override
  String get cfgMsgHookCtxHostHttpGetDescription =>
      'Transfere conteúdo de um endereço web.';

  @override
  String get cfgMsgHookCtxLogDescription =>
      'Escreve uma mensagem no registo de atividades.';

  @override
  String get cfgMsgHookCtxWorkDirDescription =>
      'A pasta onde o script está a trabalhar.';

  @override
  String get cfgMsgHookDisabledMarkerDescription =>
      'Marca um passo do script como desativado.';

  @override
  String get cfgMsgWorldPinVersionDescription =>
      'Uma versão que introduziu manualmente para comparar atualizações.';

  @override
  String get cfgMsgConfigDownloadAutoRetryMaxAttemptsDescription =>
      'Quantas vezes uma transferência falhada é tentada novamente.';

  @override
  String get cfgMsgConfigDownloadResumeDescription =>
      'Continuar transferências interrompidas em vez de reiniciar.';

  @override
  String get cfgMsgConfigDownloadRetryBackoffMsDescription =>
      'Quanto tempo esperar antes de tentar novamente uma transferência falhada.';

  @override
  String get cfgMsgConfigFetchcommandDescription =>
      'Comando personalizado usado para transferir ficheiros.';

  @override
  String get cfgMsgConfigResumecommandDescription =>
      'Comando personalizado usado para continuar transferências interrompidas.';

  @override
  String get cfgMsgConfigHttpProxyDescription =>
      'Servidor proxy usado para transferências HTTP.';

  @override
  String get cfgMsgConfigHttpsProxyDescription =>
      'Servidor proxy usado para transferências HTTPS.';

  @override
  String get cfgMsgConfigMirrorsDescription =>
      'Servidores de download alternativos.';

  @override
  String get cfgMsgConfigPackageAcceptKeywordsDescription =>
      'Canais de lançamento aceites para aplicações específicas.';

  @override
  String get cfgMsgConfigPackageEnvDescription =>
      'Definições usadas para aplicações específicas.';

  @override
  String get cfgMsgConfigPackageLicenseDescription =>
      'Licenças aceites para aplicações específicas.';

  @override
  String get cfgMsgConfigPackageMaskDescription =>
      'Aplicações e versões que são ignoradas ao verificar atualizações.';

  @override
  String get cfgMsgConfigPackageUnmaskDescription =>
      'Aplicações que recebem atualizações novamente.';

  @override
  String get cfgMsgConfigPackageUseDescription =>
      'Opções para aplicações específicas.';

  @override
  String get cfgMsgConfigPermissionsDescription =>
      'Permissões autorizadas para fontes e scripts.';

  @override
  String get cfgMsgConfigReposConfDescription =>
      'As fontes de aplicações de onde o UpgradeAll faz downloads.';

  @override
  String get cfgMsgConfigReposConfAdvancedAttributesNote =>
      'Esta fonte utiliza definições extras que só podem ser editadas como texto.';

  @override
  String get cfgMsgConfigReposConfBooleanDescription =>
      'Uma definição sim/não.';

  @override
  String get cfgMsgConfigSetsDescription =>
      'Grupos nomeados de aplicações rastreadas.';

  @override
  String get cfgMsgConfigWorldDescription =>
      'As aplicações que o UpgradeAll mantém atualizadas.';

  @override
  String get cfgMsgConfigWorldSetsDescription =>
      'Grupos de aplicações monitorizadas.';

  @override
  String get cfgMsgConfigAdvanced =>
      'Este ficheiro foi personalizado manualmente.';

  @override
  String get cfgMsgConfigAdvancedMember =>
      'Um ficheiro nesta pasta foi personalizado manualmente.';

  @override
  String get cfgMsgConfigAlwaysAdvancedHook =>
      'Scripts são sempre editados como texto.';

  @override
  String get cfgMsgConfigAlwaysAdvancedPatch =>
      'Patches são sempre editados como texto.';

  @override
  String get cfgMsgConfigConflict =>
      'Este ficheiro foi alterado noutro local. Recarregue-o antes de guardar.';

  @override
  String get cfgMsgConfigFeatureUnknown => 'Esta opção não é reconhecida.';

  @override
  String get cfgMsgConfigFeatureUserprivForced =>
      'Executar builds com permissões limitadas está sempre ativo.';

  @override
  String get cfgMsgConfigFeaturesUserprivLocked =>
      'Executar builds com permissões limitadas está sempre ativo.';

  @override
  String get cfgMsgConfigFormatVerificationFailed =>
      'O ficheiro não pôde ser limpo com segurança, por isso não foi alterado.';

  @override
  String get cfgMsgConfigInvalid => 'Esta definição não é válida.';

  @override
  String get cfgMsgConfigInvalidMakeopts =>
      'Introduza um número de tarefas paralelas, como 4.';

  @override
  String get cfgMsgConfigInvalidParams => 'O pedido não foi válido.';

  @override
  String get cfgMsgConfigInvalidPath =>
      'Esta localização do ficheiro não é válida.';

  @override
  String get cfgMsgConfigInvalidValueType => 'Este valor tem o tipo errado.';

  @override
  String get cfgMsgConfigIoError => 'O ficheiro não pôde ser lido ou escrito.';

  @override
  String get cfgMsgConfigLuaDisabled =>
      'As definições do script estão desativadas.';

  @override
  String get cfgMsgConfigMakeoptsNoTruncate =>
      'Um valor acima do máximo do deslizador é mantido tal como está.';

  @override
  String get cfgMsgConfigMissingPackageEnv =>
      'Um ficheiro de definições usado por uma aplicação está em falta.';

  @override
  String get cfgMsgConfigPackageEnvUnreadable =>
      'Um ficheiro de definições usado por uma aplicação não pôde ser lido.';

  @override
  String get cfgMsgConfigParseError =>
      'O ficheiro contém texto que não pôde ser compreendido.';

  @override
  String get cfgMsgConfigReadonlyFile => 'Este ficheiro não pode ser alterado.';

  @override
  String get cfgMsgConfigReadonlyVariable =>
      'Esta definição não pode ser alterada.';

  @override
  String get cfgMsgConfigSymlinkRejected =>
      'Não são permitidos links para outros ficheiros aqui.';

  @override
  String get cfgMsgConfigSyntaxError =>
      'Existe um erro de escrita neste ficheiro.';

  @override
  String get cfgMsgConfigTextStateInvalid =>
      'Esta lista contém algo que não pôde ser lido.';

  @override
  String get cfgMsgConfigUnexpectedAssignment =>
      'Existe uma definição inesperada aqui.';

  @override
  String get cfgMsgConfigUnexpectedExpression =>
      'Existe conteúdo inesperado aqui.';

  @override
  String get cfgMsgConfigUnexpectedFileKind =>
      'Este ficheiro não é do tipo esperado.';

  @override
  String get cfgMsgConfigUnexpectedSemicolon =>
      'Há um ponto e vírgula inesperado aqui.';

  @override
  String get cfgMsgConfigUnexpectedStatement =>
      'Há uma instrução inesperada aqui.';

  @override
  String get cfgMsgConfigUnexpectedTarget =>
      'Este item aponta para algo inesperado.';

  @override
  String get cfgMsgConfigUnknownReposConfAttribute =>
      'Esta configuração de fonte não é reconhecida.';

  @override
  String get cfgMsgConfigUnknownVariable =>
      'Esta configuração não é reconhecida.';

  @override
  String get cfgMsgConfigUnsupportedPath => 'Este ficheiro não é suportado.';

  @override
  String get diagPermissionNetwork =>
      'Esta aplicação precisa de acesso à internet para verificar atualizações. Permitir o acesso à rede para a sua fonte.';

  @override
  String get diagPermissionGeneric =>
      'Esta aplicação precisa de uma permissão que ainda não foi concedida.';

  @override
  String get diagSourceNotFound =>
      'A fonte de atualização não conseguiu encontrar esta aplicação.';

  @override
  String get diagSourceHttpError =>
      'A fonte de atualização não pôde ser alcançada ou devolveu um erro.';

  @override
  String get diagGeneric =>
      'O UpgradeAll detetou um problema ao verificar esta aplicação.';

  @override
  String get channelStable => 'Estável';

  @override
  String get channelBeta => 'Beta';

  @override
  String get channelPrerelease => 'Pré-visualização';

  @override
  String get severityCritical => 'Crítico';

  @override
  String get severityHigh => 'Elevado';

  @override
  String get severityMedium => 'Médio';

  @override
  String get severityLow => 'Baixo';

  @override
  String get logLevelTrace => 'TRACE';

  @override
  String get logLevelDebug => 'DEBUG';

  @override
  String get logLevelInfo => 'INFO';

  @override
  String get logLevelWarn => 'WARN';

  @override
  String get logLevelError => 'ERROR';

  @override
  String get autogenTitle => 'Adicionar apps automaticamente';

  @override
  String get autogenPreviewInstalled =>
      'Encontrar aplicações neste dispositivo';

  @override
  String get autogenRefreshFdroid => 'Atualizar catálogo F-Droid';

  @override
  String get autogenPreviewFdroid => 'Coincidir com F-Droid';

  @override
  String get autogenBridgeUnavailable =>
      'Adicionar aplicações automaticamente não está disponível nesta ligação.';

  @override
  String get autogenWorking => 'A trabalhar…';

  @override
  String autogenFdroidStatus(String source, int apps, int releases) {
    return 'Lista de aplicações F-Droid ($source): $apps aplicações, $releases versões';
  }

  @override
  String autogenCacheKey(String key) {
    return 'Catálogo guardado: $key';
  }

  @override
  String autogenScanStats(int seen, int returned, int system, int self) {
    return 'Verificado $seen aplicações, mantidas $returned, ignoradas $system aplicações do sistema e o UpgradeAll em si ($self)';
  }

  @override
  String get autogenCandidates => 'Pode ser adicionado';

  @override
  String get autogenSkipped => 'Ignorado';

  @override
  String get autogenDiagnostics => 'Problemas';

  @override
  String get autogenGithubSection => 'Gerar a partir de um repositório GitHub';

  @override
  String get autogenGithubOwner => 'Proprietário do GitHub';

  @override
  String get autogenGithubRepo => 'Repositório do GitHub';

  @override
  String get autogenAndroidPackage => 'Nome do pacote Android';

  @override
  String get autogenDisplayName => 'Nome a mostrar (opcional)';

  @override
  String get autogenPreviewGithub => 'Pré-visualizar aplicação GitHub';

  @override
  String get autogenGithubIncomplete =>
      'Preencha o proprietário, repositório e nome do pacote Android.';

  @override
  String get autogenFailed => 'Não foi possível adicionar aplicações.';

  @override
  String get autogenConfirmTitle => 'Adicionar estas aplicações?';

  @override
  String autogenTargetRepo(String repo) {
    return 'Guardado em: $repo';
  }

  @override
  String get apply => 'Adicionar';

  @override
  String get setupInstalledTitle => 'Configurar aplicações instaladas';

  @override
  String setupPreviewUnavailable(String error) {
    return 'Não foi possível carregar a lista de aplicações instaladas: $error';
  }

  @override
  String setupApplyFailed(String error) {
    return 'Não foi possível guardar a sua seleção: $error';
  }

  @override
  String get setupInstalledFallback => 'Instalado neste dispositivo';

  @override
  String get setupTrackSelected => 'Acompanhar aplicações selecionadas';

  @override
  String get setupApplying => 'A guardar…';

  @override
  String get migrationTitle => 'Importar da versão antiga';

  @override
  String get migrationFailed => 'Falha na importação da versão antiga';

  @override
  String get migrationPreparing =>
      'A preparar a base de dados da aplicação antiga';

  @override
  String get migrationNoDatabase => 'Nenhum dado da versão antiga encontrado';

  @override
  String get migrationAlreadyDone => 'A versão antiga já foi importada';

  @override
  String migrationImported(int count) {
    return 'Migração legada importada $count registos';
  }

  @override
  String migrationTrackedAfter(int count) {
    return '$count aplicações acompanhadas após a importação';
  }

  @override
  String migrationMissingDefinition(String id) {
    return 'Não foram encontradas informações da aplicação para $id';
  }

  @override
  String get migrationStart => 'Iniciar importação';

  @override
  String get migrationRunning => 'A importar…';

  @override
  String get migrationBridgeUnavailable =>
      'A importação da versão antiga não está disponível nesta ligação.';

  @override
  String get migrationReady =>
      'Transfira as aplicações que acompanhou no UpgradeAll 0.x.';

  @override
  String get migrationReports => 'Resultados da importação';

  @override
  String migrationReportImported(String message, int count) {
    return '$message • importado $count';
  }

  @override
  String migrationWarning(String message) {
    return 'Nota: $message';
  }

  @override
  String get taskInstallAndroidOnly =>
      'A instalação só está disponível na aplicação Android.';

  @override
  String get taskInstalling => 'A instalar…';

  @override
  String get taskChooseSaveLocation => 'Escolha onde guardar…';

  @override
  String get taskOpening => 'A abrir…';

  @override
  String get taskMoreInstallOptions => 'Mais opções de instalação';

  @override
  String get taskSaveTo => 'Guardar em…';

  @override
  String get taskOpenWith => 'Abrir com outra aplicação';

  @override
  String get taskWorking => 'A trabalhar…';

  @override
  String get taskInstall => 'Instalar';

  @override
  String get taskSaved => 'Guardado na localização escolhida.';

  @override
  String get taskModuleInstalled =>
      'Módulo instalado. Reinicie o seu dispositivo para ativá-lo.';

  @override
  String get taskInstalled => 'Instalado com sucesso.';

  @override
  String get taskOpened => 'Aberto com outra aplicação.';

  @override
  String get taskSaveCancelled => 'Guardar cancelado.';

  @override
  String get taskInstallCancelled => 'Instalação cancelada.';

  @override
  String get taskSaveFailed => 'Falha ao guardar';

  @override
  String get taskOpenFailed => 'Falha ao abrir';

  @override
  String get taskInstallFailed => 'Falha na instalação';

  @override
  String taskFailureDetail(String prefix, String detail) {
    return '$prefix: $detail';
  }

  @override
  String get show => 'Mostrar';

  @override
  String get hide => 'Ocultar';

  @override
  String get serverUnreachable =>
      'Não é possível alcançar o servidor. Verifique a ligação e tente novamente.';

  @override
  String get errorDetailHidden => 'Por favor, tente novamente.';

  @override
  String get autogenSkipDuplicate =>
      'Esta aplicação foi listada mais de uma vez.';

  @override
  String get discoverInvalidReason =>
      'Não foi possível ler a informação desta aplicação.';

  @override
  String get setupCapCheckUpdates => 'Verificar atualizações';

  @override
  String get setupCapDownload => 'Descarregar';

  @override
  String get setupCapDownloadFree => 'Descarregar aplicações gratuitas';

  @override
  String get setupCapDownloadPaid => 'Descarregar aplicações pagas';

  @override
  String get setupCapVersionHistory => 'Ver versões anteriores';

  @override
  String get setupCapHigherRateLimit => 'Limites de pedidos menores';

  @override
  String get setupCapPrivateProjects => 'Aceder a projetos privados';

  @override
  String get setupCapInstalledVersion => 'Ler a versão instalada';

  @override
  String get setupCapInstallModule => 'Instalar módulos';

  @override
  String get setupModeAnonymous => 'Sem iniciar sessão';

  @override
  String get setupModeAccount => 'Iniciado sessão com uma conta';

  @override
  String get setupModeToken => 'Chave de acesso';

  @override
  String get setupModeCookie => 'Início de sessão no navegador';

  @override
  String get setupModeWebLogin => 'Início de sessão na web';

  @override
  String get setupModeDispenser => 'Serviço de início de sessão partilhado';

  @override
  String get setupModeRoot => 'Utiliza acesso root';

  @override
  String get setupModeFallback => 'Backup de início de sessão';

  @override
  String get setupPrefDispenserUrl =>
      'Endereço do serviço de início de sessão partilhado';

  @override
  String get autogenSourceCache => 'cópia guardada';

  @override
  String get autogenSourceRefreshed => 'recém atualizado';

  @override
  String get autogenSourceStale => 'cópia guardada mais antiga';

  @override
  String get diagNotCheckedYet => 'Ainda não verificado';

  @override
  String get summaryNoTrackedApps => 'Nenhuma aplicação acompanhada ainda';

  @override
  String get diagnosticDetails => 'Detalhes';

  @override
  String get diagnosticCopyDetails => 'Copiar detalhes';

  @override
  String get backupTitle => 'Backup e restauração';

  @override
  String get backupEntryBody =>
      'Guarde as suas definições e aplicações acompanhadas num ficheiro ou num servidor WebDAV, ou restaure-as';

  @override
  String get permissionsTitle => 'Permissões';

  @override
  String permissionsSummaryPending(int count) {
    return '$count à espera da sua aprovação';
  }

  @override
  String permissionsSummaryAllGranted(int count) {
    return 'Todas $count permitido';
  }

  @override
  String get permissionsSummaryNone => 'Nada precisa de aprovação';

  @override
  String get permissionsIntro =>
      'As fontes e os scripts da aplicação pedem antes de usar a rede ou executar. Permita apenas o que confiar.';

  @override
  String get permissionsScriptsSection => 'Scripts da aplicação';

  @override
  String get permissionsSourcesSection => 'Fontes';

  @override
  String get permissionAllowNetworkBody =>
      'Permite que os scripts de atualização dentro das aplicações acedam à internet. Sem isto, essas aplicações não podem verificar novas versões.';

  @override
  String permissionConnectHost(String host) {
    return 'Ligar a $host';
  }

  @override
  String permissionUseSource(String name) {
    return 'Usar a fonte $name';
  }

  @override
  String permissionInstallPackage(String package) {
    return 'Instalar $package';
  }

  @override
  String get permissionHookPostsync => 'Executar scripts após sincronização';

  @override
  String get permissionHookRepoPostsync =>
      'Executar scripts do repositório após sincronização';

  @override
  String permissionBridge(String name) {
    return 'Usar a ligação $name';
  }

  @override
  String get permissionGrantAction => 'Permitir';

  @override
  String get permissionsEmpty => 'Nenhuma permissão foi solicitada.';

  @override
  String devicesCount(int count) {
    return '$count dispositivos';
  }

  @override
  String get settingsBackgroundNotifications => 'Fundo e notificações';

  @override
  String get settingsInstallation => 'Instalação';

  @override
  String backgroundSummaryEvery(String state, int hours) {
    return '$state · cada $hours h';
  }

  @override
  String get backgroundSummaryOn => 'Ativado';

  @override
  String get backgroundSummaryOff => 'Desativado';

  @override
  String get backgroundSummaryAndroidOnly => 'Disponível no Android';

  @override
  String get installerSystemName => 'Instalador do sistema';

  @override
  String get installerShizukuName => 'Shizuku';

  @override
  String get installerRootName => 'Root';

  @override
  String get permissionBannerGranted => 'Acesso à Internet permitido';

  @override
  String get permissionBannerManage => 'Toque para gerir permissões';

  @override
  String get errorGeneric => 'Algo correu mal. Por favor, tente novamente.';

  @override
  String errorRepositoryNotSynced(String repo) {
    return 'O repositório $repo ainda não foi sincronizado. Sincronize-o a partir de Descobrir aplicações e, depois, tente novamente.';
  }

  @override
  String get errorRepositoryNotSyncedUnknown =>
      'Um repositório ainda não foi sincronizado. Sincronize-o a partir de Descobrir aplicações e tente novamente.';

  @override
  String get errorRepoSyncGitUnavailable =>
      'O repositório não pôde ser descarregado porque o Git não está disponível neste dispositivo.';

  @override
  String get errorNetworkFailed =>
      'Não foi possível aceder à rede. Verifique a ligação e tente novamente.';

  @override
  String get errorGithubRateLimited =>
      'Limite da API do GitHub atingido. Adicione um token GitHub em Fontes ou tente novamente mais tarde.';

  @override
  String get errorSourceAuthRequired =>
      'A fonte de atualização requer autenticação. Verifique a sua conta ou token em Fontes.';

  @override
  String get errorInvalidProxy =>
      'O URL do proxy HTTP configurado é inválido. Verifique as suas definições de proxy.';

  @override
  String get errorTlsFailed =>
      'Falha na ligação segura (TLS/certificado). Verifique a sua rede, o relógio do sistema ou as definições de TLS.';

  @override
  String discoverSyncFailedBanner(String alias, String error) {
    return 'Não foi possível sincronizar $alias. $error';
  }

  @override
  String get discoverSyncFailedUnknown =>
      'A sincronização não foi concluída, por isso nenhuma aplicação foi descarregada. Tente novamente.';

  @override
  String get autogenApply => 'Adicionar todas as aplicações listadas';

  @override
  String autogenApplied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count aplicações adicionadas',
      one: '1 aplicação adicionada',
    );
    return '$_temp0';
  }

  @override
  String get autogenPackagesToWrite => 'Aplicações a adicionar:';

  @override
  String get autogenApplyAction => 'Adicionar';

  @override
  String autogenSkipCovered(String repo) {
    return 'Já fornecido por $repo. Pode acompanhar essa aplicação em vez disso.';
  }

  @override
  String get autogenSkipCoveredUnknown =>
      'Já fornecido por outra fonte. Pode acompanhar essa aplicação em vez disso.';

  @override
  String get autogenSkipOther => 'Ignorado';

  @override
  String get autogenOpenExisting => 'Abrir';

  @override
  String get autogenTrackFailed =>
      'Não foi possível acompanhar esta aplicação. Tente novamente.';

  @override
  String get fdroidRefreshNeedsPermission =>
      'Atualizar o catálogo F-Droid necessita de permissão para usar o F-Droid e ligar-se a f-droid.org.';

  @override
  String get autogenCandidatesTitle => 'Aplicações que pode adicionar';

  @override
  String get webSignInTitle => 'Iniciar sessão no UpgradeAll';

  @override
  String get webSignInBody =>
      'Introduza o token de acesso definido neste servidor.';

  @override
  String get webSignInTokenLabel => 'Token de acesso';

  @override
  String get webSignInTokenHint => 'Cole o token do seu servidor';

  @override
  String get webSignInTokenRequired =>
      'Por favor, introduza o token de acesso do servidor.';

  @override
  String get webSignInAction => 'Iniciar sessão';

  @override
  String get webSignOutAction => 'Terminar sessão';

  @override
  String get statusUnknown => 'Desconhecido';

  @override
  String get statusUnknownLine => 'Versão instalada desconhecida';

  @override
  String unknownStatusWithLatestLine(String latest) {
    return 'Mais recente $latest · versão instalada desconhecida';
  }

  @override
  String get sectionStatusUnknown => 'Estado desconhecido';

  @override
  String statusUnknownSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pacotes têm estado desconhecido',
      one: '1 pacote tem estado desconhecido',
    );
    return '$_temp0';
  }

  @override
  String get webStaleDataTitle => 'A mostrar dados guardados';

  @override
  String webStaleDataBody(String error) {
    return 'Não foi possível atualizar a partir do servidor. Toque para tentar novamente. $error';
  }

  @override
  String get webRetryAction => 'Tentar novamente';

  @override
  String get webSignInUnauthorized =>
      'Esse token não foi aceite. Verifique o token de acesso definido no servidor.';

  @override
  String get webSignInForbidden =>
      'Este servidor não permite ligações a partir do seu endereço de rede.';

  @override
  String get backupConfirmTitle => 'Restaurar backup?';

  @override
  String backupConfirmBody(String source, int count, String created) {
    return '$source contém $count ficheiros$created.\n\nO restauro substitui os ficheiros de definições correspondentes neste dispositivo. Os ficheiros que não estejam na cópia de segurança são mantidos.';
  }

  @override
  String backupConfirmCreated(String date) {
    return ' (criado $date)';
  }

  @override
  String backupConfirmLocalRecipes(int count) {
    return 'Ficheiros de pacotes locais ou gerados: $count';
  }

  @override
  String get backupConfirmScriptsWarning =>
      'Aviso: este backup inclui scripts que podem ser executados dentro do UpgradeAll:';

  @override
  String backupConfirmPermissions(int count) {
    return 'Concessões de permissões neste backup ($count):';
  }

  @override
  String get backupConfirmRestorePermissions =>
      'Restaurar também estas concessões de permissões';

  @override
  String get backupCancel => 'Cancelar';

  @override
  String get backupRestoreAction => 'Restaurar';

  @override
  String get backupSourceDefault => 'O backup';

  @override
  String backupWarningsTitle(int count) {
    return 'Notas ($count):';
  }

  @override
  String backupRestored(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ficheiros',
      one: '1 ficheiro',
    );
    return 'Restaurado $_temp0.';
  }

  @override
  String backupRestoredSkipped(int count, String skipped) {
    return 'Restaurado $count ficheiros. Ignorado: $skipped.';
  }

  @override
  String backupSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ficheiros',
      one: '1 ficheiro',
    );
    return 'Backup guardado ($_temp0).';
  }

  @override
  String backupTooLarge(int limit) {
    return 'O backup é demasiado grande para guardar ou restaurar (limite $limit MB).';
  }

  @override
  String get backupPermissionsNotRestored =>
      'As concessões de permissões não foram restauradas. As suas permissões atuais neste dispositivo foram mantidas.';

  @override
  String get backupFilePermissions => 'Concessões de permissões';

  @override
  String get backupFileSources => 'Definições da fonte da aplicação';

  @override
  String get backupFileTrackedApps => 'Aplicações rastreadas';

  @override
  String backupWarningItem(String file, String message) {
    return '$file: $message';
  }

  @override
  String get backupKeptCredentials =>
      'Mantidas as credenciais de início de sessão já guardadas neste dispositivo.';

  @override
  String get backupRemovedCredentials =>
      'Credenciais de início de sessão removidas porque os backups não incluem segredos. Pode ser necessário inseri-las novamente após a restauração.';

  @override
  String get backupPossibleSecret =>
      'Este ficheiro pode conter um token de acesso secreto. Mantenha o backup privado e mova o token para armazenamento seguro.';

  @override
  String get backupPortableSources =>
      'Localização guardada de uma aplicação ajustada para que este backup possa ser usado noutro dispositivo.';

  @override
  String get backupSkippedLink =>
      'Este link para outro ficheiro ou pasta não foi guardado.';

  @override
  String get backupSkippedBinary =>
      'Este ficheiro não foi guardado porque não é um ficheiro de texto.';

  @override
  String get backupWarningUnknown =>
      'Houve um problema com parte deste backup. Verifique as suas definições de backup e restauro.';

  @override
  String get backupUnknownDate => 'data desconhecida';

  @override
  String backupDateTime(String date, String time) {
    return '$date, $time';
  }

  @override
  String get backupListSeparator => ', ';

  @override
  String get backupSentenceSeparator => ' ';

  @override
  String get taskInstallUnverifiedTitle =>
      'Confirmar instalação não verificada';

  @override
  String get taskInstallUnverifiedBody =>
      'Este APK não tem uma soma de verificação publicada e não foi verificado como descarregado via HTTPS. Continue apenas se confiar na fonte.';

  @override
  String get taskInstallUnverifiedConfirm => 'Instalar na mesma';

  @override
  String get taskInstallErrorUnverifiedConfirmationRequired =>
      'É necessária confirmação porque este APK não tem soma de verificação e não foi verificado via HTTPS.';

  @override
  String get taskInstallErrorPlanMissing =>
      'Este download não pode ser instalado diretamente. Use “Abrir com outra aplicação” ou “Guardar em…”.';

  @override
  String get taskInstallErrorSha256Mismatch =>
      'O ficheiro descarregado falhou na verificação. Por favor, descarregue-o novamente.';

  @override
  String get taskInstallErrorArtifactMissing =>
      'O ficheiro descarregado já não está disponível. Por favor, descarregue-o novamente.';

  @override
  String get taskInstallErrorArtifactChanged =>
      'O ficheiro transferido mudou após a descarga. Por favor, transfira-o novamente.';

  @override
  String get taskInstallErrorTaskNotReady =>
      'Esta transferência já não está à espera de instalação.';

  @override
  String get taskInstallErrorPermissionRequired =>
      'Permita que o UpgradeAll instale aplicações desconhecidas nas definições do sistema e tente novamente.';

  @override
  String get taskInstallErrorPackageMismatch =>
      'Este APK não corresponde ao nome do pacote da aplicação monitorizada e foi bloqueado.';

  @override
  String get taskInstallErrorInvalidArtifact =>
      'O ficheiro transferido não é um pacote APK válido.';

  @override
  String get taskInstallErrorNoHandler =>
      'Nenhuma aplicação neste dispositivo consegue abrir este ficheiro.';

  @override
  String get taskInstallErrorRootUnavailable =>
      'O acesso root não está disponível. Escolha outro instalador nas Definições.';

  @override
  String get taskInstallErrorShizukuUnavailable =>
      'O Shizuku não está disponível ou não está autorizado. Abra o Shizuku ou escolha outro instalador nas Definições.';

  @override
  String get taskOpenWithoutPlanTitle => 'Abrir com outra aplicação?';

  @override
  String get taskOpenWithoutPlanBody =>
      'O UpgradeAll não consegue instalar este ficheiro diretamente. Pode tentar abri-lo com outra aplicação. Continue apenas se confiar na fonte.';

  @override
  String get taskOpenWithoutPlanConfirm => 'Abrir com outra aplicação';

  @override
  String get taskOpenCancelled => 'Abertura cancelada.';

  @override
  String get taskInstallPermissionTitle =>
      'Permita que o UpgradeAll instale aplicações';

  @override
  String get taskInstallPermissionBody =>
      'O Android precisa da sua permissão antes de o UpgradeAll poder instalar aplicações. Abra as definições e ative \"Permitir desta fonte\". Quando voltar, a instalação continuará.';

  @override
  String get taskInstallOpenPermissionSettings => 'Abrir definições';

  @override
  String get taskInstallPermissionStillDenied =>
      'O UpgradeAll ainda não tem permissão para instalar aplicações. Pode abrir as definições novamente ou guardar o ficheiro.';

  @override
  String get taskInstallPermissionSettingsFailed =>
      'Não foi possível abrir as definições do Android. Permita que o UpgradeAll instale aplicações desconhecidas nas definições do sistema e depois tente novamente.';

  @override
  String get setupReviewPermissions => 'Rever permissões';

  @override
  String get downloadAction => 'Descarregar';

  @override
  String updateCheckReadyToDownload(String version) {
    return 'Última versão $version está pronto para download';
  }

  @override
  String get updateCheckDownloadReady =>
      'Uma atualização está pronta para download';

  @override
  String get updateCheckUpToDate => 'Já está atualizado';

  @override
  String get updateCheckNoCandidates =>
      'Nenhuma versão para download encontrada';

  @override
  String permissionsRequiredCount(int count) {
    return '$count permissões necessárias';
  }

  @override
  String get submittedTask => 'Adicionado às suas tarefas.';

  @override
  String get permissionsGranted => 'Permissões concedidas';

  @override
  String updateChecksFailed(int failed, int total, String detail) {
    return 'Não foi possível verificar $failed de $total aplicações. $detail';
  }

  @override
  String get installAvailability => 'Outras formas de instalar';

  @override
  String get httpTimeoutTitle => 'Tempo de pedido excedido';

  @override
  String get httpTimeoutBody =>
      'Quanto tempo esperar por uma resposta de uma fonte. Experimente 60 segundos numa ligação lenta.';

  @override
  String get httpTimeoutUnit => 's';

  @override
  String get httpTimeoutInvalid => 'Pelo menos 1';

  @override
  String httpTimeoutSeconds(int seconds) {
    return '$seconds s';
  }

  @override
  String get sourcesAccess => 'Permissões e dispositivos';

  @override
  String get webdavSaveFailed =>
      'Não foi possível guardar as definições do WebDAV.';

  @override
  String get webSignInUnreachable =>
      'Não foi possível aceder ao servidor. Verifique se está a funcionar e tente novamente.';

  @override
  String get autogenPasteUrlBody =>
      'Preencha o formulário a partir de um link do GitHub ou GitLab';

  @override
  String get addPackageUnknownBody =>
      'Verifique o link ou adicione a aplicação de outra forma abaixo.';

  @override
  String get settingsNetworkTls => 'Servidor, rede e TLS';

  @override
  String get settingsNetworkTlsBody =>
      'Ordem de confiança do certificado, certificados CA personalizados e servidor RPC local';

  @override
  String get networkTlsTitle => 'Servidor, rede e TLS';

  @override
  String get tlsSectionTitle => 'TLS e certificados';

  @override
  String get tlsPriorityTitle => 'Ordem de confiança do certificado';

  @override
  String get tlsPriorityBody =>
      'Escolha se quer confiar primeiro nos certificados do sistema operativo (incluindo CAs privadas) ou nos certificados raiz incorporados.';

  @override
  String get tlsPrioritySystem => 'Sistema primeiro';

  @override
  String get tlsPriorityBuiltin => 'Incorporação primeiro';

  @override
  String get tlsExtraCaTitle => 'Certificados CA personalizados';

  @override
  String get tlsExtraCaBody =>
      'Adicione caminhos de ficheiros de certificados PEM ou DER confiáveis para pedidos HTTPS.';

  @override
  String get tlsExtraCaEmpty =>
      'Nenhum certificado CA personalizado configurado.';

  @override
  String get tlsExtraCaAdd => 'Adicionar caminho do certificado';

  @override
  String get tlsExtraCaAddTitle => 'Adicionar certificado CA personalizado';

  @override
  String get tlsExtraCaPathLabel => 'Caminho do ficheiro de certificado';

  @override
  String get tlsExtraCaPathHint => 'por exemplo /etc/ssl/certs/meu-ca.pem';

  @override
  String get tlsExtraCaPathInvalid =>
      'Introduza um caminho de ficheiro de certificado válido.';

  @override
  String get tlsSaveAction => 'Guardar definições TLS';

  @override
  String get tlsSaved => 'Definições TLS guardadas.';

  @override
  String get serverSectionTitle => 'Servidor RPC local';

  @override
  String get serverUnavailableNote =>
      'Os controlos do servidor RPC local estão disponíveis apenas quando em execução numa instância local do getter.';

  @override
  String serverStatusRunning(String address) {
    return 'A correr em $address';
  }

  @override
  String get serverStatusStopped => 'Parado';

  @override
  String get serverStartAction => 'Iniciar';

  @override
  String get serverStopAction => 'Parar';

  @override
  String get serverExposeTitle => 'Expor na rede local';

  @override
  String get serverExposeBody =>
      'Ouvir em todas as interfaces de rede (0.0.0.0) em vez de apenas localhost.';

  @override
  String get serverAdvancedToggle => 'Endereço avançado e token';

  @override
  String get serverBindLabel => 'Endereço de ligação (opcional)';

  @override
  String get serverBindHint => '127.0.0.1:7420 ou 0.0.0.0:7420';

  @override
  String get serverBindInvalid =>
      'Introduza um endereço host:porta válido (por exemplo 127.0.0.1:7420 ou [::1]:7420).';

  @override
  String get serverTokenLabel => 'Token de autenticação partilhado (opcional)';

  @override
  String get serverTokenHint => 'Deixe em branco para manter o token atual';

  @override
  String get serverTokenConfigured =>
      'Um token de autenticação partilhado está configurado.';

  @override
  String get serverTokenClear => 'Limpar token';

  @override
  String get serverAllowlistTitle => 'Restringir por lista de IPs permitidos';

  @override
  String get serverAllowlistBody =>
      'Aceitar apenas ligações RPC de endereços IP ou intervalos CIDR listados.';

  @override
  String get serverAllowlistEmpty => 'Nenhum IP permitido adicionado ainda.';

  @override
  String get serverAllowlistAdd => 'Adicionar IP ou sub-rede';

  @override
  String get serverAllowlistAddTitle => 'Adicionar IP ou CIDR permitido';

  @override
  String get serverAllowlistInputLabel => 'Endereço IP ou CIDR';

  @override
  String get serverAllowlistInputHint => '192.168.1.0/24 ou 10.0.0.5';

  @override
  String get serverAllowlistInvalid =>
      'Introduza um endereço IPv4/IPv6 válido ou intervalo CIDR.';

  @override
  String get serverSaveAction => 'Guardar definições do servidor';

  @override
  String get serverSaved => 'Definições do servidor guardadas.';

  @override
  String get serverSavedRestartNote =>
      'Definições do servidor guardadas. Reinicie o servidor para aplicar as alterações.';

  @override
  String get backupConfirmPreferences =>
      'Inclui preferências da aplicação (tema, idioma, tempo limite). Palavras-passe e tokens nunca são incluídos.';

  @override
  String get backupReplaceModeTitle => 'Substituir a configuração existente';

  @override
  String get backupReplaceModeBody =>
      'Remove ficheiros de configuração locais que não estão neste backup. Deixe desmarcado para combinar com segurança.';

  @override
  String get backupReplaceConfirmTitle =>
      'Substituir a configuração existente?';

  @override
  String get backupReplaceConfirmBody =>
      'Isto irá eliminar ficheiros de configuração locais que não estão presentes no backup. Palavras-passe e tokens não são afetados. Continuar?';

  @override
  String get backupReplaceConfirmAction => 'Substituir e restaurar';

  @override
  String backupRemovedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Removido $count ficheiros extra.',
      one: '1 ficheiro extra removido.',
    );
    return '$_temp0';
  }

  @override
  String get backupPreferencesRestored =>
      'Preferências da aplicação restauradas.';

  @override
  String get webdavDesktopPasswordNote =>
      'No ambiente de trabalho, a palavra-passe do WebDAV é mantida na memória apenas nesta sessão e nunca é incluída nos backups.';

  @override
  String get backupConfirmOtherPermission => 'Outra permissão';

  @override
  String get readyToInstall => 'Pronto para instalar';

  @override
  String get abiMismatchTitle => 'Arquitetura do pacote incorreta';

  @override
  String abiMismatchAndroid(String abi, String abis) {
    return 'Este pacote UpgradeAll não contém a biblioteca getter para a arquitetura deste dispositivo. Arquitetura do dispositivo: $abi (suportado: $abis). Faça o download do APK UpgradeAll para $abi, ou do APK universal.';
  }

  @override
  String abiMismatchLinux(String arch) {
    return 'Este pacote UpgradeAll não corresponde à arquitetura deste dispositivo, por isso o getter não pode iniciar. Arquitetura do dispositivo: $arch. Faça o download do UpgradeAll-$arch.AppImage.';
  }

  @override
  String get discoverAppsAction => 'Descobrir aplicações';

  @override
  String get sourcesManagementTooltip => 'Gerir fontes';

  @override
  String get libraryLastCheckedJustNow => 'Última verificação: agora mesmo';

  @override
  String libraryLastCheckedMinutes(int minutes) {
    return 'Última verificação: há $minutes min';
  }

  @override
  String libraryLastCheckedHours(int hours) {
    return 'Última verificação: há $hours h';
  }

  @override
  String get libraryLastCheckedNotYet => 'Ainda não verificado';

  @override
  String libraryInProgressHeader(int count) {
    return 'Em curso - $count';
  }

  @override
  String libraryUpdatesAvailableBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count atualizações disponíveis',
      one: '1 atualização disponível',
    );
    return '$_temp0';
  }

  @override
  String libraryUpToDateHeader(int count) {
    return 'Atualizadas - $count';
  }

  @override
  String libraryAllAppsHeader(int count) {
    return 'Aplicações - $count';
  }

  @override
  String libraryRecentTasksHeader(int count) {
    return 'Tarefas recentes - $count';
  }

  @override
  String get librarySortName => 'Ordenar: Nome';

  @override
  String get librarySortStatus => 'Ordenar: Estado';

  @override
  String get librarySortSource => 'Ordenar: Fonte';

  @override
  String get discoverSearchOrPasteHint =>
      'Pesquisar apps ou colar um URL do GitHub / GitLab / F-Droid';

  @override
  String get discoverDirectAddTitle => 'Adicionar a partir de URL ou ID colado';

  @override
  String get discoverDirectAddAction => 'Adicionar agora';

  @override
  String get discoverScanInstalledApps => 'Analisar aplicações instaladas';

  @override
  String get discoverStarredTitle => 'Repositórios com estrela';

  @override
  String get discoverStarredEmpty =>
      'Nenhum repositório com estrela encontrado.';

  @override
  String get discoverStarredLoadMore => 'Carregar mais';

  @override
  String get discoverStarredAdded => 'Adicionado';

  @override
  String get discoverStarredAdd => 'Adicionar';

  @override
  String discoverBindPatTitle(String provider) {
    return 'Associar conta $provider (PAT)';
  }

  @override
  String get discoverBindPatBody =>
      'Associe um token de acesso pessoal só de leitura para explorar repositórios com estrela e aumentar os limites da API.';

  @override
  String discoverBindPatRejectedBody(String provider) {
    return 'O token guardado foi rejeitado por $provider. Associe um novo PAT só de leitura.';
  }

  @override
  String get discoverBindPatButton => 'Associar PAT';

  @override
  String get discoverChangePatButton => 'Atualizar PAT';

  @override
  String discoverCreatePatLink(String provider) {
    return 'Criar token só de leitura em $provider';
  }

  @override
  String get discoverPatFieldLabel => 'Token de acesso pessoal (PAT)';

  @override
  String get discoverGitlabHostLabel => 'Servidor GitLab (opcional)';

  @override
  String get discoverGitlabHostHint => 'https://gitlab.com';

  @override
  String discoverPatSaved(String provider) {
    return 'Token de $provider guardado';
  }

  @override
  String get tokenScopesCheckButton => 'Ver permissões';

  @override
  String tokenScopesDialogTitle(String provider) {
    return 'Permissões do token $provider';
  }

  @override
  String get tokenScopesInfoTooltip => 'Mostrar IDs de âmbito brutos';

  @override
  String get tokenScopesRawIdsHeader => 'IDs de âmbito brutos';

  @override
  String get tokenScopesAccountLabel => 'Conta';

  @override
  String get tokenScopesTokenNameLabel => 'Nome do token';

  @override
  String get tokenScopesTokenKindLabel => 'Tipo de token';

  @override
  String get tokenScopesKindFineGrained => 'PAT granular';

  @override
  String get tokenScopesKindClassic => 'PAT clássico';

  @override
  String get tokenScopesKindGitlab => 'PAT GitLab';

  @override
  String get tokenScopesRateLimitLabel => 'Limite da API';

  @override
  String tokenScopesRateLimitValue(int remaining, int limit) {
    return '$remaining / $limit restantes';
  }

  @override
  String get tokenScopesExpiresLabel => 'Expira em';

  @override
  String get tokenScopesStatusLabel => 'Estado';

  @override
  String get tokenScopesStatusActive => 'Ativo';

  @override
  String get tokenScopesStatusRevoked => 'Revogado';

  @override
  String get tokenScopesStatusInactive => 'Inativo';

  @override
  String get tokenScopesPermissionsHeader => 'Permissões';

  @override
  String get tokenScopesStarredAccessGranted =>
      'Ler repositórios com estrela (verificado)';

  @override
  String get tokenScopesStarredAccessDenied =>
      'Acesso a repositórios com estrela não concedido';

  @override
  String get tokenScopesNoRawIds =>
      'Sem cabeçalhos OAuth Scope explícitos (token granular)';

  @override
  String get scopeDescReadApi => 'Acesso à API só de leitura';

  @override
  String get scopeDescApi => 'Acesso completo de leitura/escrita à API';

  @override
  String get scopeDescReadUser => 'Ler perfil do utilizador';

  @override
  String get scopeDescReadRepository => 'Ler conteúdo do repositório';

  @override
  String get scopeDescReadRegistry => 'Ler registo de contentores';

  @override
  String get scopeDescRepo =>
      'Controlo total de repositórios públicos e privados';

  @override
  String get scopeDescPublicRepo => 'Acesso a repositórios públicos';

  @override
  String get scopeDescReadOrg => 'Ler informações da organização';

  @override
  String get scopeDescReadPackages => 'Ler pacotes';

  @override
  String get scopeDescStarringRead => 'Ler repositórios com estrela';

  @override
  String get scopeDescPublicReadOnly =>
      'Acesso só de leitura a repositórios públicos';

  @override
  String get scopeDescOther => 'Outra permissão';

  @override
  String get sourceGroupAppStores => 'Lojas de aplicações';

  @override
  String get sourceGroupCodeHosting => 'Alojamento de código';

  @override
  String get copiedToClipboard => 'Copiado para a área de transferência';

  @override
  String get checkUpdates => 'Procurar atualizações';

  @override
  String get taskInstallOpenSettings => 'Abrir definições';

  @override
  String get libraryEmptyTitle => 'Ainda sem aplicações seguidas';

  @override
  String get unsavedChangesTitle => 'Alterações não guardadas';

  @override
  String get unsavedChangesBody =>
      'Pretende guardar as alterações antes de sair?';

  @override
  String get unsavedChangesSaveAndLeave => 'Guardar e sair';

  @override
  String get unsavedChangesDiscardAndLeave => 'Descartar e sair';

  @override
  String get unsavedChangesKeepEditing => 'Continuar a editar';

  @override
  String get sectionUnusedDependencies => 'Unused dependencies';

  @override
  String unusedDependenciesCount(int count) {
    return 'Unused dependencies ($count)';
  }

  @override
  String get unusedDependencySubtitle =>
      'Já não é necessário para nenhuma aplicação';

  @override
  String get uninstallAll => 'Uninstall all';

  @override
  String get uninstallAction => 'Uninstall';

  @override
  String get keepDependencyAction => 'Keep';

  @override
  String get uninstallAllConfirmTitle => 'Uninstall unused dependencies?';

  @override
  String uninstallAllConfirmBody(int count) {
    return 'Esta ação irá desinstalar $count dependências não utilizadas de que nenhuma aplicação instalada necessita.';
  }

  @override
  String uninstallDependencyDone(String name) {
    return 'Uninstalled $name';
  }

  @override
  String uninstallAllDone(int count) {
    return 'Dependências não utilizadas desinstaladas: $count';
  }

  @override
  String keepDependencyDone(String name) {
    return '$name mantido como instalado manualmente';
  }

  @override
  String get detailDependencies => 'Dependencies';

  @override
  String get detailRequiredBy => 'Required by';

  @override
  String get autoInstalledDependencyBadge =>
      'Instalado automaticamente como dependência';

  @override
  String get keepAsManualAction => 'Manter como instalado manualmente';

  @override
  String get dependencyMissing => 'Not installed';

  @override
  String get dependencyConflictTitle => 'Version dependency conflict';

  @override
  String get telegramSourceTitle => 'Fonte de canal do Telegram';

  @override
  String get telegramSourceSubtitle =>
      'Subscribe to public or joined private Telegram channels as software sources.';

  @override
  String get telegramModeMtprotoRecommended => 'Modo MTProto (Recomendado)';

  @override
  String get telegramModeAnonymousPublic => 'Modo público anônimo';

  @override
  String get telegramAnonymousModeDescription =>
      'Scrapes public https://t.me/s/<channel> without login. Supports update tracking, opening posts in Telegram, and extracting direct external download links. Direct Telegram attachment downloads and private channels require MTProto mode (Recommended).';

  @override
  String get telegramApiGuideTitle => 'How to get your own api_id & api_hash';

  @override
  String get telegramApiGuideSteps =>
      'UpgradeAll never bundles shared API credentials.\n1. Open https://my.telegram.org/apps and sign in with your Telegram phone number.\n2. Click \"API development tools\" and create an app (any title/short name, platform: Other/Desktop).\n3. Copy App api_id and App api_hash and paste them below (stored locally in encrypted credentials, never shared).';

  @override
  String get telegramApiGuideOpenPortal => 'Open my.telegram.org/apps';

  @override
  String get telegramApiIdLabel => 'App api_id';

  @override
  String get telegramApiHashLabel => 'App api_hash';

  @override
  String get telegramPhoneLabel =>
      'Telegram phone number (international format)';

  @override
  String get telegramSendCodeButton => 'Send login code';

  @override
  String get telegramLoginCodeLabel => 'Telegram login code';

  @override
  String get telegramVerifyCodeButton => 'Verify login code';

  @override
  String get telegramTwoFactorPasswordLabel => '2FA cloud password';

  @override
  String get telegramVerifyPasswordButton => 'Verify 2FA password';

  @override
  String get telegramSignOutButton => 'Sair';

  @override
  String get telegramMtprotoAuthorizedStatus =>
      'MTProto signed in (direct resumable downloads enabled)';

  @override
  String get telegramLoginCodeSent =>
      'Login code sent to your Telegram app. Enter it below.';

  @override
  String get telegramTwoFactorRequired =>
      'Two-step verification enabled. Enter your 2FA cloud password.';

  @override
  String get telegramMtprotoSignedIn => 'Telegram MTProto sign-in succeeded.';

  @override
  String get telegramMtprotoSignedOut => 'Signed out of Telegram MTProto.';

  @override
  String get telegramValidationApiIdRequired =>
      'Enter a valid positive integer App api_id from https://my.telegram.org/apps.';

  @override
  String get telegramValidationApiHashRequired =>
      'Enter your App api_hash from https://my.telegram.org/apps.';

  @override
  String get telegramValidationPhoneRequired =>
      'Enter your Telegram phone number in international format (e.g. +8613800138000).';

  @override
  String get telegramValidationCodeRequired =>
      'Enter the login code sent to your Telegram app.';

  @override
  String get telegramValidationPasswordRequired =>
      'Enter your Telegram 2FA cloud password.';

  @override
  String get telegramChannelInputLabel =>
      'Telegram Channel (@channel, t.me/<channel>, t.me/c/<id>)';

  @override
  String get telegramFileRegexLabel => 'Filename regex (optional)';

  @override
  String get telegramVersionRegexLabel => 'Version regex (optional)';

  @override
  String telegramDetectedPublicChannel(String channel) {
    return 'Detected public channel: $channel';
  }

  @override
  String telegramDetectedPrivateChannel(String channel) {
    return 'Detected private channel ($channel) — requires MTProto mode (Recommended)';
  }

  @override
  String get telegramUnsavedChangesTitle => 'Unsaved Telegram setup changes';

  @override
  String get telegramUnsavedChangesBody =>
      'You have unsaved input in the Telegram setup form. Leave without saving?';

  @override
  String get telegramUnsavedKeepEditing => 'Keep editing';

  @override
  String get telegramUnsavedDiscardAndExit => 'Discard and exit';

  @override
  String sourcesPlatformGroup(String platform, int count) {
    return 'Fontes para $platform ($count)';
  }

  @override
  String get sourcesAllPlatforms => 'Fontes de software';

  @override
  String get sourcesOtherPlatformRepositories =>
      'Repositórios para outras plataformas';

  @override
  String get discoverPlatformFilter => 'Filtrar por plataforma';

  @override
  String get discoverAllPlatforms => 'Todas as plataformas';

  @override
  String get syspkgTitle => 'Gestores de pacotes do sistema';

  @override
  String get syspkgDescription =>
      'Lê o software instalado diretamente das bases de dados locais e procura atualizações sem privilégios de administrador.';

  @override
  String get syspkgAllPlatforms => 'Todas as plataformas';

  @override
  String get syspkgDetected => 'Detetado';

  @override
  String get syspkgNotDetected => 'Não detetado';

  @override
  String get syspkgCheckUpdates => 'Procurar atualizações';

  @override
  String get syspkgSearch => 'Pesquisar pacotes instalados';

  @override
  String get syspkgUpdatesOnly => 'Apenas atualizações';

  @override
  String get syspkgNoManagers =>
      'Nenhum gestor de pacotes detetado neste dispositivo.';

  @override
  String get syspkgEmpty => 'Nenhum pacote correspondente.';

  @override
  String get syspkgInstall => 'Instalar';

  @override
  String get syspkgUpgrade => 'Atualizar';

  @override
  String get syspkgPackageName => 'Nome do pacote';

  @override
  String get syspkgScopeUser => 'Utilizador atual';

  @override
  String get syspkgScopeSystem => 'Todo o sistema';

  @override
  String get syspkgPermissionNotice =>
      'A operação começa sem privilégios de administrador. Se a permissão for negada, o sistema pedirá autorização.';

  @override
  String syspkgInstallPackage(String package) {
    return 'Instalar $package';
  }

  @override
  String syspkgUpgradePackage(String package) {
    return 'Atualizar $package';
  }

  @override
  String syspkgSuccess(String package) {
    return 'Operação concluída para $package.';
  }

  @override
  String syspkgSuccessElevated(String package, String method) {
    return 'Operação concluída para $package com autorização através de $method.';
  }

  @override
  String syspkgFailed(String package) {
    return 'A operação para $package falhou.';
  }

  @override
  String syspkgVersionUpdate(String current, String latest) {
    return '$current → $latest';
  }

  @override
  String syspkgInstalledVersion(String current) {
    return 'Instalado: $current';
  }

  @override
  String get syspkgFreeBsdPorts => 'Ports do FreeBSD';

  @override
  String get platformFreeBsd => 'FreeBSD';

  @override
  String get remoteHostsTitle => 'Anfitriões remotos';

  @override
  String get remoteHostsSubtitle =>
      'Procurar atualizações e executar dependências, transferências e instalações noutros computadores por SSH';

  @override
  String get remoteHostAdd => 'Adicionar anfitrião remoto';

  @override
  String get remoteHostEdit => 'Editar anfitrião remoto';

  @override
  String get remoteHostDelete => 'Eliminar anfitrião remoto';

  @override
  String get remoteHostsEmpty => 'Ainda não há anfitriões remotos';

  @override
  String get remoteHostLabel => 'Nome';

  @override
  String get remoteHostAddress => 'Anfitrião';

  @override
  String get remoteHostPort => 'Porta';

  @override
  String get remoteHostUser => 'Nome de utilizador';

  @override
  String get remoteHostCredential => 'Chave SSH';

  @override
  String get remoteHostCredentialDefault => 'Chaves SSH e agente predefinidos';

  @override
  String get remoteShellCommand => 'Comando de shell remoto personalizado';

  @override
  String get remoteShellCommandHint =>
      'Opcional. Qualquer comando que execute algo no anfitrião remoto, por exemplo: tailscale ssh user@host';

  @override
  String get remoteHostCacheDir => 'Diretório de cache remoto';

  @override
  String get remoteHostCacheDirHint =>
      'Opcional. Deixe vazio para usar o diretório de cache do sistema remoto';

  @override
  String get remoteHostDataDir => 'Diretório de dados do getter remoto';

  @override
  String get remoteOperation => 'Operação';

  @override
  String get remoteOpCheck => 'Procurar atualizações';

  @override
  String get remoteOpDeps => 'Ver dependências';

  @override
  String get remoteOpDepclean => 'Limpar dependências não utilizadas';

  @override
  String get remoteOpDownload => 'Transferir';

  @override
  String get remoteOpInstall => 'Instalar ou atualizar';

  @override
  String get remotePackageId => 'ID do pacote';

  @override
  String get remoteCustomArgs => 'Argumentos personalizados do getter';

  @override
  String get remoteCustomArgsHint =>
      'Opcional. Substitui a operação, por exemplo: app check category/package';

  @override
  String get remoteEphemeral =>
      'Remover depois o getter temporário do anfitrião remoto';

  @override
  String get remoteRun => 'Executar no anfitrião remoto';

  @override
  String get remoteResult => 'Resultado';

  @override
  String get remoteSave => 'Guardar';

  @override
  String get remoteCancel => 'Cancelar';

  @override
  String get diagDownloadIntegrityFailed =>
      'O ficheiro transferido falhou a verificação de integridade e foi descartado. Tente transferir novamente.';

  @override
  String get appimageTitle => 'AppImage';

  @override
  String get appimageDescription =>
      'Acompanhe os ficheiros AppImage neste computador, veja a versão e atualize-os substituindo o ficheiro. Não são necessárias permissões de administrador.';

  @override
  String get appimageAdd => 'Adicionar AppImage…';

  @override
  String get appimageFileTypeLabel => 'Ficheiros AppImage';

  @override
  String get appimageScan => 'Procurar novamente';

  @override
  String get appimageFound => 'Encontrados neste computador';

  @override
  String appimageScannedFolders(String dirs) {
    return 'Pastas verificadas: $dirs';
  }

  @override
  String get appimageNoFound =>
      'Não foram encontrados novos ficheiros AppImage nestas pastas. Use “Adicionar AppImage…” para escolher um em qualquer local.';

  @override
  String get appimageAddFound => 'Adicionar';

  @override
  String get appimageTracked => 'AppImages acompanhadas';

  @override
  String get appimageEmpty => 'Ainda não há AppImages acompanhadas.';

  @override
  String appimageVersion(String version) {
    return 'Versão: $version';
  }

  @override
  String get appimageUnknownVersion => 'Desconhecida';

  @override
  String appimageAdded(String name) {
    return '$name adicionada.';
  }

  @override
  String get appimageBindSource => 'Escolher origem';

  @override
  String appimageBoundTo(String source) {
    return 'Origem: $source';
  }

  @override
  String get appimageUnbound => 'Ainda sem origem escolhida';

  @override
  String get appimageSuggested =>
      'Preenchido com a informação de atualização guardada nesta AppImage.';

  @override
  String get appimageSourceKind => 'Tipo de origem';

  @override
  String get appimageKindGitea => 'Codeberg / Gitea / Forgejo';

  @override
  String get appimageKindPackage => 'Pacote numa origem adicionada';

  @override
  String get appimageKindUrl => 'Ligação de transferência direta';

  @override
  String get appimageOwner => 'Proprietário';

  @override
  String get appimageRepo => 'Repositório';

  @override
  String get appimageApiBaseUrl => 'URL base da API (opcional)';

  @override
  String get appimagePackageId => 'ID do pacote';

  @override
  String get appimageRepositoryId => 'ID da origem (opcional)';

  @override
  String get appimageUrl => 'Ligação de transferência do .AppImage';

  @override
  String get appimageInclude =>
      'Filtro de nome de ficheiro (expressão regular, opcional)';

  @override
  String get appimageSave => 'Guardar';

  @override
  String get appimageCancel => 'Cancelar';

  @override
  String get appimageUnbind => 'Remover origem';

  @override
  String get appimageCheck => 'Procurar atualizações';

  @override
  String get appimageCheckAll => 'Procurar atualizações de todas';

  @override
  String get appimageUpdate => 'Atualizar';

  @override
  String get appimageRemove => 'Deixar de acompanhar';

  @override
  String appimageUpdateAvailable(String version) {
    return 'Atualização disponível: $version';
  }

  @override
  String get appimageUpToDate => 'Atualizada';

  @override
  String appimageUpdated(String version) {
    return 'Atualizada para $version.';
  }

  @override
  String get appimageNoMatchingAsset =>
      'A origem não tem nenhum .AppImage para esta arquitetura.';

  @override
  String get appimageNotWritable =>
      'A pasta deste ficheiro não permite escrita, por isso não foi substituído.';

  @override
  String get appImageInstallTitle => 'Instalar o UpgradeAll?';

  @override
  String get appImageInstallBody =>
      'Está a executar o UpgradeAll diretamente a partir do ficheiro transferido. Instalá-lo para a sua conta de utilizador? Será copiado para a sua pasta pessoal de aplicações e adicionado ao menu de aplicações, e depois poderá atualizar-se sozinho. O ficheiro original fica onde está.';

  @override
  String get appImageInstallAction => 'Instalar';

  @override
  String get appImageInstallNotNow => 'Agora não';

  @override
  String get appImageInstallDontAskAgain => 'Não perguntar novamente';

  @override
  String get appImageInstalledTitle => 'O UpgradeAll está instalado';

  @override
  String get appImageInstalledBody =>
      'O UpgradeAll foi copiado para a sua pasta pessoal de aplicações e adicionado ao menu de aplicações. Abrir agora a cópia instalada?';

  @override
  String get appImageInstalledLaunch => 'Abrir a cópia instalada';

  @override
  String get appImageInstalledLater => 'Agora não';

  @override
  String appImageInstallFailed(String error) {
    return 'Não foi possível instalar o UpgradeAll: $error';
  }

  @override
  String get appImageUninstall => 'Remover a cópia instalada';

  @override
  String get appImageUninstallSubtitle =>
      'Remove o AppImage instalado, a sua entrada no menu de aplicações e o seu ícone';

  @override
  String get appImageUninstallBody =>
      'Isto remove o AppImage instalado, a sua entrada no menu de aplicações e o seu ícone. O ficheiro que transferiu originalmente não é eliminado.';

  @override
  String get appImageUninstallAction => 'Remover';

  @override
  String get appImageUninstalled =>
      'A cópia instalada do UpgradeAll foi removida';

  @override
  String get appImageUpdatedRestart =>
      'O UpgradeAll foi atualizado. Reinicie-o para usar a nova versão.';

  @override
  String get appImageUpdateNotWritable =>
      'Está disponível uma nova versão do UpgradeAll, mas a pasta onde se encontra não permite escrita, por isso não foi substituído.';

  @override
  String get appImageUpdateVerificationFailed =>
      'A atualização do UpgradeAll transferida falhou a verificação e não foi instalada.';

  @override
  String get syspkgRefreshMetadata => 'Sincronizar fontes';

  @override
  String syspkgRefreshConfirmTitle(String manager) {
    return 'Sincronizar $manager';
  }

  @override
  String syspkgRefreshSuccess(String manager) {
    return 'Metadados de $manager sincronizados.';
  }

  @override
  String syspkgRefreshSuccessElevated(String manager, String method) {
    return 'Metadados de $manager sincronizados com autorização através de $method.';
  }

  @override
  String syspkgRefreshFailed(String manager) {
    return 'Falha ao sincronizar metadados de $manager.';
  }

  @override
  String get syspkgScopeInstalled => 'Instalados';

  @override
  String get syspkgScopeAll => 'Todos disponíveis';

  @override
  String get syspkgSearchAll => 'Pesquisar todos os pacotes disponíveis';

  @override
  String get syspkgSearchAllPrompt =>
      'Introduza uma palavra-chave para pesquisar todos os pacotes disponíveis.';

  @override
  String get syspkgInstalledBadge => 'Instalado';

  @override
  String get settingsGetterDaemon => 'Serviço em segundo plano do getter';

  @override
  String get getterDaemonAutoStart => 'Iniciar o getter automaticamente';

  @override
  String get getterDaemonAutoStartBody =>
      'Inicia automaticamente o serviço em segundo plano do getter quando não está em execução. É a própria definição daemon.auto_start do getter.';

  @override
  String get webuiPort => 'Porta da interface web';

  @override
  String get webuiPortBody =>
      'Porta usada pelo iniciador da interface web do UpgradeAll. Predefinição: 6262.';

  @override
  String get webuiPortInvalid => 'Introduza uma porta entre 1 e 65535.';

  @override
  String get webuiPortUseDefault => 'Usar predefinição';

  @override
  String get getterDaemonNotRunning =>
      'O serviço em segundo plano do getter não está em execução';

  @override
  String get getterDaemonNotRunningBody =>
      'O início automático está desativado e não há nenhum daemon do getter em execução.';

  @override
  String get getterDaemonStartOnce => 'Iniciar uma vez';

  @override
  String get getterDaemonStartHint =>
      'Também pode executar getter daemon manualmente ou deixar um gestor de serviços como o systemd ou o launchd mantê-lo em execução.';

  @override
  String getterDaemonStartFailed(String error) {
    return 'Não foi possível iniciar o serviço em segundo plano do getter: $error';
  }

  @override
  String get uninstallSelf => 'Desinstalar o UpgradeAll';

  @override
  String get uninstallSelfSubtitle => 'Remove o UpgradeAll deste dispositivo';

  @override
  String get uninstallSelfTitle => 'Desinstalar o UpgradeAll?';

  @override
  String get uninstallSelfBody =>
      'O UpgradeAll será removido, juntamente com os seus atalhos do menu Iniciar e do ambiente de trabalho. Os seus dados são mantidos, a menos que opte por eliminá-los.';

  @override
  String get uninstallSelfDeleteData => 'Eliminar também os meus dados';

  @override
  String get uninstallSelfKeepDataHint =>
      'Definições, aplicações monitorizadas e ficheiros transferidos';

  @override
  String get uninstallSelfAction => 'Desinstalar';

  @override
  String uninstallSelfFailed(String error) {
    return 'Não foi possível desinstalar o UpgradeAll: $error';
  }

  @override
  String get windowsInstallTitle => 'Instalar o UpgradeAll?';

  @override
  String get windowsInstallBody =>
      'Está a executar o UpgradeAll fora do local onde foi instalado. Instalá-lo para a sua conta de utilizador? Será instalado na sua pasta de programas pessoal e adicionado ao menu Iniciar, e depois poderá atualizar-se sozinho. Não são necessários direitos de administrador.';

  @override
  String get windowsInstallAction => 'Instalar';

  @override
  String get windowsInstallNotNow => 'Agora não';

  @override
  String get windowsInstallDontAskAgain => 'Não perguntar novamente';

  @override
  String get windowsInstalling => 'A transferir o instalador do UpgradeAll…';

  @override
  String windowsInstallFailed(String error) {
    return 'Não foi possível instalar o UpgradeAll: $error';
  }

  @override
  String get windowsUpdatingRestart =>
      'O UpgradeAll vai fechar e instalar a atualização. Voltará a abrir quando a atualização terminar.';

  @override
  String get windowsUpdateVerificationFailed =>
      'A atualização do UpgradeAll transferida falhou a verificação e não foi instalada.';

  @override
  String get discoverStoreEmpty => 'Esta loja ainda não tem aplicações.';

  @override
  String discoverPatSet(String provider) {
    return 'O PAT do $provider está definido';
  }

  @override
  String get discoverRemovePatButton => 'Remover PAT';

  @override
  String get discoverCategoryWindowsApps => 'Aplicações Windows';

  @override
  String get discoverCategoryMacosApps => 'Aplicações macOS';

  @override
  String platformPackageEscalatedNotice(String method) {
    return 'Concluído com autorização de administrador do sistema ($method).';
  }

  @override
  String get selfInstallManagedExternally =>
      'Gerido por um gestor de pacotes externo; a autoinstalação está desativada';

  @override
  String get uninstallSelfLinuxBody =>
      'O UpgradeAll, a sua entrada no menu e o seu ícone serão removidos. Os seus dados são mantidos, a menos que opte por eliminá-los.';

  @override
  String get uninstallSelfMacBody =>
      'O UpgradeAll será movido para o Lixo. Os seus dados são mantidos, a menos que opte por eliminá-los.';

  @override
  String get uninstallSelfAndroidBody =>
      'O Android vai pedir confirmação antes de desinstalar o UpgradeAll.';

  @override
  String get uninstallSelfAndroidDataNote =>
      'No ecrã seguinte, pode escolher se quer manter os dados do UpgradeAll.';

  @override
  String get clearCache => 'Limpar cache';

  @override
  String clearCacheSubtitle(String size) {
    return 'Tamanho da cache: $size';
  }

  @override
  String get clearCacheSubtitleUnknown =>
      'Liberta espaço usado por ficheiros temporários';

  @override
  String clearCacheDone(String size) {
    return 'Cache limpa. Tamanho da cache: $size';
  }

  @override
  String clearCacheFailed(String error) {
    return 'Não foi possível limpar a cache: $error';
  }

  @override
  String get settingsTelemetry => 'Diagnóstico e relatórios de falhas';

  @override
  String get settingsTelemetryBody =>
      'Enviar dados de utilização, dados de desempenho e relatórios de falhas para ajudar a melhorar o UpgradeAll';

  @override
  String get settingsTelemetrySaveFailed =>
      'Não foi possível alterar a definição de diagnóstico e relatórios de falhas';

  @override
  String get addFromPerforce => 'Add from Perforce';

  @override
  String get addFromPerforceBody =>
      'Track depot files, changelists, or labels via p4 CLI or Swarm';

  @override
  String get perforceP4PortLabel => 'Server address (P4PORT)';

  @override
  String get perforceP4PortHint => 'e.g. ssl:perforce.company.com:1666';

  @override
  String get perforceUsernameLabel => 'Perforce username (optional)';

  @override
  String get perforceUnicodeServerLabel => 'Unicode server (UTF-8)';

  @override
  String get perforceUnicodeServerSubtitle =>
      'Set P4CHARSET=utf8 when connecting to a Unicode-enabled server';

  @override
  String get perforceClientLabel => 'Workspace / client name (optional)';

  @override
  String get perforceSslFingerprintLabel => 'SSL fingerprint (optional)';

  @override
  String get perforceSwarmUrlLabel => 'P4 Code Review (Swarm) URL (optional)';

  @override
  String get perforceSwarmUrlHint => 'e.g. https://swarm.company.com';

  @override
  String get perforceP4PathLabel => 'Custom p4 CLI path (optional)';

  @override
  String get perforceAuthNote =>
      'On desktop, existing \'p4 login\' tickets are reused automatically. To save a password or ticket (or use Swarm on Android), bind a credential to this instance in Credentials.';

  @override
  String get perforceTestConnection => 'Test connection';

  @override
  String get perforceTestingConnection => 'Testing...';

  @override
  String get perforceManageCredentials => 'Manage credentials';

  @override
  String get perforceNeedPortOrSwarm =>
      'Enter at least a P4PORT server address or a Swarm URL.';

  @override
  String get perforceInstanceLabel => 'Perforce instance';

  @override
  String get perforceNoInstancesTitle => 'No Perforce instances configured';

  @override
  String get perforceNoInstancesBody =>
      'Add a Perforce server or Swarm URL first, then return here to track a depot file, changelist, or label.';

  @override
  String get perforceConfigureInstance => 'Configure instance';

  @override
  String get perforcePackageNameLabel => 'Package display name (optional)';

  @override
  String get perforceTrackModeLabel => 'Tracking mode';

  @override
  String get perforceModeFile => 'Single file (revision)';

  @override
  String get perforceModeChanges => 'Directory / stream (changelists)';

  @override
  String get perforceModeLabels => 'Labels (releases)';

  @override
  String get perforceDepotPathLabel => 'Depot path';

  @override
  String get perforceDepotPathHintFile => 'e.g. //depot/main/tools/app.exe';

  @override
  String get perforceDepotPathHintDir => 'e.g. //depot/main/...';

  @override
  String get perforceVersionFileLabel => 'Version file path (optional)';

  @override
  String get perforceVersionFileHint => 'e.g. //depot/main/VERSION';

  @override
  String get perforceArtifactPathLabel =>
      'Artifact path to download (optional)';

  @override
  String get perforceLabelPatternLabel => 'Label pattern';

  @override
  String get perforceLabelPatternHint => 'e.g. release-*';

  @override
  String get perforceArchiveZipLabel => 'Download directory as ZIP archive';

  @override
  String get perforceTransportLabel => 'Transport';

  @override
  String get perforceTransportAuto => 'Auto (p4 CLI, fallback to Swarm)';

  @override
  String get perforceTransportCli => 'p4 CLI';

  @override
  String get perforceTransportSwarm => 'Swarm HTTP API';

  @override
  String get perforcePreviewButton => 'Preview candidates';

  @override
  String get perforceSaveButton => 'Save & track package';

  @override
  String get perforceNoCandidates => 'No matching candidates found.';

  @override
  String perforceSavedMessage(String packageId) {
    return 'Saved Perforce package $packageId';
  }

  @override
  String get releaseFilesTitle => 'Release files';

  @override
  String get releaseFileManualOnly => 'Manual selection only';

  @override
  String get releaseFileSelected => 'Selected';
}

/// The translations for Portuguese, as used in Brazil (`pt_BR`).
class AppLocalizationsPtBr extends AppLocalizationsPt {
  AppLocalizationsPtBr() : super('pt_BR');

  @override
  String get appTitle => 'UpgradeAll';

  @override
  String get navUpdates => 'Atualizações';

  @override
  String get navLibrary => 'Biblioteca';

  @override
  String get navTasks => 'Tarefas';

  @override
  String get navSources => 'Fontes';

  @override
  String get settings => 'Configurações';

  @override
  String get addPackage => 'Adicionar app';

  @override
  String updatesAvailable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count atualizações disponíveis',
      one: '1 atualização disponível',
      zero: 'Todos os aplicativos estão atualizados',
    );
    return '$_temp0';
  }

  @override
  String get updateAll => 'Atualizar tudo';

  @override
  String updateSelected(int count) {
    return 'Atualizar ($count)';
  }

  @override
  String get selectPackages => 'Selecionar apps';

  @override
  String get selectAll => 'Selecionar todos';

  @override
  String get cancelSelection => 'Cancelar seleção';

  @override
  String selectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count selecionado',
      zero: 'Selecionar apps',
    );
    return '$_temp0';
  }

  @override
  String get needsPermissions => 'Precisa de permissões';

  @override
  String get needsPermissionsBody =>
      'Atualizar tudo ignora estes. Marque-os para incluí-los.';

  @override
  String permissionNew(String names) {
    return 'Novas permissões: $names';
  }

  @override
  String get freeNetworkPermission => 'Acesso à internet para scripts de app';

  @override
  String get autoSelected => 'Selecionado automaticamente por Atualizar tudo';

  @override
  String get checking => 'Verificando…';

  @override
  String get queued => 'Na fila';

  @override
  String get downloading => 'Baixando';

  @override
  String get installing => 'Instalando';

  @override
  String get waitingUser => 'Confirmar instalação';

  @override
  String get done => 'Concluído';

  @override
  String get failed => 'Falhou';

  @override
  String get cancelled => 'Cancelado';

  @override
  String percent(int value) {
    return '$value%';
  }

  @override
  String progressBytes(String current, String total) {
    return '$current / $total';
  }

  @override
  String get checkForUpdates => 'Verificar atualizações';

  @override
  String get sectionAvailable => 'Atualizações disponíveis';

  @override
  String get sectionPinned => 'Fixado';

  @override
  String get sectionAttention => 'Precisa de atenção';

  @override
  String get sectionUpToDate => 'Atualizado';

  @override
  String summaryNotInstalled(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pacotes não instalados',
      one: '1 pacote não instalado',
    );
    return '$_temp0';
  }

  @override
  String get updateStatusUnknown => 'Status desconhecido';

  @override
  String summaryUnknown(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pacotes com status desconhecido',
      one: '1 pacote com status desconhecido',
    );
    return '$_temp0';
  }

  @override
  String showUpToDate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mostrar $count pacotes atualizados',
      one: 'Mostrar 1 pacote atualizado',
    );
    return '$_temp0';
  }

  @override
  String get getterUnavailable =>
      'Não foi possível carregar sua lista de aplicativos';

  @override
  String get startupDiagnostics => 'Problemas de inicialização';

  @override
  String get setUpInstalledApps => 'Configurar aplicativos instalados';

  @override
  String get setUpInstalledAppsBody =>
      'Escolher aplicativos instalados para o UpgradeAll rastrear';

  @override
  String get importLegacy => 'Importar do UpgradeAll 0.x';

  @override
  String get importLegacyBody =>
      'Restaurar aplicativos rastreados e revisar relatórios de migração';

  @override
  String get legacyRecoveryNote =>
      'Seu antigo banco de dados e preferências ainda estão neste dispositivo. Reveja as permissões das fontes, faça login novamente e digite novamente sua senha do WebDAV. A instalação automática e as configurações personalizadas de download não foram migradas.';

  @override
  String get searchPackages => 'Buscar aplicativos';

  @override
  String get filterAll => 'Todos';

  @override
  String get filterUpdates => 'Atualizações';

  @override
  String get filterPinned => 'Fixado';

  @override
  String get filterNetwork => 'Rede';

  @override
  String get filterNotInstalled => 'Não instalado';

  @override
  String get platformFilter => 'Plataforma';

  @override
  String get platformOther => 'Outro';

  @override
  String get localDevice => 'Este dispositivo';

  @override
  String get remoteDeviceOffline => 'Offline';

  @override
  String get libraryEmpty => 'Nenhum aplicativo corresponde';

  @override
  String get libraryEmptyBody =>
      'Tente outro filtro ou adicione um aplicativo.';

  @override
  String installedVersionLine(String installed, String latest) {
    return '$installed instalado • $latest disponível';
  }

  @override
  String upToDateLine(String installed) {
    return '$installed instalado • atualizado';
  }

  @override
  String noCandidatesLine(String installed) {
    return '$installed instalado • nenhuma versão mais recente encontrada';
  }

  @override
  String get notInstalledLine => 'Não instalado';

  @override
  String get versionUnknown => 'desconhecido';

  @override
  String get statusAvailable => 'Atualização disponível';

  @override
  String get statusUpToDate => 'Atualizado';

  @override
  String get statusNoCandidates => 'Nenhuma versão mais recente encontrada';

  @override
  String get statusNotInstalled => 'Não instalado';

  @override
  String pinnedTo(String version) {
    return 'Fixado em $version';
  }

  @override
  String get installedLabel => 'Instalado';

  @override
  String get latestLabel => 'Último';

  @override
  String get packageIdLabel => 'Nome do pacote do aplicativo';

  @override
  String get detailChangelog => 'Novidades';

  @override
  String get detailVersions => 'Versões';

  @override
  String get detailSources => 'Fontes';

  @override
  String get detailDiagnostics => 'Coisas para verificar';

  @override
  String get detailSecurity => 'Avisos de segurança';

  @override
  String get noAdvisories => 'Nenhum aviso conhecido para a versão instalada';

  @override
  String get networkAccessRequired => 'Acesso à rede necessário';

  @override
  String get update => 'Atualizar';

  @override
  String get checkUpdate => 'Verificar atualização';

  @override
  String get pinVersion => 'Fixar versão';

  @override
  String get unpinVersion => 'Desfazer fixação';

  @override
  String get pinDialogTitle => 'Fixar em uma versão';

  @override
  String get pinDialogBody =>
      'O UpgradeAll não sugerirá versões mais recentes do que a fixada.';

  @override
  String noUpdateTask(String status) {
    return 'Nenhuma atualização é necessária agora.';
  }

  @override
  String get selectPackage => 'Selecione um aplicativo para ver os detalhes';

  @override
  String get tasksEmpty => 'Nenhuma tarefa';

  @override
  String get tasksEmptyBody =>
      'Downloads e instalações iniciados a partir de Atualizações aparecem aqui.';

  @override
  String get tasksUnavailable => 'As tarefas não estão disponíveis no momento';

  @override
  String get tasksActive => 'Ativo';

  @override
  String get tasksFinished => 'Concluído';

  @override
  String get cancel => 'Cancelar';

  @override
  String get pause => 'Pausar';

  @override
  String get resume => 'Retomar';

  @override
  String get retry => 'Tentar novamente';

  @override
  String get clearFinished => 'Limpar concluídos';

  @override
  String get sourcesRepositories => 'Fontes do aplicativo';

  @override
  String get sourcesRepositoriesBody =>
      'Quando o mesmo aplicativo vem de várias fontes, a fonte listada mais acima tem prioridade.';

  @override
  String priority(int value) {
    return 'Prioridade $value';
  }

  @override
  String get sourcesProviders => 'Tipos de fonte';

  @override
  String get sourcesProvidersBody =>
      'Os tipos de sites e serviços que o UpgradeAll pode verificar atualizações.';

  @override
  String get sourcesGenerate => 'Adicionar aplicativos automaticamente';

  @override
  String get sourcesGenerateBody =>
      'Verificar aplicativos instalados, F-Droid ou GitHub e adicioná-los';

  @override
  String get repositoryLocal => 'Adicionado neste dispositivo';

  @override
  String get repositoryOfficial => 'Catálogo oficial de aplicativos';

  @override
  String get repositoryAutogen => 'Gerado a partir do seu dispositivo';

  @override
  String get repositoryOther => 'Outra fonte';

  @override
  String get loading => 'Carregando…';

  @override
  String get errorTitle => 'Algo deu errado';

  @override
  String get settingsAppearance => 'Aparência';

  @override
  String get themeMode => 'Tema';

  @override
  String get themeSystem => 'Seguir o sistema';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeDark => 'Escuro';

  @override
  String get dynamicColor => 'Cor dinâmica';

  @override
  String get dynamicColorBody =>
      'Usar cores do papel de parede (Material You) quando a plataforma as fornecer';

  @override
  String get language => 'Idioma';

  @override
  String get languageSystem => 'Seguir o sistema';

  @override
  String get settingsUpdates => 'Atualizações';

  @override
  String get backgroundChecks => 'Verificações em segundo plano';

  @override
  String get backgroundChecksBody =>
      'Verificar periodicamente aplicativos rastreados para atualizações.';

  @override
  String get notifyUpdates => 'Notificar sobre atualizações';

  @override
  String get settingsData => 'Dados e migração';

  @override
  String get nodeIdTitle => 'ID do nó deste dispositivo';

  @override
  String get nodeIdEdit => 'Ver ou alterar o UUID deste dispositivo';

  @override
  String get nodeIdRandom => 'Gerar ID aleatório';

  @override
  String get nodeIdConfirm => 'Confirmar';

  @override
  String get nodeIdInvalid =>
      'Digite um UUIDv4 válido ou gere um ID aleatório.';

  @override
  String get nodeIdUnavailable =>
      'Não foi possível ler o ID atual. Confirme um novo ID para substituí-lo.';

  @override
  String get nodeIdError =>
      'Falha na operação com o ID do nó. Tente novamente.';

  @override
  String get nodeIdSaved => 'ID do nó salvo.';

  @override
  String get backupNodeIdNote =>
      'Os backups incluem o ID do nó deste dispositivo. Você pode escolher se quer restaurar o ID.';

  @override
  String get restoreNodeId => 'Restaurar o ID do nó?';

  @override
  String get restoreNodeIdHelp => 'Quando devo restaurar o ID?';

  @override
  String get restoreNodeIdUse =>
      'Restaure o ID apenas se estiver substituindo o dispositivo antigo ou restaurando esse dispositivo a partir de um backup.';

  @override
  String get nodeIdWarning =>
      'Não use o mesmo ID em dois dispositivos. Isso pode causar comportamentos imprevisíveis.';

  @override
  String get restoreBackupTitle => 'Restaurar backup?';

  @override
  String get restoreBackupAction => 'Restaurar';

  @override
  String get restoreBackupBody =>
      'Os arquivos de configuração correspondentes do Getter serão sobrescritos. Os arquivos que não estiverem no backup serão mantidos.';

  @override
  String restoreBackupFiles(int count) {
    return 'Arquivos: $count';
  }

  @override
  String get logs => 'Logs';

  @override
  String get logsEmpty => 'Nenhum log ainda';

  @override
  String get settingsAbout => 'Sobre';

  @override
  String get aboutBody =>
      'Mantém seus aplicativos atualizados, como uma loja de aplicativos faz.';

  @override
  String get previewBadge => 'Visualizar';

  @override
  String get addPackageInputLabel => 'Link ou nome do pacote do aplicativo';

  @override
  String get addPackageInputHint =>
      'https://github.com/owner/repo · android/app/org.fdroid.fdroid';

  @override
  String addPackageDetected(String provider) {
    return 'Fonte reconhecida: $provider';
  }

  @override
  String get addPackageUnknown => 'Nenhuma fonte reconhece isso';

  @override
  String get addPackageContinue => 'Continuar';

  @override
  String get addPackageOtherWays => 'Outras formas de adicionar';

  @override
  String get addScanInstalled => 'Verificar aplicativos instalados';

  @override
  String get addScanInstalledBody =>
      'Comparar aplicativos neste dispositivo com o F-Droid e outros catálogos';

  @override
  String get addFromGithub => 'De um repositório do GitHub';

  @override
  String get addFromGithubBody => 'Acompanhar lançamentos de owner/repo';

  @override
  String get devices => 'Dispositivos';

  @override
  String get devicesBody =>
      'Salvar o endereço não inicia uma conexão com o dispositivo. Remover o endereço não desfaz o pareamento.';

  @override
  String get addDevice => 'Adicionar dispositivo';

  @override
  String get deviceInventory => 'Inventário salvo';

  @override
  String get deviceInventoryUnknown =>
      'Nenhum inventário deste dispositivo foi salvo ainda.';

  @override
  String get deviceInventoryEmpty => 'O inventário salvo está vazio.';

  @override
  String get deviceInventoryError => 'Não foi possível ler o inventário salvo.';

  @override
  String get deviceInventoryStale =>
      'Esta cópia local pode estar desatualizada.';

  @override
  String deviceInventoryCaptured(String time, int revision) {
    return 'Coleta: $time · Revisão $revision';
  }

  @override
  String deviceInventoryVersions(String installed, String latest) {
    return 'Instalada: $installed · Mais recente: $latest';
  }

  @override
  String deviceInventoryEffective(String version) {
    return 'Versão instalada usada na comparação: $version';
  }

  @override
  String get deviceUnpair => 'Desparear';

  @override
  String get deviceUnpairWarning =>
      'Este dispositivo vai revogar o acesso do outro dispositivo e cancelar a assinatura do inventário. Por padrão, os endereços salvos serão removidos.';

  @override
  String get deviceUnpairKeepAddresses =>
      'Manter os endereços como dispositivos com pareamento pendente';

  @override
  String get deviceSubscription => 'Assinatura do inventário';

  @override
  String get deviceSubscriptionHint =>
      'Assine aqui para solicitar o inventário do dispositivo pareado. O outro dispositivo precisa autorizar o acesso separadamente. Cancelar a assinatura não apaga a cópia local existente.';

  @override
  String get deviceSubscribed => 'Com assinatura';

  @override
  String get deviceNotSubscribed => 'Sem assinatura';

  @override
  String get deviceSubscribe => 'Assinar';

  @override
  String get deviceUnsubscribe => 'Cancelar assinatura';

  @override
  String get deviceSubscriptionError =>
      'Não foi possível confirmar o status da assinatura. Abra a assinatura do inventário novamente para conferir.';

  @override
  String get devicePermissions => 'Permissões do dispositivo';

  @override
  String get devicePermissionsHint =>
      'Escolha o que o dispositivo pareado pode fazer aqui. Desmarque todas as permissões para manter o pareamento sem conceder acesso.';

  @override
  String get devicePermissionsSaveError =>
      'Não foi possível confirmar a alteração. Abra as permissões do dispositivo novamente para conferir as configurações atuais.';

  @override
  String get peerReconcileTitle => 'Intervalo de verificação dos inventários';

  @override
  String get peerReconcileHint =>
      'Verifique os inventários assinados nos dispositivos conectados. Esta configuração não inicia conexões.';

  @override
  String get peerReconcileSeconds => 'Intervalo em segundos';

  @override
  String get peerReconcileOff =>
      'Digite 0 para desativar as verificações periódicas. Os inventários ainda serão verificados ao conectar ou receber notificações de alterações.';

  @override
  String get peerReconcileInvalid =>
      'Digite um número inteiro de 0 a 4294967295.';

  @override
  String get peerReconcileError =>
      'Não foi possível confirmar o intervalo. Abra esta configuração novamente para conferir o valor salvo.';

  @override
  String get pairingDefaults => 'Permissões padrão de pareamento';

  @override
  String get pairingSelection => 'Conferir dispositivo e permissões';

  @override
  String get pairingDefaultsHint =>
      'Escolha as permissões marcadas por padrão para novos dispositivos. As permissões atuais não serão alteradas.';

  @override
  String get pairingSelectionHint =>
      'Compare as duas impressões digitais com as exibidas no outro dispositivo. Escolha o que o outro dispositivo pode fazer neste.';

  @override
  String get pairingLocalFingerprint => 'Este dispositivo · SHA-256';

  @override
  String get pairingPeerFingerprint => 'Outro dispositivo · SHA-256';

  @override
  String get pairingScan => 'Escanear código QR';

  @override
  String get pairingScanMatch =>
      'A impressão digital do outro dispositivo confere. Confira também a sua nesse dispositivo.';

  @override
  String get pairingScanMismatch =>
      'O código não corresponde à impressão digital do outro dispositivo. Se as impressões forem diferentes, não faça o pareamento.';

  @override
  String get pairingScanUnavailable =>
      'Sem resultado. Confira manualmente ou tente de novo.';

  @override
  String get pairingVerified =>
      'Conferi as duas impressões digitais no outro dispositivo.';

  @override
  String get pairingInventory => 'Ler a lista de apps deste dispositivo';

  @override
  String get pairingCache => 'Armazenar dados compartilhados em cache';

  @override
  String get pairingForward =>
      'Encaminhar (só para compatibilidade, não é necessário para o roteamento)';

  @override
  String get pairingControl => 'Solicitar ações remotas';

  @override
  String get pairingContinue => 'Confirmar pareamento';

  @override
  String get pairingLoadError =>
      'Não foi possível carregar as permissões de pareamento.';

  @override
  String get pairingSaveError =>
      'Não foi possível salvar as permissões padrão.';

  @override
  String get deviceName => 'Nome do dispositivo';

  @override
  String get deviceAddress => 'Endereço (host:port)';

  @override
  String get devicePair => 'Parear';

  @override
  String get deviceSaveLater => 'Salvar só o endereço';

  @override
  String get editDevice => 'Editar dispositivo';

  @override
  String get devicePending => 'Indisponível · Pareamento pendente';

  @override
  String get devicePaired => 'Pareado · Status da conexão desconhecido';

  @override
  String get removeDeviceAddress => 'Remover endereço e manter pareamento';

  @override
  String get devicePairError =>
      'O pareamento está indisponível. Nada foi salvo. Para manter o endereço, selecione “Salvar só o endereço”.';

  @override
  String get peerUnreachable =>
      'Não foi possível acessar o dispositivo. Nada foi salvo. Para manter o endereço, selecione “Salvar só o endereço”.';

  @override
  String get deviceIdentityMismatch =>
      'A identidade do dispositivo não corresponde à esperada. Confira o dispositivo e a chave dele.';

  @override
  String get deviceBindingMismatch =>
      'Os registros de pareamento são diferentes. Confira novamente as duas impressões digitais nos dois dispositivos.';

  @override
  String get deviceUnconfirmed =>
      'O pareamento não foi confirmado. Confira os dois dispositivos antes de tentar de novo.';

  @override
  String get deviceInvalid =>
      'Confira o nome e o endereço do dispositivo (host:port).';

  @override
  String get deviceLoadError =>
      'Não foi possível carregar a lista de dispositivos.';

  @override
  String get deviceSaveError =>
      'Não foi possível salvar as alterações no dispositivo.';

  @override
  String get deviceRpcUrl => 'Endereço do dispositivo';

  @override
  String get localEndpoint => 'Neste dispositivo';

  @override
  String get removeDevice => 'Remover dispositivo';

  @override
  String get add => 'Adicionar';

  @override
  String deviceCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dispositivos',
      one: '1 dispositivo',
    );
    return '$_temp0';
  }

  @override
  String get grantAll => 'Conceder todos';

  @override
  String get grantAllPending => 'Conceder todos pendentes';

  @override
  String get authorizeAndUpdate => 'Autorizar e atualizar';

  @override
  String get grantConfirmTitle => 'Conceder essas permissões?';

  @override
  String get grantConfirmBody =>
      'Nada é concedido até você confirmar. Fontes integradas não são pré-autorizadas.';

  @override
  String get permissionGranted => 'Concedido';

  @override
  String get permissionPending => 'Pendente';

  @override
  String revokePermission(String name) {
    return 'Revogar $name';
  }

  @override
  String get grantBuiltinSources => 'Conceder fontes integradas';

  @override
  String get builtinSourcesBody =>
      'GitHub e F-Droid precisam da mesma concessão de permissão que qualquer outra fonte. Eles não são pré-autorizados.';

  @override
  String get sourceRequestedPermissions => 'Permissões solicitadas';

  @override
  String get sourceKindBuiltin => 'Integrado';

  @override
  String get sourceKindExtra => 'Extra';

  @override
  String get settingsConfiguration => 'Configurações avançadas e scripts';

  @override
  String get configurationTitle => 'Configurações avançadas';

  @override
  String get configurationBody =>
      'Canais de atualização, configurações de download, listas de aplicativos e scripts personalizados.';

  @override
  String get configRpcUnavailableTitle => 'Configurações indisponíveis';

  @override
  String get configRpcUnavailableBody =>
      'Conecte-se a um serviço UpgradeAll em execução para alterar configurações, gerenciar scripts ou sincronizar fontes.';

  @override
  String get configModeSimple => 'Simples';

  @override
  String get configModeAdvanced => 'Avançado';

  @override
  String get configReadonly => 'Somente leitura';

  @override
  String get configAdvancedCardTitle => 'Edição avançada';

  @override
  String configAdvancedCardBody(String path) {
    return '$path foi personalizado manualmente, então os controles simples estão ocultos para manter suas alterações intactas.';
  }

  @override
  String get configOpenRawFile => 'Abrir no editor';

  @override
  String get configOpenFile => 'Abrir arquivo';

  @override
  String get configConflictBanner =>
      'Este arquivo foi alterado em outro lugar. Recarregue-o antes de salvar.';

  @override
  String get configReload => 'Recarregar';

  @override
  String get configSave => 'Salvar';

  @override
  String configSaved(String path) {
    return 'Salvo $path';
  }

  @override
  String get configRawEditorSlice2bNote =>
      'Editor de texto simples que alerta se o arquivo foi alterado em outro lugar.';

  @override
  String get configValidationErrors => 'Problemas encontrados';

  @override
  String get configMakeConfSection => 'Configurações gerais de atualização';

  @override
  String get configFilesSection => 'Arquivos de configurações';

  @override
  String get configAcceptKeywords => 'Canais de atualização';

  @override
  String get configFeatures => 'Opções extras';

  @override
  String get configFeatureLocked => 'Sempre ligado';

  @override
  String get configMakeOpts => 'Downloads e compilações paralelas';

  @override
  String configMakeOptsOutOfRange(String raw, int max) {
    return 'Valor atual $raw excede o máximo do controle deslizante $max e é preservado inalterado até você mudá-lo.';
  }

  @override
  String configMakeOptsCurrent(String raw) {
    return 'Atual: $raw';
  }

  @override
  String get configMirrors => 'Espelhos de download';

  @override
  String get configAddMirror => 'Adicionar URL do espelho';

  @override
  String get configProxySection => 'Proxy';

  @override
  String get configHttpProxy => 'Proxy HTTP';

  @override
  String get configHttpsProxy => 'Proxy HTTPS';

  @override
  String get configSaveProxy => 'Salvar proxy';

  @override
  String get configHooksTitle => 'Scripts personalizados';

  @override
  String get configHooksBody =>
      'Scripts que rodam automaticamente em certos momentos, como após sincronizar fontes ou instalar um app. Você pode ativar arquivos inteiros ou passos individuais.';

  @override
  String get configHooksExposedPhases =>
      'Momentos em que scripts podem ser executados';

  @override
  String get configHooksEmpty => 'Nenhum script personalizado ainda.';

  @override
  String get configHooksFileEnabled => 'Arquivo ativado';

  @override
  String get configHooksFileHidden => 'Desligado';

  @override
  String get configHooksMayAbort => 'Pode interromper a operação';

  @override
  String get configEntriesEmpty => 'Nada aqui ainda.';

  @override
  String get configAddAtom => 'Adicionar app';

  @override
  String get configAddSet => 'Adicionar conjunto';

  @override
  String get configSetName => 'Nome do conjunto';

  @override
  String get configAtomLabel =>
      'Nome do pacote do app (ex.: android/app/org.example)';

  @override
  String get configTags => 'Tags';

  @override
  String get configAddTag => 'Adicionar tag';

  @override
  String get configTagFavorite => 'Favorito';

  @override
  String get configNotes => 'Notas';

  @override
  String get configEditNote => 'Editar nota';

  @override
  String get configNoteHint => 'Deixe em branco para remover a nota';

  @override
  String configEntryVersion(String version) {
    return 'Versão: $version';
  }

  @override
  String configEntryPinned(String version) {
    return 'Fixado: $version';
  }

  @override
  String get configMaskNotice =>
      'Aplicativos ignorados são pulados ao verificar atualizações. Isso é separado de fixar uma versão.';

  @override
  String get configWorld => 'Aplicativos rastreados';

  @override
  String get configWorldSets => 'Grupos de aplicativos';

  @override
  String get configWorldSetsHint =>
      'Grupos nomeados de aplicativos rastreados.';

  @override
  String get configRepoSync => 'Fontes de sincronização';

  @override
  String get configRepoSyncRunning => 'Sincronizando fontes…';

  @override
  String configRepoSyncDone(int synced, int skipped, int failed) {
    return 'Sincronizado $synced · Ignorado $skipped · Falhou $failed';
  }

  @override
  String get configRepoSyncPartialFailure =>
      'Algumas fontes falharam ao sincronizar';

  @override
  String get configRepoSyncSynced => 'Sincronizado';

  @override
  String get configRepoSyncSkipped => 'Ignorado';

  @override
  String get configRepoSyncFailed => 'Falhou';

  @override
  String get configRepoSyncChanged => 'Alterado';

  @override
  String get configRepoSyncEmpty => 'Nenhuma fonte foi sincronizada.';

  @override
  String configLoadFailed(String error) {
    return 'Falha ao carregar: $error';
  }

  @override
  String get configClose => 'Fechar';

  @override
  String get configCancel => 'Cancelar';

  @override
  String get configDelete => 'Excluir';

  @override
  String configLine(int line) {
    return 'Linha $line';
  }

  @override
  String configSavedFormatted(String path) {
    return 'Salvo e formatado $path';
  }

  @override
  String get configEditorUndo => 'Desfazer';

  @override
  String get configEditorRedo => 'Refazer';

  @override
  String get configEditorWrap => 'Quebrar';

  @override
  String get configEditorComplete => 'Completo';

  @override
  String get configEditorDocs => 'Documentos';

  @override
  String get configEditorCheck => 'Verificar';

  @override
  String get configEditorFormatOnSave => 'Formatar (U8)';

  @override
  String get configEditorFormatOnSaveNote =>
      'Ao salvar, o arquivo é organizado automaticamente (indentação, aspas e final de linha consistentes).';

  @override
  String get configEditorNoDiagnostics => 'Nenhum problema';

  @override
  String configEditorErrorCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count erros',
      one: '1 erro',
    );
    return '$_temp0';
  }

  @override
  String configEditorWarningCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count avisos',
      one: '1 aviso',
    );
    return '$_temp0';
  }

  @override
  String configEditorCursorPos(int line, int column) {
    return 'Ln $line, Col $column';
  }

  @override
  String get configEditorNoCompletions => 'Nenhuma sugestão no cursor.';

  @override
  String get configEditorNoHover => 'Nenhuma descrição para este ponto.';

  @override
  String get configEditorHoverType => 'Tipo';

  @override
  String get configEditorHoverDefault => 'Padrão';

  @override
  String get configEditorHoverInvariants => 'Regras';

  @override
  String get configEditorSyntaxLua => 'Script';

  @override
  String get configEditorSyntaxIni => 'Arquivo de configurações';

  @override
  String get configEditorSyntaxDiff => 'Alterações';

  @override
  String get configEditorSyntaxPortage => 'Lista de aplicativos';

  @override
  String get configEditorSyntaxPlain => 'Texto simples';

  @override
  String get pending => 'Pendente…';

  @override
  String get preparing => 'Preparando…';

  @override
  String get verifying => 'Verificando…';

  @override
  String get paused => 'Pausado';

  @override
  String etaRemaining(String eta) {
    return '$eta restante';
  }

  @override
  String get speedStalled => 'Aguardando dados…';

  @override
  String get setupSectionTitle => 'Configuração da fonte';

  @override
  String get setupSectionBody =>
      'Configure fontes integradas e de terceiros. Fazer login é opcional, e senhas salvas permanecem em armazenamento seguro neste dispositivo.';

  @override
  String get setupPrivacyNone => 'Nenhuma conta';

  @override
  String get setupPrivacyAnonymous => 'Anônimo';

  @override
  String get setupPrivacyAccount => 'Conta';

  @override
  String get setupStateReady => 'Pronto';

  @override
  String get setupStateUnconfigured => 'Precisa de configuração';

  @override
  String get setupStateNeedsReauth => 'Precisa fazer login';

  @override
  String get setupStateRateLimited => 'Taxa limitada';

  @override
  String get setupStateNeedsRoot => 'Precisa de root';

  @override
  String get setupStateUnavailable => 'Indisponível';

  @override
  String get setupStateError => 'Erro';

  @override
  String setupRetryAfter(int seconds) {
    return 'Tentar novamente em ${seconds}s';
  }

  @override
  String get setupRecommended => 'Recomendado';

  @override
  String get setupQuickStart => 'Ativar sem login';

  @override
  String get setupConfigure => 'Configurar';

  @override
  String get setupSwitchMode => 'Alterar método de login';

  @override
  String get setupReset => 'Redefinir';

  @override
  String setupResetConfirmTitle(String provider) {
    return 'Redefinir $provider?';
  }

  @override
  String get setupResetConfirmBody =>
      'Limpa os detalhes de login salvos e redefine esta fonte.';

  @override
  String setupResetDone(String provider) {
    return '$provider redefinir';
  }

  @override
  String setupQuickStartDone(String provider) {
    return '$provider está pronto';
  }

  @override
  String get setupThirdPartyBadge => 'De terceiros';

  @override
  String get setupEmpty => 'Nenhuma fonte pode ser configurada agora.';

  @override
  String setupLoadFailed(String error) {
    return 'Não foi possível carregar a configuração da fonte: $error';
  }

  @override
  String setupStepRunning(String action) {
    return 'Executando $action…';
  }

  @override
  String get setupStepRun => 'Executar';

  @override
  String get setupFieldRequired => 'Este campo é obrigatório.';

  @override
  String get setupFieldInvalidPattern =>
      'O valor não corresponde ao formato exigido.';

  @override
  String get setupFieldHelpLink => 'Link de ajuda';

  @override
  String get setupCopy => 'Copiar';

  @override
  String get setupCopied => 'Copiado';

  @override
  String get setupCopyUrl => 'Copiar URL';

  @override
  String get setupOpenWebSignIn => 'Abrir login';

  @override
  String get setupWebLoginCancelled =>
      'O login foi cancelado. Você pode tentar novamente a qualquer momento.';

  @override
  String get setupWebLoginUnavailable =>
      'O login via WebView no aplicativo não está disponível neste host. Copie a URL para finalizar externamente e depois continue.';

  @override
  String get setupDeviceCodeLabel => 'Código de verificação';

  @override
  String setupDeviceExpiresIn(int seconds) {
    return 'Expira em ${seconds}s';
  }

  @override
  String setupDevicePollInterval(int seconds) {
    return 'Verifica a cada ${seconds}s';
  }

  @override
  String get setupHostCapabilityOptional => 'Opcional';

  @override
  String get setupHostCapabilityCheck => 'Verificar este dispositivo';

  @override
  String get setupHostCapabilityGranted => 'Disponível neste dispositivo';

  @override
  String get setupHostCapabilityMissing => 'Não disponível neste dispositivo';

  @override
  String get setupChoiceRequired => 'Selecione uma opção para continuar.';

  @override
  String get setupRetry => 'Tentar novamente';

  @override
  String setupUseFallback(String mode) {
    return 'Alternar para $mode';
  }

  @override
  String get setupDone => 'Concluído';

  @override
  String get setupClose => 'Fechar';

  @override
  String get setupPreferences => 'Preferências';

  @override
  String get setupCapabilities => 'Capacidades';

  @override
  String get setupActiveMode => 'Método de login atual';

  @override
  String setupErrorCode(String code) {
    return 'Código de erro: $code';
  }

  @override
  String get setupStoredSecretsNotice =>
      'Senhas e chaves de login vão direto para o armazenamento seguro neste dispositivo e nunca são gravadas em arquivos de configuração simples.';

  @override
  String get setupRefresh => 'Atualizar';

  @override
  String get logsEmptyBody =>
      'Atividade de verificações de atualização, downloads e sincronizações aparece aqui.';

  @override
  String get logsUnavailable =>
      'Registros de atividade não estão disponíveis nesta conexão.';

  @override
  String get logsRefresh => 'Recarregar registros';

  @override
  String get logsTail => 'Carregar novos logs';

  @override
  String get logsCopy => 'Copiar logs';

  @override
  String get logsClear => 'Limpar logs';

  @override
  String get logsClearConfirmTitle => 'Limpar logs?';

  @override
  String get logsClearConfirmBody =>
      'Isso remove todas as mensagens de log armazenadas na memória.';

  @override
  String get logsCancel => 'Cancelar';

  @override
  String logsCleared(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mensagens de log',
      one: '1 mensagem de log',
    );
    return 'Limpo $_temp0';
  }

  @override
  String logsCopied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mensagens de log',
      one: '1 mensagem de log',
    );
    return 'Copiado $_temp0';
  }

  @override
  String get logsLevelAll => 'Todos';

  @override
  String get logsLevelInfo => 'Informações e acima';

  @override
  String get logsLevelWarn => 'Avisos e erros';

  @override
  String get logsLevelError => 'Apenas erros';

  @override
  String get logsSearchHint => 'Filtrar por destino, mensagem ou campos';

  @override
  String logsStats(int buffered, int capacity) {
    return '$buffered de $capacity em buffer';
  }

  @override
  String logsDropped(int count) {
    return '$count descartados desde a última verificação';
  }

  @override
  String get logsLoadFailed => 'Não foi possível carregar logs';

  @override
  String get logsRetry => 'Tentar novamente';

  @override
  String get logsNoMatch => 'Nenhum log corresponde aos filtros atuais';

  @override
  String get filterMagisk => 'Magisk';

  @override
  String get magiskTrackedHeader => 'Módulos Magisk rastreados';

  @override
  String get magiskInstalledHeader => 'Módulos instalados não rastreados';

  @override
  String get magiskNoTracked => 'Nenhum módulo Magisk rastreado.';

  @override
  String get magiskRefresh => 'Atualizar módulos instalados';

  @override
  String get magiskUnavailableTitle => 'Módulos instalados indisponíveis';

  @override
  String get magiskUnavailableBody =>
      'Módulos Magisk/KernelSU/APatch instalados só podem ser listados em um dispositivo Android com root e um gerenciador de módulos. Os módulos Magisk rastreados ainda são mostrados acima.';

  @override
  String get magiskInstalledEmpty => 'Nenhum módulo Magisk está instalado.';

  @override
  String get magiskAllInstalledTracked =>
      'Todos os módulos instalados já estão sendo rastreados.';

  @override
  String get magiskInstalledOnDevice => 'Instalado';

  @override
  String get magiskEnabled => 'Habilitado';

  @override
  String get magiskDisabled => 'Desabilitado';

  @override
  String get magiskPendingReboot => 'Reinicialização pendente';

  @override
  String get magiskRemoveMarked => 'Marcado para remoção';

  @override
  String get magiskNotTracked => 'Não rastreado';

  @override
  String get trackingOptionsTitle => 'Preferências de atualização';

  @override
  String get trackingUnavailable =>
      'Preferências de atualização não estão disponíveis nesta conexão.';

  @override
  String get trackingLoadFailed =>
      'Não foi possível carregar as preferências de atualização';

  @override
  String get trackingNotTracked =>
      'Este aplicativo não está sendo rastreado, portanto não possui preferências de atualização.';

  @override
  String trackingSaveFailed(String error) {
    return 'Não foi possível salvar: $error';
  }

  @override
  String get trackingPinTitle => 'Definir a versão atual manualmente';

  @override
  String get trackingPinBody =>
      'Se o UpgradeAll não puder ler a versão instalada deste aplicativo corretamente, insira a versão que você possui agora. O UpgradeAll irá compará-la ao procurar por atualizações. Isso não impede as atualizações.';

  @override
  String get trackingPinLabel => 'Versão atual';

  @override
  String get trackingPinSet => 'Salvar versão';

  @override
  String get trackingPinClear => 'Usar versão detectada';

  @override
  String get trackingPinInvalid => 'Insira uma versão sem espaços.';

  @override
  String get trackingEntryMissing =>
      'Não foi possível encontrar onde este aplicativo está sendo rastreado.';

  @override
  String get trackingBetaTitle => 'Incluir versões beta';

  @override
  String get trackingBetaBody =>
      'Também oferecer versões beta deste aplicativo como atualizações.';

  @override
  String get trackingPrereleaseTitle => 'Incluir versões de pré-visualização';

  @override
  String get trackingPrereleaseBody =>
      'Também ofereça versões de visualização (pré-lançamento) deste aplicativo. As versões Beta e de visualização são escolhidas separadamente.';

  @override
  String get trackingMaskTitle => 'Ignorar atualizações deste aplicativo';

  @override
  String get trackingMaskBody =>
      'Parar de oferecer atualizações para este aplicativo. Você pode ativar isso novamente a qualquer momento.';

  @override
  String get trackingMaskInherited =>
      'Atualizações para este aplicativo são ignoradas devido a uma regra geral. Altere-a no editor de texto.';

  @override
  String get trackingTagsLabel => 'Tags';

  @override
  String get trackingTagsHelp => 'Separe tags com vírgulas.';

  @override
  String get trackingNoteLabel => 'Nota';

  @override
  String get trackingSaveTagsNotes => 'Salvar tags e nota';

  @override
  String get trackingOpenInEditor => 'Abrir no editor de texto';

  @override
  String trackingAdvancedFile(String path) {
    return 'As configurações para $path foram personalizadas manualmente';
  }

  @override
  String get trackingAdvancedBody =>
      'Controles simples estão ocultos para configurações editadas manualmente. Altere-os no editor de texto.';

  @override
  String get discoverTitle => 'Descobrir aplicativos';

  @override
  String get discoverReload => 'Recarregar';

  @override
  String get discoverSearchHint => 'Pesquisar aplicativos de suas fontes';

  @override
  String get discoverCategoryCoolapk => 'CoolApk';

  @override
  String get discoverTrack => 'Rastrear';

  @override
  String get discoverUntrack => 'Parar de rastrear';

  @override
  String get discoverTrackedBadge => 'Rastreado';

  @override
  String discoverTracked(String name) {
    return 'Agora rastreando $name';
  }

  @override
  String discoverUntracked(String name) {
    return 'Parou de rastrear $name';
  }

  @override
  String discoverResultCount(int visible, int total) {
    return '$visible de $total aplicativos';
  }

  @override
  String get discoverNoMatches => 'Nenhum aplicativo corresponde';

  @override
  String get discoverEmptyTitle => 'Nenhum aplicativo de suas fontes ainda';

  @override
  String get discoverEmptyBody =>
      'Adicione e sincronize a fonte oficial de aplicativos para navegar por seus aplicativos.';

  @override
  String get discoverEmptyConfiguredBody =>
      'A fonte oficial está configurada, mas nenhum aplicativo foi encontrado. Sincronize-a e recarregue.';

  @override
  String get discoverUnavailableTitle => 'Não é possível navegar nas fontes';

  @override
  String get discoverUnavailableBody =>
      'Esta conexão não pode listar aplicativos de suas fontes.';

  @override
  String get discoverLoadFailed =>
      'Não foi possível carregar aplicativos de suas fontes';

  @override
  String get discoverOfficialTitle => 'Fonte oficial de aplicativos';

  @override
  String get discoverOfficialBody =>
      'Adicione a fonte oficial do aplicativo UpgradeAll (DUpdateSystem/UpgradeAll-rules) e sincronize-a.';

  @override
  String get discoverOfficialConfigured => 'Adicionado';

  @override
  String get discoverOfficialAdd => 'Adicionar e sincronizar';

  @override
  String get discoverOfficialSync => 'Sincronizar';

  @override
  String discoverOfficialAdded(String alias) {
    return 'Adicionado e sincronizado $alias';
  }

  @override
  String discoverOfficialSynced(String alias) {
    return 'Sincronizado $alias';
  }

  @override
  String discoverOfficialSyncFailed(String alias, String error) {
    return 'Sincronização de $alias falhou: $error';
  }

  @override
  String get discoverRepoSynced => 'sincronizado';

  @override
  String get discoverRepoNotSynced => 'não sincronizado';

  @override
  String discoverRepoBranch(String branch) {
    return 'ramo $branch';
  }

  @override
  String discoverRepoBranchMismatch(String actual, String expected) {
    return 'Esta fonte está em $actual, mas está configurada para seguir $expected. Sincronize para mudar.';
  }

  @override
  String discoverRepoPackageCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count aplicativos',
      one: '1 aplicativo',
    );
    return '$_temp0';
  }

  @override
  String discoverInvalidPackages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count aplicativos não puderam ser lidos',
      one: '1 aplicativo não pôde ser lido',
    );
    return '$_temp0';
  }

  @override
  String get authorizePermission => 'Autorizar';

  @override
  String get permissionNameNetwork => 'Acesso à rede';

  @override
  String permissionNameNetworkHost(String host) {
    return 'Acesso à rede para $host';
  }

  @override
  String permissionNameSource(String source) {
    return 'Usar a fonte $source';
  }

  @override
  String permissionNameBridge(String bridge) {
    return 'Uso do $bridge ponte';
  }

  @override
  String permissionNameOther(String id) {
    return 'Permissão $id';
  }

  @override
  String get permissionRequiredNetwork =>
      'Permissão de acesso à rede necessária';

  @override
  String permissionRequiredNamed(String names) {
    return 'Permissão necessária: $names';
  }

  @override
  String get permissionRequiredGeneric => 'Permissão necessária';

  @override
  String permissionRequiredTapToAuthorize(String summary) {
    return '$summary. Toque em Autorizar para revisar e conceder.';
  }

  @override
  String get permissionRequiredDetailBody =>
      'Este pacote não pode ser verificado até que você conceda a permissão ausente. Nada é concedido até que você confirme.';

  @override
  String get authorizeAttention => 'Autorizar';

  @override
  String get summaryNeedsIntervention => 'Ação necessária';

  @override
  String summaryNeedsAttentionBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pacotes precisam de atenção',
      one: '1 pacote precisa de atenção',
    );
    return '$_temp0';
  }

  @override
  String get autogenPasteUrlQuickFill => 'Cole a URL para preenchimento rápido';

  @override
  String get autogenSupportedSources => 'Adicionar de';

  @override
  String get autogenGithubSource => 'projeto do GitHub';

  @override
  String get autogenGitlabSource => 'projeto do GitLab';

  @override
  String get autogenCodebergSource => 'Projeto do Codeberg';

  @override
  String get autogenGiteaSource => 'Projeto do Gitea / Forgejo';

  @override
  String get autogenGitSource => 'Repositório Git (tags / .zip)';

  @override
  String get autogenGitSourceBody =>
      'Acompanhar as tags do Git remoto e baixar o código-fonte em um arquivo .zip';

  @override
  String get autogenGiteaHost => 'Servidor Gitea / Forgejo';

  @override
  String get autogenGitRemoteUrl => 'URL do repositório Git remoto';

  @override
  String get autogenGitRemoteUrlHelp =>
      'Compatível com https://, http://, git://, ssh:// e git@host:owner/repo.git';

  @override
  String get autogenGitSourceIdOptional =>
      'ID da fonte para vincular a chave SSH (opcional)';

  @override
  String get autogenGitIsolatedSshKeys =>
      'Usar somente chaves SSH isoladas para esta fonte';

  @override
  String autogenForgeSourceBody(String forge) {
    return 'Rastrear um app Android publicado em $forge lançamentos';
  }

  @override
  String get autogenInstalledSourceTitle => 'Apps neste dispositivo';

  @override
  String get autogenInstalledSourceBody =>
      'Encontre apps instalados que o UpgradeAll pode manter atualizado, incluindo apps do F-Droid';

  @override
  String get autogenUrlLabel => 'URL do projeto';

  @override
  String get autogenUrlNotMatched =>
      'Esta URL não corresponde a um projeto do GitHub ou GitLab';

  @override
  String autogenForgeFormDescription(String forge) {
    return 'Insira o $forge projeto e o nome do pacote Android do seu app.';
  }

  @override
  String get autogenPickInstalledApp => 'Escolha um app instalado';

  @override
  String get autogenSearchInstalledApps =>
      'Pesquise pelo nome do app ou pacote';

  @override
  String get autogenIncludeSystemApps => 'Incluir apps do sistema';

  @override
  String get autogenNoInstalledApps =>
      'Nenhum app instalado disponível. Você pode digitar o nome do pacote manualmente.';

  @override
  String autogenOwnerLabel(String forge) {
    return '$forge proprietário';
  }

  @override
  String autogenRepositoryLabel(String forge) {
    return '$forge repositório';
  }

  @override
  String get autogenCheckRepository => 'Verificar';

  @override
  String get autogenRepoChecking => 'Verificando…';

  @override
  String get autogenRepoExists => 'Repositório existe';

  @override
  String get autogenRepoNotFound => 'Repositório não encontrado';

  @override
  String get autogenRepoCheckNeedsInput =>
      'Insira primeiro o proprietário e o repositório';

  @override
  String get autogenRepoCheckFailed =>
      'Não foi possível verificar o repositório';

  @override
  String get autogenGitlabHost =>
      'Host GitLab (opcional, para auto-hospedagem)';

  @override
  String get autogenDisplayNameOptional => 'Nome de exibição (opcional)';

  @override
  String get autogenPreview => 'Visualizar';

  @override
  String get autogenInputIncomplete =>
      'Insira o proprietário, repositório e nome do pacote Android.';

  @override
  String autogenPreviewSummary(int candidates, int skipped) {
    String _temp0 = intl.Intl.pluralLogic(
      candidates,
      locale: localeName,
      other: '$candidates apps para adicionar',
      one: '1 app para adicionar',
      zero: 'Nenhum novo app para adicionar',
    );
    String _temp1 = intl.Intl.pluralLogic(
      skipped,
      locale: localeName,
      other: ' · $skipped não adicionado',
      zero: '',
    );
    return '$_temp0$_temp1';
  }

  @override
  String get backgroundLoading =>
      'Carregando configurações de verificação em segundo plano…';

  @override
  String get backgroundAndroidOnly =>
      'Verificações periódicas em segundo plano e notificações estão disponíveis no Android.';

  @override
  String get backgroundInterval => 'Intervalo de verificação';

  @override
  String backgroundEveryHours(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: 'A cada $hours horas',
      one: 'A cada hora',
    );
    return '$_temp0';
  }

  @override
  String get backgroundWifiOnly => 'Apenas Wi-Fi';

  @override
  String get backgroundWifiOnlyBody =>
      'Executar verificações em segundo plano apenas em redes não cobradas.';

  @override
  String get backgroundChargingOnly => 'Apenas durante o carregamento';

  @override
  String get backgroundNotify => 'Notificar sobre atualizações';

  @override
  String get backgroundNotifyBody =>
      'Mostrar uma notificação quando uma verificação em segundo plano encontrar atualizações.';

  @override
  String get backgroundNotifications => 'Notificações';

  @override
  String get backgroundNotificationsAllowed => 'Permitidas';

  @override
  String get backgroundNotificationsBlocked => 'Bloqueadas';

  @override
  String get backgroundNotificationsAllowedBody =>
      'O UpgradeAll pode mostrar notificações de atualização e download.';

  @override
  String get backgroundNotificationsBlockedBody =>
      'Notificações estão bloqueadas. As verificações em segundo plano ainda são executadas, mas nenhuma notificação é exibida.';

  @override
  String get backgroundAllow => 'Permitir';

  @override
  String get backgroundWaiting => 'Aguardando…';

  @override
  String get backgroundRunNow => 'Verificar agora';

  @override
  String get backgroundRunNowBody =>
      'Executar uma única verificação de atualização em segundo plano.';

  @override
  String get backgroundRunScheduled =>
      'Verificação em segundo plano agendada. Os resultados aparecerão como uma notificação.';

  @override
  String get backgroundRunUnavailable =>
      'Verificações em segundo plano não estão disponíveis nesta plataforma.';

  @override
  String backgroundLastCheck(int updates, int checked) {
    String _temp0 = intl.Intl.pluralLogic(
      updates,
      locale: localeName,
      other: 'Última verificação: $updates atualizações',
      one: 'Última verificação: 1 atualização',
      zero: 'Última verificação: sem atualizações',
    );
    String _temp1 = intl.Intl.pluralLogic(
      checked,
      locale: localeName,
      other: '$checked aplicativos',
      one: '1 aplicativo',
    );
    return '$_temp0 em $_temp1';
  }

  @override
  String backgroundLastCheckFailed(String error) {
    return 'Falha na última verificação: $error';
  }

  @override
  String get installMethodTitle => 'Como instalar aplicativos';

  @override
  String get installMethodSystem => 'Instalador do sistema';

  @override
  String get installMethodShizuku => 'Shizuku';

  @override
  String get installMethodRoot => 'Root';

  @override
  String get installMethodSystemBody =>
      'O Android pede para você confirmar cada instalação.';

  @override
  String get installMethodShizukuBody =>
      'Instala sem tocar em confirmar, usando o aplicativo Shizuku. Não é necessário root.';

  @override
  String get installMethodRootBody =>
      'Instala silenciosamente usando acesso root.';

  @override
  String get installShizukuNotReady =>
      'Shizuku está selecionado, mas ainda não está pronto.';

  @override
  String installShizukuNotReadyDetail(String detail) {
    return 'Shizuku está selecionado, mas ainda não está pronto: $detail';
  }

  @override
  String get installRootNotReady =>
      'Root está selecionado, mas o acesso root não está disponível. As instalações falharão até que o acesso root seja concedido.';

  @override
  String get installShizukuTitle => 'Shizuku';

  @override
  String get installRootTitle => 'Acesso root';

  @override
  String get installShizukuUnavailable =>
      'O status do Shizuku não está disponível nesta plataforma.';

  @override
  String get installGrant => 'Conceder';

  @override
  String get statusReady => 'Pronto';

  @override
  String get statusPermissionRequired => 'Permissão necessária';

  @override
  String get statusPermissionDenied => 'Permissão negada';

  @override
  String get statusNotRunning => 'Não está em execução';

  @override
  String get statusAvailableLabel => 'Disponível';

  @override
  String get statusUnavailableLabel => 'Indisponível';

  @override
  String get shizukuReady => 'Shizuku está pronto.';

  @override
  String get shizukuReadyRoot => 'Shizuku está pronto (executando como root).';

  @override
  String get shizukuPermissionDenied =>
      'A permissão do Shizuku foi negada. Permita o UpgradeAll no aplicativo Shizuku.';

  @override
  String get shizukuPermissionRequired =>
      'Shizuku está em execução. Conceda permissão ao UpgradeAll para instalar com o Shizuku.';

  @override
  String get shizukuNotRunning =>
      'Shizuku está instalado, mas não está em execução. Inicie o Shizuku e tente novamente.';

  @override
  String get shizukuNotInstalled => 'Shizuku não está instalado.';

  @override
  String get installAutoDelete => 'Excluir arquivo baixado após a instalação';

  @override
  String get installAutoDeleteBody =>
      'Apenas os arquivos de instalação baixados salvos pelo UpgradeAll em seu próprio cache de download são removidos, e somente após uma instalação bem-sucedida.';

  @override
  String get deviceEdit => 'Editar dispositivo';

  @override
  String get deviceEditAction => 'Editar';

  @override
  String get deviceViewPackages => 'Ver aplicativos';

  @override
  String get deviceAddressHelp =>
      'Insira host:porta, tcp://host:porta ou http(s)://host:porta';

  @override
  String get deviceTokenLabel => 'Senha de acesso (opcional)';

  @override
  String get deviceTokenHelp =>
      'Necessário apenas se o outro dispositivo exigir uma senha. Armazenada com segurança neste dispositivo.';

  @override
  String get deviceTestConnection => 'Testar conexão';

  @override
  String get deviceInvalidAddress =>
      'Insira um endereço de dispositivo válido, por exemplo tcp://192.168.1.20:7420.';

  @override
  String get deviceNameRequired => 'Insira um nome de dispositivo.';

  @override
  String deviceConnectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count aplicativos rastreados',
      one: '1 aplicativo rastreado',
      zero: 'nenhum aplicativo rastreado',
    );
    return 'Conectado: $_temp0.';
  }

  @override
  String get discoverBrowse => 'Navegar por aplicativos das fontes';

  @override
  String get discoverBrowseBody =>
      'Encontre aplicativos nas fontes que você adicionou e rastreie-os.';

  @override
  String get setupPermissionsGranted => 'Permissões concedidas';

  @override
  String setupPermissionsPending(int count) {
    return '$count permissões pendentes';
  }

  @override
  String deviceConnectedCountShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count aplicativos rastreados',
      one: '1 aplicativo rastreado',
      zero: 'nenhum aplicativo rastreado',
    );
    return 'Conectado · $_temp0';
  }

  @override
  String deviceUnreachable(String reason) {
    return 'Não foi possível conectar: $reason';
  }

  @override
  String deviceUnreachableShort(String reason) {
    return 'Não foi possível conectar · $reason';
  }

  @override
  String get deviceUnknownError => 'erro desconhecido';

  @override
  String get deviceInvalidEndpointStatus => 'Endereço de dispositivo inválido.';

  @override
  String get deviceNotTested => 'Ainda não testado.';

  @override
  String get deviceNoPackages =>
      'Nenhum aplicativo rastreado neste dispositivo.';

  @override
  String get close => 'Fechar';

  @override
  String get save => 'Salvar';

  @override
  String get backupLocalSection => 'Fazer backup em um arquivo';

  @override
  String get backupLocalBody =>
      'Salva suas configurações, fontes, scripts personalizados e aplicativos rastreados. Senhas, chaves de login e outros segredos são mantidos em armazenamento seguro neste dispositivo e não são incluídos nos backups para sua segurança.';

  @override
  String get backupExport => 'Exportar backup';

  @override
  String get backupRestoreFile => 'Restaurar a partir do arquivo';

  @override
  String get backupNeedsService =>
      'Backup não disponível porque o serviço UpgradeAll não está conectado.';

  @override
  String get restoreNeedsService =>
      'Restaurar não está disponível porque o serviço UpgradeAll não está conectado.';

  @override
  String get backupNothingToSave => 'Ainda não há nada para fazer backup.';

  @override
  String backupReadFailed(String error) {
    return 'Não foi possível ler suas configurações: $error';
  }

  @override
  String get backupExportCancelled => 'Exportação cancelada.';

  @override
  String get backupExportFailed => 'Falha na exportação.';

  @override
  String backupTextTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count arquivos',
      one: '1 arquivo',
    );
    return 'Backup ($_temp0)';
  }

  @override
  String get backupTextNote =>
      'Escolher um arquivo está disponível apenas no Android. Copie este texto de backup e salve-o em um local seguro.';

  @override
  String get backupPasteTitle => 'Colar backup';

  @override
  String get backupPasteHint =>
      'Cole o conteúdo de um arquivo de backup do UpgradeAll';

  @override
  String get continueAction => 'Continuar';

  @override
  String get restoreCancelled => 'Restauração cancelada.';

  @override
  String get restoreOpenFailed => 'Não foi possível abrir o arquivo de backup.';

  @override
  String get restoreConfirmTitle => 'Restaurar backup?';

  @override
  String restoreConfirmBody(String source, int count, String created) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count arquivos',
      one: '1 arquivo',
    );
    return '$source contém $_temp0$created.\n\nA restauração substitui as configurações correspondentes neste dispositivo. As configurações que não estiverem no backup são mantidas.';
  }

  @override
  String restoreCreatedAt(String date) {
    return ' (criado $date)';
  }

  @override
  String get restoreAction => 'Restaurar';

  @override
  String get restoreSourceFile => 'O backup';

  @override
  String restoreSourceWebdav(String name) {
    return 'O backup WebDAV $name';
  }

  @override
  String restoreDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count arquivos',
      one: '1 arquivo',
    );
    return 'Restaurado $_temp0.';
  }

  @override
  String restorePartial(int restored, int failed, String details) {
    String _temp0 = intl.Intl.pluralLogic(
      restored,
      locale: localeName,
      other: '$restored arquivos',
      one: '1 arquivo',
    );
    String _temp1 = intl.Intl.pluralLogic(
      failed,
      locale: localeName,
      other: '$failed falhou',
      one: '1 falhou',
    );
    return 'Restaurado $_temp0, $_temp1: $details';
  }

  @override
  String get backupInvalidEmpty => 'O arquivo está vazio.';

  @override
  String get backupInvalidTooLarge => 'O arquivo de backup é muito grande.';

  @override
  String get backupInvalidJson =>
      'Este não é um backup UpgradeAll válido (o arquivo está danificado ou não é um backup).';

  @override
  String get backupInvalidFormat => 'Este não é um backup UpgradeAll válido.';

  @override
  String get backupInvalidNotBackup =>
      'Este arquivo não é um backup UpgradeAll.';

  @override
  String backupInvalidVersion(String version) {
    return 'Este backup foi feito por uma versão mais recente do UpgradeAll (versão $version). Atualize o UpgradeAll e tente novamente.';
  }

  @override
  String get backupInvalidNoFiles => 'O backup não contém lista de arquivos.';

  @override
  String get backupInvalidBadEntry => 'O backup contém conteúdo danificado.';

  @override
  String get backupInvalidEntryFields =>
      'O backup contém uma parte sem caminho ou conteúdo.';

  @override
  String backupInvalidPath(String path) {
    return 'O backup contém um arquivo que não pertence às configurações do UpgradeAll: $path';
  }

  @override
  String backupInvalidDuplicate(String path) {
    return 'O backup lista $path duas vezes.';
  }

  @override
  String get backupInvalidEmptyFiles => 'O backup não contém arquivos.';

  @override
  String get webdavSection => 'WebDAV (armazenamento online)';

  @override
  String get webdavUnavailable =>
      'O backup WebDAV está disponível apenas no aplicativo Android.';

  @override
  String get webdavUrl => 'Endereço do servidor';

  @override
  String get webdavPath => 'Pasta no servidor (opcional)';

  @override
  String get webdavFilename => 'Nome do arquivo de backup';

  @override
  String get webdavUsername => 'Nome de usuário (opcional)';

  @override
  String get webdavPassword => 'Senha (opcional)';

  @override
  String get webdavPasswordStored =>
      'Uma senha está salva de forma segura neste dispositivo. Deixe em branco para mantê-la.';

  @override
  String get webdavPasswordNotStored =>
      'Salvo com segurança neste dispositivo.';

  @override
  String get webdavRemovePassword => 'Remover senha salva';

  @override
  String get webdavUpload => 'Fazer backup no WebDAV';

  @override
  String get webdavRestore => 'Restaurar do WebDAV';

  @override
  String get webdavList => 'Mostrar backups';

  @override
  String get webdavSaved => 'Configurações do WebDAV salvas.';

  @override
  String get webdavPasswordRemoved => 'Senha do WebDAV salva removida.';

  @override
  String get webdavConnected => 'Conectado ao servidor WebDAV.';

  @override
  String get webdavConnectFailed =>
      'Não foi possível conectar ao servidor WebDAV.';

  @override
  String webdavUploaded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count arquivos',
      one: '1 arquivo',
    );
    return 'Backup enviado ($_temp0).';
  }

  @override
  String get webdavUploadFailed => 'Falha no envio para o WebDAV.';

  @override
  String get webdavDownloadFailed =>
      'Não foi possível baixar o backup do WebDAV.';

  @override
  String get webdavListFailed => 'Não foi possível listar backups do WebDAV.';

  @override
  String get webdavNoBackups => 'Nenhum backup encontrado na pasta do WebDAV.';

  @override
  String webdavFoundBackups(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count backups encontrados. Toque em um para restaurar.',
      one: '1 backup encontrado. Toque nele para restaurar.',
    );
    return '$_temp0';
  }

  @override
  String get configFileMakeConf => 'Configurações gerais de atualização';

  @override
  String get configFileMakeConfBody =>
      'Atualizar canais, opções extras, espelhos e proxies';

  @override
  String get configFileMakeGlobals => 'Configurações padrão';

  @override
  String get configFileMakeGlobalsBody =>
      'Padrões internos usados quando você não alterou uma configuração';

  @override
  String get configFileMakeDefaults => 'Configurações padrão';

  @override
  String get configFileMakeDefaultsBody =>
      'Padrões fornecidos pelas configurações padrão selecionadas';

  @override
  String get configFileEnv => 'Configurações do ambiente';

  @override
  String get configFileEnvBody =>
      'Configurações extras passadas para downloads e scripts';

  @override
  String get configFileBashrc => 'Instalar scripts';

  @override
  String get configFileBashrcBody =>
      'Scripts que rodam enquanto um aplicativo está sendo preparado ou instalado';

  @override
  String get configFileEnvHook => 'Scripts de ambiente por aplicativo';

  @override
  String get configFileEnvHookBody =>
      'Scripts que alteram configurações para aplicativos específicos';

  @override
  String get configFilePostsync => 'Scripts pós-sincronização';

  @override
  String get configFilePostsyncBody =>
      'Scripts que rodam após as fontes serem sincronizadas';

  @override
  String get configFileRepoPostsync =>
      'Scripts pós-sincronização específicos de fonte';

  @override
  String get configFileRepoPostsyncBody =>
      'Scripts que uma fonte executa após ser sincronizada';

  @override
  String get configFilePatch => 'Patches';

  @override
  String get configFilePatchBody =>
      'Alterações personalizadas aplicadas aos aplicativos antes da instalação';

  @override
  String get configFilePackageMask => 'Aplicativos ignorados';

  @override
  String get configFilePackageMaskBody =>
      'Aplicativos e versões que são pulados ao verificar atualizações';

  @override
  String get configFilePackageUnmask =>
      'Aplicativos que não são mais ignorados';

  @override
  String get configFilePackageUnmaskBody =>
      'Aplicativos que devem receber atualizações novamente mesmo que uma regra geral os ignore';

  @override
  String get configFileAcceptKeywords => 'Canais de atualização por aplicativo';

  @override
  String get configFileAcceptKeywordsBody =>
      'Quais canais de lançamento cada aplicativo aceita, como versões beta';

  @override
  String get configFilePackageUse => 'Opções por aplicativo';

  @override
  String get configFilePackageUseBody =>
      'Opções que se aplicam apenas a aplicativos específicos';

  @override
  String get configFilePackageEnv => 'Configurações por aplicativo';

  @override
  String get configFilePackageEnvBody =>
      'Arquivos de configuração usados apenas para aplicativos específicos';

  @override
  String get configFilePackageLicense => 'Licenças por aplicativo';

  @override
  String get configFilePackageLicenseBody =>
      'Quais licenças são aceitas para apps específicos';

  @override
  String get configFileMirrors => 'Espelhos de download';

  @override
  String get configFileMirrorsBody => 'Servidores de download alternativos';

  @override
  String get configFileWorldBody =>
      'Os apps que o UpgradeAll mantém atualizados';

  @override
  String get configFileWorldSetsBody => 'Grupos de apps acompanhados';

  @override
  String configFileSet(String name) {
    return 'Grupo de apps: $name';
  }

  @override
  String get configFileSetBody => 'Apps neste grupo';

  @override
  String get configFileReposConf => 'Fontes do aplicativo';

  @override
  String get configFileReposConfBody =>
      'De onde as listas de apps são baixadas';

  @override
  String get configFilePermissions => 'Permissões da fonte';

  @override
  String get configFilePermissionsBody =>
      'Quais permissões você permitiu para fontes e scripts';

  @override
  String get configFileOther => 'Outro arquivo de configurações';

  @override
  String get configKeywordStable => 'Versões estáveis';

  @override
  String get configKeywordBeta => 'Versões beta';

  @override
  String get configKeywordPrerelease => 'Versões de pré-visualização';

  @override
  String get configKeywordAll => 'Todos os canais';

  @override
  String get configFeatureUserpriv =>
      'Executar builds com permissões limitadas';

  @override
  String get configFeatureTest => 'Executar testes de app durante a construção';

  @override
  String get configFeatureUnknownWarn => 'Avisar sobre opções desconhecidas';

  @override
  String get hookPhasePkgPretend => 'Antes de verificar uma instalação';

  @override
  String get hookPhasePkgSetup => 'Antes de preparar uma instalação';

  @override
  String get hookPhasePkgNofetch => 'Quando um download estiver ausente';

  @override
  String get hookPhaseSrcUnpack => 'Durante a descompactação';

  @override
  String get hookPhaseSrcPrepare => 'Durante o preparo dos arquivos';

  @override
  String get hookPhaseSrcInstall => 'Durante a instalação dos arquivos';

  @override
  String get hookPhasePkgPreinst => 'Pouco antes da instalação';

  @override
  String get hookPhasePkgPostinst => 'Logo após a instalação';

  @override
  String get hookPhasePostsync => 'Após sincronizar as fontes';

  @override
  String get hookPhaseRepoPostsync => 'Após sincronizar uma fonte';

  @override
  String hookErrors(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count erros',
      one: '1 erro',
    );
    return '$_temp0';
  }

  @override
  String get diagSeverityError => 'Erro';

  @override
  String get diagSeverityWarning => 'Aviso';

  @override
  String get diagSeverityInfo => 'Informação';

  @override
  String diagPosition(int line, int column) {
    return 'Linha $line, coluna $column';
  }

  @override
  String get configMessageUnknown =>
      'UpgradeAll relatou um problema com este arquivo.';

  @override
  String get cfgMsgConfigAcceptKeywordsDescription =>
      'Quais canais de lançamento aceitar, como versões stable, beta ou preview.';

  @override
  String get cfgMsgConfigAcceptLicenseDescription =>
      'Quais licenças são aceitas.';

  @override
  String get cfgMsgConfigDistdirDescription =>
      'Pasta onde os arquivos baixados são armazenados.';

  @override
  String get cfgMsgConfigEmergeDefaultOptsDescription =>
      'Opções padrão usadas durante a instalação.';

  @override
  String get cfgMsgConfigFeaturesDescription =>
      'Opções extras que alteram como instalações e builds são executados.';

  @override
  String get cfgMsgConfigFeaturesTestDescription =>
      'Executar os testes do aplicativo durante a construção.';

  @override
  String get cfgMsgConfigFeaturesUnknownFeaturesWarnDescription =>
      'Avisar quando uma opção não for reconhecida.';

  @override
  String get cfgMsgConfigFeaturesUserprivDescription =>
      'Executar builds com permissões limitadas por segurança.';

  @override
  String get cfgMsgConfigGentooMirrorsDescription =>
      'Servidores alternativos usados para downloads.';

  @override
  String get cfgMsgConfigMakeoptsDescription =>
      'Quantos trabalhos podem ser executados ao mesmo tempo.';

  @override
  String get cfgMsgConfigNotesDescription =>
      'Uma nota pessoal anexada a um aplicativo rastreado.';

  @override
  String get cfgMsgConfigPortageLogdirDescription =>
      'Pasta onde os logs de build são armazenados.';

  @override
  String get cfgMsgConfigPortageTmpdirDescription =>
      'Pasta usada para arquivos temporários durante a construção.';

  @override
  String get cfgMsgConfigReposConfPriorityDescription =>
      'Quando as fontes se sobrepõem, aquela com maior prioridade vence.';

  @override
  String get cfgMsgConfigReposConfSyncHooksOnlyOnChangeDescription =>
      'Executar scripts pós-sincronização apenas quando a fonte realmente mudou.';

  @override
  String get cfgMsgConfigTagsDescription =>
      'Etiquetas que você adiciona aos aplicativos rastreados.';

  @override
  String get cfgMsgConfigUseDescription =>
      'Recursos opcionais para ativar ou desativar.';

  @override
  String get cfgMsgConfigUseOrderDescription =>
      'A ordem em que as configurações de recursos são aplicadas.';

  @override
  String get cfgMsgHookApiEapplyUserDescription =>
      'Aplica seus patches a um aplicativo.';

  @override
  String get cfgMsgHookApiGetterBuiltinDescription =>
      'Funções auxiliares integradas para scripts.';

  @override
  String get cfgMsgHookCtxAbortDescription => 'Interrompe a operação atual.';

  @override
  String get cfgMsgHookCtxHostHttpGetDescription =>
      'Baixa conteúdo de um endereço da web.';

  @override
  String get cfgMsgHookCtxLogDescription =>
      'Escreve uma mensagem no registro de atividades.';

  @override
  String get cfgMsgHookCtxWorkDirDescription =>
      'A pasta em que o script está trabalhando.';

  @override
  String get cfgMsgHookDisabledMarkerDescription =>
      'Marca uma etapa do script como desativada.';

  @override
  String get cfgMsgWorldPinVersionDescription =>
      'Uma versão que você inseriu manualmente para comparar atualizações.';

  @override
  String get cfgMsgConfigDownloadAutoRetryMaxAttemptsDescription =>
      'Quantas vezes uma tentativa de download falhada deve ser refeita.';

  @override
  String get cfgMsgConfigDownloadResumeDescription =>
      'Continuar downloads interrompidos em vez de reiniciar.';

  @override
  String get cfgMsgConfigDownloadRetryBackoffMsDescription =>
      'Quanto tempo esperar antes de tentar novamente um download falhado.';

  @override
  String get cfgMsgConfigFetchcommandDescription =>
      'Comando personalizado usado para baixar arquivos.';

  @override
  String get cfgMsgConfigResumecommandDescription =>
      'Comando personalizado usado para continuar downloads interrompidos.';

  @override
  String get cfgMsgConfigHttpProxyDescription =>
      'Servidor proxy usado para downloads HTTP.';

  @override
  String get cfgMsgConfigHttpsProxyDescription =>
      'Servidor proxy usado para downloads HTTPS.';

  @override
  String get cfgMsgConfigMirrorsDescription =>
      'Servidores de download alternativos.';

  @override
  String get cfgMsgConfigPackageAcceptKeywordsDescription =>
      'Canais de lançamento aceitos para aplicativos específicos.';

  @override
  String get cfgMsgConfigPackageEnvDescription =>
      'Configurações usadas para aplicativos específicos.';

  @override
  String get cfgMsgConfigPackageLicenseDescription =>
      'Licenças aceitas para aplicativos específicos.';

  @override
  String get cfgMsgConfigPackageMaskDescription =>
      'Aplicativos e versões que são ignorados ao verificar atualizações.';

  @override
  String get cfgMsgConfigPackageUnmaskDescription =>
      'Aplicativos que recebem atualizações novamente.';

  @override
  String get cfgMsgConfigPackageUseDescription =>
      'Opções para aplicativos específicos.';

  @override
  String get cfgMsgConfigPermissionsDescription =>
      'Permissões permitidas para fontes e scripts.';

  @override
  String get cfgMsgConfigReposConfDescription =>
      'As fontes de aplicativos das quais o UpgradeAll faz download.';

  @override
  String get cfgMsgConfigReposConfAdvancedAttributesNote =>
      'Esta fonte usa configurações extras que só podem ser editadas como texto.';

  @override
  String get cfgMsgConfigReposConfBooleanDescription =>
      'Uma configuração de sim/não.';

  @override
  String get cfgMsgConfigSetsDescription =>
      'Grupos nomeados de aplicativos rastreados.';

  @override
  String get cfgMsgConfigWorldDescription =>
      'Os aplicativos que o UpgradeAll mantém atualizados.';

  @override
  String get cfgMsgConfigWorldSetsDescription =>
      'Grupos de aplicativos rastreados.';

  @override
  String get cfgMsgConfigAdvanced =>
      'Este arquivo foi personalizado manualmente.';

  @override
  String get cfgMsgConfigAdvancedMember =>
      'Um arquivo nesta pasta foi personalizado manualmente.';

  @override
  String get cfgMsgConfigAlwaysAdvancedHook =>
      'Scripts são sempre editados como texto.';

  @override
  String get cfgMsgConfigAlwaysAdvancedPatch =>
      'Patches são sempre editados como texto.';

  @override
  String get cfgMsgConfigConflict =>
      'Este arquivo foi alterado em outro lugar. Recarregue-o antes de salvar.';

  @override
  String get cfgMsgConfigFeatureUnknown => 'Esta opção não é reconhecida.';

  @override
  String get cfgMsgConfigFeatureUserprivForced =>
      'Executar builds com permissões limitadas está sempre ativado.';

  @override
  String get cfgMsgConfigFeaturesUserprivLocked =>
      'Executar builds com permissões limitadas está sempre ativado.';

  @override
  String get cfgMsgConfigFormatVerificationFailed =>
      'O arquivo não pôde ser organizado com segurança, então não foi alterado.';

  @override
  String get cfgMsgConfigInvalid => 'Esta configuração não é válida.';

  @override
  String get cfgMsgConfigInvalidMakeopts =>
      'Insira um número de trabalhos paralelos, como 4.';

  @override
  String get cfgMsgConfigInvalidParams => 'A solicitação não era válida.';

  @override
  String get cfgMsgConfigInvalidPath => 'Este local de arquivo não é válido.';

  @override
  String get cfgMsgConfigInvalidValueType => 'Este valor tem o tipo errado.';

  @override
  String get cfgMsgConfigIoError => 'O arquivo não pôde ser lido ou escrito.';

  @override
  String get cfgMsgConfigLuaDisabled =>
      'As configurações de script estão desligadas.';

  @override
  String get cfgMsgConfigMakeoptsNoTruncate =>
      'Um valor acima do máximo do controle deslizante é mantido como está.';

  @override
  String get cfgMsgConfigMissingPackageEnv =>
      'Um arquivo de configurações usado por um aplicativo está ausente.';

  @override
  String get cfgMsgConfigPackageEnvUnreadable =>
      'Um arquivo de configurações usado por um aplicativo não pôde ser lido.';

  @override
  String get cfgMsgConfigParseError =>
      'O arquivo contém texto que não pôde ser compreendido.';

  @override
  String get cfgMsgConfigReadonlyFile => 'Este arquivo não pode ser alterado.';

  @override
  String get cfgMsgConfigReadonlyVariable =>
      'Esta configuração não pode ser alterada.';

  @override
  String get cfgMsgConfigSymlinkRejected =>
      'Links para outros arquivos não são permitidos aqui.';

  @override
  String get cfgMsgConfigSyntaxError => 'Há um erro de escrita neste arquivo.';

  @override
  String get cfgMsgConfigTextStateInvalid =>
      'Esta lista contém algo que não pôde ser lido.';

  @override
  String get cfgMsgConfigUnexpectedAssignment =>
      'Há uma configuração inesperada aqui.';

  @override
  String get cfgMsgConfigUnexpectedExpression => 'Há conteúdo inesperado aqui.';

  @override
  String get cfgMsgConfigUnexpectedFileKind =>
      'Este arquivo não é do tipo esperado.';

  @override
  String get cfgMsgConfigUnexpectedSemicolon =>
      'Há um ponto e vírgula inesperado aqui.';

  @override
  String get cfgMsgConfigUnexpectedStatement =>
      'Há uma instrução inesperada aqui.';

  @override
  String get cfgMsgConfigUnexpectedTarget =>
      'Este item aponta para algo inesperado.';

  @override
  String get cfgMsgConfigUnknownReposConfAttribute =>
      'Esta configuração de fonte não é reconhecida.';

  @override
  String get cfgMsgConfigUnknownVariable =>
      'Esta configuração não é reconhecida.';

  @override
  String get cfgMsgConfigUnsupportedPath => 'Este arquivo não é suportado.';

  @override
  String get diagPermissionNetwork =>
      'Este aplicativo precisa de acesso à internet para verificar atualizações. Permita o acesso à rede para sua fonte.';

  @override
  String get diagPermissionGeneric =>
      'Este aplicativo precisa de uma permissão que ainda não foi concedida.';

  @override
  String get diagSourceNotFound =>
      'A fonte de atualização não conseguiu encontrar este aplicativo.';

  @override
  String get diagSourceHttpError =>
      'A fonte de atualização não pôde ser acessada ou retornou um erro.';

  @override
  String get diagGeneric =>
      'UpgradeAll percebeu um problema ao verificar este aplicativo.';

  @override
  String get channelStable => 'Estável';

  @override
  String get channelBeta => 'Beta';

  @override
  String get channelPrerelease => 'Visualizar';

  @override
  String get severityCritical => 'Crítico';

  @override
  String get severityHigh => 'Alto';

  @override
  String get severityMedium => 'Médio';

  @override
  String get severityLow => 'Baixo';

  @override
  String get logLevelTrace => 'RASTREAMENTO';

  @override
  String get logLevelDebug => 'DEPURAÇÃO';

  @override
  String get logLevelInfo => 'INFORMAÇÃO';

  @override
  String get logLevelWarn => 'AVISO';

  @override
  String get logLevelError => 'ERRO';

  @override
  String get autogenTitle => 'Adicionar aplicativos automaticamente';

  @override
  String get autogenPreviewInstalled =>
      'Encontrar aplicativos neste dispositivo';

  @override
  String get autogenRefreshFdroid => 'Atualizar catálogo F-Droid';

  @override
  String get autogenPreviewFdroid => 'Combinar com F-Droid';

  @override
  String get autogenBridgeUnavailable =>
      'Adicionar aplicativos automaticamente não está disponível nesta conexão.';

  @override
  String get autogenWorking => 'Trabalhando…';

  @override
  String autogenFdroidStatus(String source, int apps, int releases) {
    return 'Lista de aplicativos F-Droid ($source): $apps aplicativos, $releases versões';
  }

  @override
  String autogenCacheKey(String key) {
    return 'Catálogo salvo: $key';
  }

  @override
  String autogenScanStats(int seen, int returned, int system, int self) {
    return 'Verificado $seen aplicativos, mantidos $returned, pulado $system aplicativos do sistema e o próprio UpgradeAll ($self)';
  }

  @override
  String get autogenCandidates => 'Pode ser adicionado';

  @override
  String get autogenSkipped => 'Ignorado';

  @override
  String get autogenDiagnostics => 'Problemas';

  @override
  String get autogenGithubSection => 'Gerar a partir de um repositório GitHub';

  @override
  String get autogenGithubOwner => 'Proprietário do GitHub';

  @override
  String get autogenGithubRepo => 'Repositório do GitHub';

  @override
  String get autogenAndroidPackage => 'Nome do pacote Android';

  @override
  String get autogenDisplayName => 'Nome de exibição (opcional)';

  @override
  String get autogenPreviewGithub => 'Visualizar aplicativo do GitHub';

  @override
  String get autogenGithubIncomplete =>
      'Preencha o proprietário, o repositório e o nome do pacote Android.';

  @override
  String get autogenFailed => 'Não foi possível adicionar aplicativos.';

  @override
  String get autogenConfirmTitle => 'Adicionar esses aplicativos?';

  @override
  String autogenTargetRepo(String repo) {
    return 'Salvo em: $repo';
  }

  @override
  String get apply => 'Adicionar';

  @override
  String get setupInstalledTitle => 'Configurar aplicativos instalados';

  @override
  String setupPreviewUnavailable(String error) {
    return 'Não foi possível carregar a lista de aplicativos instalados: $error';
  }

  @override
  String setupApplyFailed(String error) {
    return 'Não foi possível salvar sua seleção: $error';
  }

  @override
  String get setupInstalledFallback => 'Instalado neste dispositivo';

  @override
  String get setupTrackSelected => 'Rastrear aplicativos selecionados';

  @override
  String get setupApplying => 'Salvando…';

  @override
  String get migrationTitle => 'Importar da versão antiga';

  @override
  String get migrationFailed => 'Falha ao importar da versão antiga';

  @override
  String get migrationPreparing =>
      'Preparando o banco de dados do aplicativo antigo';

  @override
  String get migrationNoDatabase => 'Nenhum dado de versão antiga encontrado';

  @override
  String get migrationAlreadyDone => 'A versão antiga já foi importada';

  @override
  String migrationImported(int count) {
    return 'Migração legada importada $count registros';
  }

  @override
  String migrationTrackedAfter(int count) {
    return '$count aplicativos monitorados após a importação';
  }

  @override
  String migrationMissingDefinition(String id) {
    return 'Nenhuma informação do aplicativo encontrada para $id';
  }

  @override
  String get migrationStart => 'Iniciar importação';

  @override
  String get migrationRunning => 'Importando…';

  @override
  String get migrationBridgeUnavailable =>
      'A importação da versão antiga não está disponível nesta conexão.';

  @override
  String get migrationReady =>
      'Traga os aplicativos que você monitorava no UpgradeAll 0.x.';

  @override
  String get migrationReports => 'Resultados da importação';

  @override
  String migrationReportImported(String message, int count) {
    return '$message • importado $count';
  }

  @override
  String migrationWarning(String message) {
    return 'Observação: $message';
  }

  @override
  String get taskInstallAndroidOnly =>
      'Instalar está disponível apenas no aplicativo para Android.';

  @override
  String get taskInstalling => 'Instalando…';

  @override
  String get taskChooseSaveLocation => 'Escolha onde salvar…';

  @override
  String get taskOpening => 'Abrindo…';

  @override
  String get taskMoreInstallOptions => 'Mais opções de instalação';

  @override
  String get taskSaveTo => 'Salvar em…';

  @override
  String get taskOpenWith => 'Abrir com outro aplicativo';

  @override
  String get taskWorking => 'Trabalhando…';

  @override
  String get taskInstall => 'Instalar';

  @override
  String get taskSaved => 'Salvo no local escolhido.';

  @override
  String get taskModuleInstalled =>
      'Módulo instalado. Reinicie seu dispositivo para ativá-lo.';

  @override
  String get taskInstalled => 'Instalado com sucesso.';

  @override
  String get taskOpened => 'Aberto com outro aplicativo.';

  @override
  String get taskSaveCancelled => 'Salvamento cancelado.';

  @override
  String get taskInstallCancelled => 'Instalação cancelada.';

  @override
  String get taskSaveFailed => 'Falha ao salvar';

  @override
  String get taskOpenFailed => 'Falha ao abrir';

  @override
  String get taskInstallFailed => 'Falha na instalação';

  @override
  String taskFailureDetail(String prefix, String detail) {
    return '$prefix: $detail';
  }

  @override
  String get show => 'Mostrar';

  @override
  String get hide => 'Ocultar';

  @override
  String get serverUnreachable =>
      'Não é possível alcançar o servidor. Verifique a conexão e tente novamente.';

  @override
  String get errorDetailHidden => 'Por favor, tente novamente.';

  @override
  String get autogenSkipDuplicate => 'Este app foi listado mais de uma vez.';

  @override
  String get discoverInvalidReason =>
      'Não foi possível ler as informações deste app.';

  @override
  String get setupCapCheckUpdates => 'Verificar atualizações';

  @override
  String get setupCapDownload => 'Baixar';

  @override
  String get setupCapDownloadFree => 'Baixar apps gratuitos';

  @override
  String get setupCapDownloadPaid => 'Baixar apps pagos';

  @override
  String get setupCapVersionHistory => 'Ver versões anteriores';

  @override
  String get setupCapHigherRateLimit => 'Limites de solicitação menores';

  @override
  String get setupCapPrivateProjects => 'Acessar projetos privados';

  @override
  String get setupCapInstalledVersion => 'Ler a versão instalada';

  @override
  String get setupCapInstallModule => 'Instalar módulos';

  @override
  String get setupModeAnonymous => 'Sem entrar';

  @override
  String get setupModeAccount => 'Conectado com uma conta';

  @override
  String get setupModeToken => 'Chave de acesso';

  @override
  String get setupModeCookie => 'Login pelo navegador';

  @override
  String get setupModeWebLogin => 'Login pela web';

  @override
  String get setupModeDispenser => 'Serviço de login compartilhado';

  @override
  String get setupModeRoot => 'Usa acesso root';

  @override
  String get setupModeFallback => 'Backup de login';

  @override
  String get setupPrefDispenserUrl =>
      'Endereço do serviço de login compartilhado';

  @override
  String get autogenSourceCache => 'cópia salva';

  @override
  String get autogenSourceRefreshed => 'acabou de atualizar';

  @override
  String get autogenSourceStale => 'cópia salva mais antiga';

  @override
  String get diagNotCheckedYet => 'Ainda não verificado';

  @override
  String get summaryNoTrackedApps => 'Nenhum app rastreado ainda';

  @override
  String get diagnosticDetails => 'Detalhes';

  @override
  String get diagnosticCopyDetails => 'Copiar detalhes';

  @override
  String get backupTitle => 'Backup e restauração';

  @override
  String get backupEntryBody =>
      'Salve suas configurações e apps rastreados em um arquivo ou em um servidor WebDAV, ou restaure-os';

  @override
  String get permissionsTitle => 'Permissões';

  @override
  String permissionsSummaryPending(int count) {
    return '$count aguardando sua aprovação';
  }

  @override
  String permissionsSummaryAllGranted(int count) {
    return 'Todos $count permitido';
  }

  @override
  String get permissionsSummaryNone => 'Nada precisa de aprovação';

  @override
  String get permissionsIntro =>
      'Fontes e scripts do aplicativo pedem permissão antes de usar a rede ou executar. Permita apenas o que você confia.';

  @override
  String get permissionsScriptsSection => 'Scripts do aplicativo';

  @override
  String get permissionsSourcesSection => 'Fontes';

  @override
  String get permissionAllowNetworkBody =>
      'Permite que os scripts de atualização dentro dos aplicativos acessem a internet. Sem isso, esses aplicativos não podem verificar novas versões.';

  @override
  String permissionConnectHost(String host) {
    return 'Conectar a $host';
  }

  @override
  String permissionUseSource(String name) {
    return 'Usar a fonte $name';
  }

  @override
  String permissionInstallPackage(String package) {
    return 'Instalar $package';
  }

  @override
  String get permissionHookPostsync => 'Executar scripts após sincronizar';

  @override
  String get permissionHookRepoPostsync =>
      'Executar scripts do repositório após sincronizar';

  @override
  String permissionBridge(String name) {
    return 'Usar a conexão $name';
  }

  @override
  String get permissionGrantAction => 'Permitir';

  @override
  String get permissionsEmpty => 'Nenhuma permissão foi solicitada.';

  @override
  String devicesCount(int count) {
    return '$count dispositivos';
  }

  @override
  String get settingsBackgroundNotifications => 'Plano de fundo e notificações';

  @override
  String get settingsInstallation => 'Instalação';

  @override
  String backgroundSummaryEvery(String state, int hours) {
    return '$state · cada $hours h';
  }

  @override
  String get backgroundSummaryOn => 'Ativo';

  @override
  String get backgroundSummaryOff => 'Desativado';

  @override
  String get backgroundSummaryAndroidOnly => 'Disponível no Android';

  @override
  String get installerSystemName => 'Instalador do sistema';

  @override
  String get installerShizukuName => 'Shizuku';

  @override
  String get installerRootName => 'Root';

  @override
  String get permissionBannerGranted => 'Acesso à internet permitido';

  @override
  String get permissionBannerManage => 'Toque para gerenciar permissões';

  @override
  String get errorGeneric => 'Algo deu errado. Por favor, tente novamente.';

  @override
  String errorRepositoryNotSynced(String repo) {
    return 'O repositório $repo ainda não foi sincronizado. Sincronize-o em Descobrir aplicativos e, em seguida, tente novamente.';
  }

  @override
  String get errorRepositoryNotSyncedUnknown =>
      'Um repositório ainda não foi sincronizado. Sincronize-o em Descobrir aplicativos e tente novamente.';

  @override
  String get errorRepoSyncGitUnavailable =>
      'O repositório não pôde ser baixado porque o Git não está disponível neste dispositivo.';

  @override
  String get errorNetworkFailed =>
      'Não foi possível acessar a rede. Verifique a conexão e tente novamente.';

  @override
  String get errorGithubRateLimited =>
      'Limite de taxa da API do GitHub atingido. Adicione um token do GitHub em Fontes ou tente novamente mais tarde.';

  @override
  String get errorSourceAuthRequired =>
      'A fonte de atualização requer autenticação. Verifique sua conta ou token em Fontes.';

  @override
  String get errorInvalidProxy =>
      'A URL do proxy HTTP configurada é inválida. Verifique as configurações do seu proxy.';

  @override
  String get errorTlsFailed =>
      'Conexão segura (TLS/certificado) falhou. Verifique sua rede, o relógio do sistema ou as configurações de TLS.';

  @override
  String discoverSyncFailedBanner(String alias, String error) {
    return 'Não foi possível sincronizar $alias. $error';
  }

  @override
  String get discoverSyncFailedUnknown =>
      'A sincronização não foi concluída, portanto nenhum aplicativo foi baixado. Tente novamente.';

  @override
  String get autogenApply => 'Adicionar todos os aplicativos listados';

  @override
  String autogenApplied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count aplicativos adicionados',
      one: '1 aplicativo adicionado',
    );
    return '$_temp0';
  }

  @override
  String get autogenPackagesToWrite => 'Aplicativos a adicionar:';

  @override
  String get autogenApplyAction => 'Adicionar';

  @override
  String autogenSkipCovered(String repo) {
    return 'Já fornecido por $repo. Você pode acompanhar esse aplicativo em vez disso.';
  }

  @override
  String get autogenSkipCoveredUnknown =>
      'Já fornecido por outra fonte. Você pode rastrear esse aplicativo em vez disso.';

  @override
  String get autogenSkipOther => 'Ignorado';

  @override
  String get autogenOpenExisting => 'Abrir';

  @override
  String get autogenTrackFailed =>
      'Não foi possível rastrear este aplicativo. Tente novamente.';

  @override
  String get fdroidRefreshNeedsPermission =>
      'Atualizar o catálogo do F-Droid requer permissão para usar o F-Droid e se conectar a f-droid.org.';

  @override
  String get autogenCandidatesTitle => 'Aplicativos que você pode adicionar';

  @override
  String get webSignInTitle => 'Faça login no UpgradeAll';

  @override
  String get webSignInBody =>
      'Insira o token de acesso configurado neste servidor.';

  @override
  String get webSignInTokenLabel => 'Token de acesso';

  @override
  String get webSignInTokenHint => 'Cole seu token do servidor';

  @override
  String get webSignInTokenRequired =>
      'Por favor, insira o token de acesso do servidor.';

  @override
  String get webSignInAction => 'Entrar';

  @override
  String get webSignOutAction => 'Sair';

  @override
  String get statusUnknown => 'Desconhecido';

  @override
  String get statusUnknownLine => 'Versão instalada desconhecida';

  @override
  String unknownStatusWithLatestLine(String latest) {
    return 'Último $latest · versão instalada desconhecida';
  }

  @override
  String get sectionStatusUnknown => 'Status desconhecido';

  @override
  String statusUnknownSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pacotes têm status desconhecido',
      one: '1 pacote tem status desconhecido',
    );
    return '$_temp0';
  }

  @override
  String get webStaleDataTitle => 'Mostrando dados salvos';

  @override
  String webStaleDataBody(String error) {
    return 'Não foi possível atualizar a partir do servidor. Toque para tentar novamente. $error';
  }

  @override
  String get webRetryAction => 'Tentar novamente';

  @override
  String get webSignInUnauthorized =>
      'Esse token não foi aceito. Verifique o token de acesso configurado no servidor.';

  @override
  String get webSignInForbidden =>
      'Este servidor não permite conexões do seu endereço de rede.';

  @override
  String get backupConfirmTitle => 'Restaurar backup?';

  @override
  String backupConfirmBody(String source, int count, String created) {
    return '$source contém $count arquivos$created.\n\nA restauração sobrescreve os arquivos de configuração correspondentes neste dispositivo. Os arquivos que não estiverem no backup são mantidos.';
  }

  @override
  String backupConfirmCreated(String date) {
    return ' (criado $date)';
  }

  @override
  String backupConfirmLocalRecipes(int count) {
    return 'Arquivos de pacote locais ou gerados: $count';
  }

  @override
  String get backupConfirmScriptsWarning =>
      'Aviso: este backup inclui scripts que podem ser executados dentro do UpgradeAll:';

  @override
  String backupConfirmPermissions(int count) {
    return 'Concessões de permissão neste backup ($count):';
  }

  @override
  String get backupConfirmRestorePermissions =>
      'Também restaurar estas concessões de permissão';

  @override
  String get backupCancel => 'Cancelar';

  @override
  String get backupRestoreAction => 'Restaurar';

  @override
  String get backupSourceDefault => 'O backup';

  @override
  String backupWarningsTitle(int count) {
    return 'Notas ($count):';
  }

  @override
  String backupRestored(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count arquivos',
      one: '1 arquivo',
    );
    return 'Restaurado $_temp0.';
  }

  @override
  String backupRestoredSkipped(int count, String skipped) {
    return 'Restaurado $count arquivos. Ignorados: $skipped.';
  }

  @override
  String backupSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count arquivos',
      one: '1 arquivo',
    );
    return 'Backup salvo ($_temp0).';
  }

  @override
  String backupTooLarge(int limit) {
    return 'O backup é grande demais para salvar ou restaurar (limite $limit MB).';
  }

  @override
  String get backupPermissionsNotRestored =>
      'As concessões de permissão não foram restauradas. Suas permissões atuais neste dispositivo foram mantidas.';

  @override
  String get backupFilePermissions => 'Concessões de permissão';

  @override
  String get backupFileSources => 'Configurações de fonte do aplicativo';

  @override
  String get backupFileTrackedApps => 'Aplicativos rastreados';

  @override
  String backupWarningItem(String file, String message) {
    return '$file: $message';
  }

  @override
  String get backupKeptCredentials =>
      'Mantidas as credenciais de login já salvas neste dispositivo.';

  @override
  String get backupRemovedCredentials =>
      'Credenciais de login removidas porque backups não incluem segredos. Você pode precisar inseri-las novamente após restaurar.';

  @override
  String get backupPossibleSecret =>
      'Este arquivo pode conter um token de acesso secreto. Mantenha o backup privado e mova o token para armazenamento seguro.';

  @override
  String get backupPortableSources =>
      'Localização salva de um aplicativo ajustada para que este backup possa ser usado em outro dispositivo.';

  @override
  String get backupSkippedLink =>
      'Este link para outro arquivo ou pasta não foi incluído no backup.';

  @override
  String get backupSkippedBinary =>
      'Este arquivo não foi incluído no backup porque não é um arquivo de texto.';

  @override
  String get backupWarningUnknown =>
      'Houve um problema com parte deste backup. Verifique suas configurações de backup e restauração.';

  @override
  String get backupUnknownDate => 'data desconhecida';

  @override
  String backupDateTime(String date, String time) {
    return '$date, $time';
  }

  @override
  String get backupListSeparator => ', ';

  @override
  String get backupSentenceSeparator => ' ';

  @override
  String get taskInstallUnverifiedTitle =>
      'Confirmar instalação não verificada';

  @override
  String get taskInstallUnverifiedBody =>
      'Este APK não possui checksum publicado e não foi verificado como baixado via HTTPS. Continue apenas se confiar na fonte.';

  @override
  String get taskInstallUnverifiedConfirm => 'Instalar mesmo assim';

  @override
  String get taskInstallErrorUnverifiedConfirmationRequired =>
      'Confirmação é necessária porque este APK não possui checksum e não foi verificado via HTTPS.';

  @override
  String get taskInstallErrorPlanMissing =>
      'Este download não pode ser instalado diretamente. Use “Abrir com outro aplicativo” ou “Salvar em…”.';

  @override
  String get taskInstallErrorSha256Mismatch =>
      'O arquivo baixado falhou na verificação. Por favor, baixe-o novamente.';

  @override
  String get taskInstallErrorArtifactMissing =>
      'O arquivo baixado não está mais disponível. Por favor, baixe-o novamente.';

  @override
  String get taskInstallErrorArtifactChanged =>
      'O arquivo baixado mudou após o download. Por favor, baixe-o novamente.';

  @override
  String get taskInstallErrorTaskNotReady =>
      'Este download não está mais aguardando instalação.';

  @override
  String get taskInstallErrorPermissionRequired =>
      'Permita que o UpgradeAll instale aplicativos desconhecidos nas configurações do sistema e tente novamente.';

  @override
  String get taskInstallErrorPackageMismatch =>
      'Este APK não corresponde ao nome do pacote do aplicativo rastreado e foi bloqueado.';

  @override
  String get taskInstallErrorInvalidArtifact =>
      'O arquivo baixado não é um pacote APK válido.';

  @override
  String get taskInstallErrorNoHandler =>
      'Nenhum aplicativo neste dispositivo pode abrir este arquivo.';

  @override
  String get taskInstallErrorRootUnavailable =>
      'O acesso root não está disponível. Escolha outro instalador nas Configurações.';

  @override
  String get taskInstallErrorShizukuUnavailable =>
      'Shizuku não está disponível ou não está autorizado. Abra o Shizuku ou escolha outro instalador nas Configurações.';

  @override
  String get taskOpenWithoutPlanTitle => 'Abrir com outro aplicativo?';

  @override
  String get taskOpenWithoutPlanBody =>
      'O UpgradeAll não pode instalar este arquivo diretamente. Você pode tentar abri-lo com outro aplicativo. Continue somente se confiar na fonte.';

  @override
  String get taskOpenWithoutPlanConfirm => 'Abrir com outro aplicativo';

  @override
  String get taskOpenCancelled => 'Abertura cancelada.';

  @override
  String get taskInstallPermissionTitle =>
      'Permita que o UpgradeAll instale aplicativos';

  @override
  String get taskInstallPermissionBody =>
      'O Android precisa da sua permissão antes que o UpgradeAll possa instalar aplicativos. Abra as configurações e ative \"Permitir desta fonte\". Quando você voltar, a instalação continuará.';

  @override
  String get taskInstallOpenPermissionSettings => 'Abrir configurações';

  @override
  String get taskInstallPermissionStillDenied =>
      'O UpgradeAll ainda não tem permissão para instalar aplicativos. Você pode abrir as configurações novamente ou salvar o arquivo.';

  @override
  String get taskInstallPermissionSettingsFailed =>
      'Não foi possível abrir as configurações do Android. Permita que o UpgradeAll instale aplicativos desconhecidos nas configurações do sistema e tente novamente.';

  @override
  String get setupReviewPermissions => 'Revisar permissões';

  @override
  String get downloadAction => 'Baixar';

  @override
  String updateCheckReadyToDownload(String version) {
    return 'Última versão $version está pronto para download';
  }

  @override
  String get updateCheckDownloadReady =>
      'Uma atualização está pronta para download';

  @override
  String get updateCheckUpToDate => 'Já está atualizado';

  @override
  String get updateCheckNoCandidates =>
      'Nenhuma versão para download encontrada';

  @override
  String permissionsRequiredCount(int count) {
    return '$count permissões necessárias';
  }

  @override
  String get submittedTask => 'Adicionado às suas tarefas.';

  @override
  String get permissionsGranted => 'Permissões concedidas';

  @override
  String updateChecksFailed(int failed, int total, String detail) {
    return 'Não foi possível verificar $failed de $total aplicativos. $detail';
  }

  @override
  String get installAvailability => 'Outras formas de instalar';

  @override
  String get httpTimeoutTitle => 'Tempo de solicitação esgotado';

  @override
  String get httpTimeoutBody =>
      'Quanto tempo esperar por uma resposta de uma fonte. Tente 60 segundos em uma conexão lenta.';

  @override
  String get httpTimeoutUnit => 's';

  @override
  String get httpTimeoutInvalid => 'Pelo menos 1';

  @override
  String httpTimeoutSeconds(int seconds) {
    return '$seconds s';
  }

  @override
  String get sourcesAccess => 'Permissões e dispositivos';

  @override
  String get webdavSaveFailed =>
      'Não foi possível salvar as configurações do WebDAV.';

  @override
  String get webSignInUnreachable =>
      'Não foi possível alcançar o servidor. Verifique se ele está funcionando e tente novamente.';

  @override
  String get autogenPasteUrlBody =>
      'Preencha o formulário a partir de um link do GitHub ou GitLab';

  @override
  String get addPackageUnknownBody =>
      'Verifique o link ou adicione o aplicativo de outra forma abaixo.';

  @override
  String get settingsNetworkTls => 'Servidor, rede e TLS';

  @override
  String get settingsNetworkTlsBody =>
      'Ordem de confiança do certificado, certificados CA personalizados e servidor RPC local';

  @override
  String get networkTlsTitle => 'Servidor, rede e TLS';

  @override
  String get tlsSectionTitle => 'TLS e certificados';

  @override
  String get tlsPriorityTitle => 'Ordem de confiança do certificado';

  @override
  String get tlsPriorityBody =>
      'Escolha se deseja confiar primeiro nos certificados do sistema operacional (incluindo CAs privadas) ou nos certificados raiz internos.';

  @override
  String get tlsPrioritySystem => 'Sistema primeiro';

  @override
  String get tlsPriorityBuiltin => 'Interno primeiro';

  @override
  String get tlsExtraCaTitle => 'Certificados CA personalizados';

  @override
  String get tlsExtraCaBody =>
      'Adicione caminhos de arquivos de certificado PEM ou DER confiáveis para solicitações HTTPS.';

  @override
  String get tlsExtraCaEmpty =>
      'Nenhum certificado CA personalizado configurado.';

  @override
  String get tlsExtraCaAdd => 'Adicionar caminho do certificado';

  @override
  String get tlsExtraCaAddTitle => 'Adicionar certificado CA personalizado';

  @override
  String get tlsExtraCaPathLabel => 'Caminho do arquivo de certificado';

  @override
  String get tlsExtraCaPathHint => 'Ex.: /etc/ssl/certs/meu-ca.pem';

  @override
  String get tlsExtraCaPathInvalid =>
      'Insira um caminho de arquivo de certificado válido.';

  @override
  String get tlsSaveAction => 'Salvar configurações TLS';

  @override
  String get tlsSaved => 'Configurações de TLS salvas.';

  @override
  String get serverSectionTitle => 'Servidor RPC local';

  @override
  String get serverUnavailableNote =>
      'Os controles do servidor RPC local estão disponíveis apenas quando executados contra uma instância local do getter.';

  @override
  String serverStatusRunning(String address) {
    return 'Executando em $address';
  }

  @override
  String get serverStatusStopped => 'Parado';

  @override
  String get serverStartAction => 'Iniciar';

  @override
  String get serverStopAction => 'Parar';

  @override
  String get serverExposeTitle => 'Expor na rede local';

  @override
  String get serverExposeBody =>
      'Ouvir em todas as interfaces de rede (0.0.0.0) em vez de apenas localhost.';

  @override
  String get serverAdvancedToggle => 'Endereço avançado e token';

  @override
  String get serverBindLabel => 'Endereço de ligação (opcional)';

  @override
  String get serverBindHint => '127.0.0.1:7420 ou 0.0.0.0:7420';

  @override
  String get serverBindInvalid =>
      'Insira um endereço host:porta válido (por exemplo 127.0.0.1:7420 ou [::1]:7420).';

  @override
  String get serverTokenLabel =>
      'Token de autenticação compartilhado (opcional)';

  @override
  String get serverTokenHint => 'Deixe em branco para manter o token atual';

  @override
  String get serverTokenConfigured =>
      'Um token de autenticação compartilhado está configurado.';

  @override
  String get serverTokenClear => 'Limpar token';

  @override
  String get serverAllowlistTitle => 'Restringir por lista de permissões de IP';

  @override
  String get serverAllowlistBody =>
      'Aceitar conexões RPC apenas dos endereços IP ou faixas CIDR listados.';

  @override
  String get serverAllowlistEmpty => 'Nenhum IP permitido adicionado ainda.';

  @override
  String get serverAllowlistAdd => 'Adicionar IP ou sub-rede';

  @override
  String get serverAllowlistAddTitle => 'Adicionar IP ou CIDR permitido';

  @override
  String get serverAllowlistInputLabel => 'Endereço IP ou CIDR';

  @override
  String get serverAllowlistInputHint => '192.168.1.0/24 ou 10.0.0.5';

  @override
  String get serverAllowlistInvalid =>
      'Insira um endereço IPv4/IPv6 válido ou faixa CIDR.';

  @override
  String get serverSaveAction => 'Salvar configurações do servidor';

  @override
  String get serverSaved => 'Configurações do servidor salvas.';

  @override
  String get serverSavedRestartNote =>
      'Configurações do servidor salvas. Reinicie o servidor para aplicar as alterações.';

  @override
  String get backupConfirmPreferences =>
      'Inclui preferências do aplicativo (tema, idioma, tempo limite). Senhas e tokens nunca são incluídos.';

  @override
  String get backupReplaceModeTitle => 'Substituir configuração existente';

  @override
  String get backupReplaceModeBody =>
      'Remove arquivos de configuração local que não estão neste backup. Deixe desmarcado para mesclar com segurança.';

  @override
  String get backupReplaceConfirmTitle => 'Substituir configuração existente?';

  @override
  String get backupReplaceConfirmBody =>
      'Isso excluirá arquivos de configuração local que não estão presentes no backup. Senhas e tokens não são afetados. Continuar?';

  @override
  String get backupReplaceConfirmAction => 'Substituir e restaurar';

  @override
  String backupRemovedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Removido $count arquivos extras.',
      one: '1 arquivo extra removido.',
    );
    return '$_temp0';
  }

  @override
  String get backupPreferencesRestored =>
      'Preferências do aplicativo restauradas.';

  @override
  String get webdavDesktopPasswordNote =>
      'No desktop, a senha do WebDAV é mantida na memória apenas nesta sessão e nunca é incluída nos backups.';

  @override
  String get backupConfirmOtherPermission => 'Outra permissão';

  @override
  String get readyToInstall => 'Pronto para instalar';

  @override
  String get abiMismatchTitle => 'Arquitetura do pacote incorreta';

  @override
  String abiMismatchAndroid(String abi, String abis) {
    return 'Este pacote UpgradeAll não contém a biblioteca getter para a arquitetura deste dispositivo. Arquitetura do dispositivo: $abi (suportado: $abis). Baixe o APK do UpgradeAll para $abi, ou o APK universal.';
  }

  @override
  String abiMismatchLinux(String arch) {
    return 'Este pacote UpgradeAll não corresponde à arquitetura deste dispositivo, então o getter não pode iniciar. Arquitetura do dispositivo: $arch. Baixe o UpgradeAll-$arch.AppImage.';
  }

  @override
  String get discoverAppsAction => 'Descobrir apps';

  @override
  String get sourcesManagementTooltip => 'Gerenciar fontes';

  @override
  String get libraryLastCheckedJustNow => 'Última verificação: agora mesmo';

  @override
  String libraryLastCheckedMinutes(int minutes) {
    return 'Última verificação: há $minutes min';
  }

  @override
  String libraryLastCheckedHours(int hours) {
    return 'Última verificação: há $hours h';
  }

  @override
  String get libraryLastCheckedNotYet => 'Ainda não verificado';

  @override
  String libraryInProgressHeader(int count) {
    return 'Em andamento - $count';
  }

  @override
  String libraryUpdatesAvailableBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count atualizações disponíveis',
      one: '1 atualização disponível',
    );
    return '$_temp0';
  }

  @override
  String libraryUpToDateHeader(int count) {
    return 'Atualizados - $count';
  }

  @override
  String libraryAllAppsHeader(int count) {
    return 'Apps - $count';
  }

  @override
  String libraryRecentTasksHeader(int count) {
    return 'Tarefas recentes - $count';
  }

  @override
  String get librarySortName => 'Ordenar: Nome';

  @override
  String get librarySortStatus => 'Ordenar: Status';

  @override
  String get librarySortSource => 'Ordenar: Fonte';

  @override
  String get discoverSearchOrPasteHint =>
      'Pesquisar apps ou colar uma URL do GitHub / GitLab / F-Droid';

  @override
  String get discoverDirectAddTitle => 'Adicionar de URL ou ID colado';

  @override
  String get discoverDirectAddAction => 'Adicionar agora';

  @override
  String get discoverScanInstalledApps => 'Verificar apps instalados';

  @override
  String get discoverStarredTitle => 'Repositórios favoritos';

  @override
  String get discoverStarredEmpty => 'Nenhum repositório favorito encontrado.';

  @override
  String get discoverStarredLoadMore => 'Carregar mais';

  @override
  String get discoverStarredAdded => 'Adicionado';

  @override
  String get discoverStarredAdd => 'Adicionar';

  @override
  String discoverBindPatTitle(String provider) {
    return 'Vincular conta $provider (PAT)';
  }

  @override
  String get discoverBindPatBody =>
      'Vincule um token de acesso pessoal somente leitura para navegar nos favoritos e aumentar os limites da API.';

  @override
  String discoverBindPatRejectedBody(String provider) {
    return 'O token salvo foi rejeitado por $provider. Vincule um novo PAT somente leitura.';
  }

  @override
  String get discoverBindPatButton => 'Vincular PAT';

  @override
  String get discoverChangePatButton => 'Atualizar PAT';

  @override
  String discoverCreatePatLink(String provider) {
    return 'Criar token somente leitura em $provider';
  }

  @override
  String get discoverPatFieldLabel => 'Token de acesso pessoal (PAT)';

  @override
  String get discoverGitlabHostLabel => 'Host do GitLab (opcional)';

  @override
  String get discoverGitlabHostHint => 'https://gitlab.com';

  @override
  String discoverPatSaved(String provider) {
    return 'Token de $provider salvo';
  }

  @override
  String get tokenScopesCheckButton => 'Ver permissões';

  @override
  String tokenScopesDialogTitle(String provider) {
    return 'Permissões do token $provider';
  }

  @override
  String get tokenScopesInfoTooltip => 'Mostrar IDs de escopo brutos';

  @override
  String get tokenScopesRawIdsHeader => 'IDs de escopo brutos';

  @override
  String get tokenScopesAccountLabel => 'Conta';

  @override
  String get tokenScopesTokenNameLabel => 'Nome do token';

  @override
  String get tokenScopesTokenKindLabel => 'Tipo de token';

  @override
  String get tokenScopesKindFineGrained => 'PAT granular';

  @override
  String get tokenScopesKindClassic => 'PAT clássico';

  @override
  String get tokenScopesKindGitlab => 'PAT do GitLab';

  @override
  String get tokenScopesRateLimitLabel => 'Limite da API';

  @override
  String tokenScopesRateLimitValue(int remaining, int limit) {
    return '$remaining / $limit restantes';
  }

  @override
  String get tokenScopesExpiresLabel => 'Expira em';

  @override
  String get tokenScopesStatusLabel => 'Status';

  @override
  String get tokenScopesStatusActive => 'Ativo';

  @override
  String get tokenScopesStatusRevoked => 'Revogado';

  @override
  String get tokenScopesStatusInactive => 'Inativo';

  @override
  String get tokenScopesPermissionsHeader => 'Permissões';

  @override
  String get tokenScopesStarredAccessGranted =>
      'Ler repositórios favoritos (verificado)';

  @override
  String get tokenScopesStarredAccessDenied =>
      'Acesso aos repositórios favoritos não concedido';

  @override
  String get tokenScopesNoRawIds =>
      'Sem cabeçalhos OAuth Scope explícitos (token granular)';

  @override
  String get scopeDescReadApi => 'Acesso somente leitura à API';

  @override
  String get scopeDescApi => 'Acesso completo de leitura/gravação à API';

  @override
  String get scopeDescReadUser => 'Ler perfil do usuário';

  @override
  String get scopeDescReadRepository => 'Ler conteúdo do repositório';

  @override
  String get scopeDescReadRegistry => 'Ler registro de contêineres';

  @override
  String get scopeDescRepo =>
      'Controle total de repositórios públicos e privados';

  @override
  String get scopeDescPublicRepo => 'Acesso a repositórios públicos';

  @override
  String get scopeDescReadOrg => 'Ler informações da organização';

  @override
  String get scopeDescReadPackages => 'Ler pacotes';

  @override
  String get scopeDescStarringRead => 'Ler repositórios favoritos';

  @override
  String get scopeDescPublicReadOnly =>
      'Acesso somente leitura a repositórios públicos';

  @override
  String get scopeDescOther => 'Outra permissão';

  @override
  String get sourceGroupAppStores => 'Lojas de apps';

  @override
  String get sourceGroupCodeHosting => 'Hospedagem de código';

  @override
  String get copiedToClipboard => 'Copiado para a área de transferência';

  @override
  String get checkUpdates => 'Verificar atualizações';

  @override
  String get taskInstallOpenSettings => 'Abrir configurações';

  @override
  String get libraryEmptyTitle => 'Nenhum app acompanhado ainda';

  @override
  String get unsavedChangesTitle => 'Alterações não salvas';

  @override
  String get unsavedChangesBody =>
      'Deseja salvar suas alterações antes de sair?';

  @override
  String get unsavedChangesSaveAndLeave => 'Salvar e sair';

  @override
  String get unsavedChangesDiscardAndLeave => 'Descartar e sair';

  @override
  String get unsavedChangesKeepEditing => 'Continuar editando';

  @override
  String get sectionUnusedDependencies => 'Unused dependencies';

  @override
  String unusedDependenciesCount(int count) {
    return 'Unused dependencies ($count)';
  }

  @override
  String get unusedDependencySubtitle => 'Nenhum aplicativo precisa mais disso';

  @override
  String get uninstallAll => 'Uninstall all';

  @override
  String get uninstallAction => 'Uninstall';

  @override
  String get keepDependencyAction => 'Keep';

  @override
  String get uninstallAllConfirmTitle => 'Uninstall unused dependencies?';

  @override
  String uninstallAllConfirmBody(int count) {
    return 'Isso desinstalará $count dependências não utilizadas que não são mais necessárias para nenhum aplicativo instalado.';
  }

  @override
  String uninstallDependencyDone(String name) {
    return 'Uninstalled $name';
  }

  @override
  String uninstallAllDone(int count) {
    return 'Dependências não utilizadas desinstaladas: $count';
  }

  @override
  String keepDependencyDone(String name) {
    return '$name mantido como instalado manualmente';
  }

  @override
  String get detailDependencies => 'Dependencies';

  @override
  String get detailRequiredBy => 'Required by';

  @override
  String get autoInstalledDependencyBadge =>
      'Instalado automaticamente como dependência';

  @override
  String get keepAsManualAction => 'Manter como instalado manualmente';

  @override
  String get dependencyMissing => 'Not installed';

  @override
  String get dependencyConflictTitle => 'Version dependency conflict';

  @override
  String get telegramSourceTitle => 'Fonte de canal do Telegram';

  @override
  String get telegramSourceSubtitle =>
      'Subscribe to public or joined private Telegram channels as software sources.';

  @override
  String get telegramModeMtprotoRecommended => 'Modo MTProto (Recomendado)';

  @override
  String get telegramModeAnonymousPublic => 'Modo público anônimo';

  @override
  String get telegramAnonymousModeDescription =>
      'Scrapes public https://t.me/s/<channel> without login. Supports update tracking, opening posts in Telegram, and extracting direct external download links. Direct Telegram attachment downloads and private channels require MTProto mode (Recommended).';

  @override
  String get telegramApiGuideTitle => 'How to get your own api_id & api_hash';

  @override
  String get telegramApiGuideSteps =>
      'UpgradeAll never bundles shared API credentials.\n1. Open https://my.telegram.org/apps and sign in with your Telegram phone number.\n2. Click \"API development tools\" and create an app (any title/short name, platform: Other/Desktop).\n3. Copy App api_id and App api_hash and paste them below (stored locally in encrypted credentials, never shared).';

  @override
  String get telegramApiGuideOpenPortal => 'Open my.telegram.org/apps';

  @override
  String get telegramApiIdLabel => 'App api_id';

  @override
  String get telegramApiHashLabel => 'App api_hash';

  @override
  String get telegramPhoneLabel =>
      'Telegram phone number (international format)';

  @override
  String get telegramSendCodeButton => 'Send login code';

  @override
  String get telegramLoginCodeLabel => 'Telegram login code';

  @override
  String get telegramVerifyCodeButton => 'Verify login code';

  @override
  String get telegramTwoFactorPasswordLabel => '2FA cloud password';

  @override
  String get telegramVerifyPasswordButton => 'Verify 2FA password';

  @override
  String get telegramSignOutButton => 'Sair';

  @override
  String get telegramMtprotoAuthorizedStatus =>
      'MTProto signed in (direct resumable downloads enabled)';

  @override
  String get telegramLoginCodeSent =>
      'Login code sent to your Telegram app. Enter it below.';

  @override
  String get telegramTwoFactorRequired =>
      'Two-step verification enabled. Enter your 2FA cloud password.';

  @override
  String get telegramMtprotoSignedIn => 'Telegram MTProto sign-in succeeded.';

  @override
  String get telegramMtprotoSignedOut => 'Signed out of Telegram MTProto.';

  @override
  String get telegramValidationApiIdRequired =>
      'Enter a valid positive integer App api_id from https://my.telegram.org/apps.';

  @override
  String get telegramValidationApiHashRequired =>
      'Enter your App api_hash from https://my.telegram.org/apps.';

  @override
  String get telegramValidationPhoneRequired =>
      'Enter your Telegram phone number in international format (e.g. +8613800138000).';

  @override
  String get telegramValidationCodeRequired =>
      'Enter the login code sent to your Telegram app.';

  @override
  String get telegramValidationPasswordRequired =>
      'Enter your Telegram 2FA cloud password.';

  @override
  String get telegramChannelInputLabel =>
      'Telegram Channel (@channel, t.me/<channel>, t.me/c/<id>)';

  @override
  String get telegramFileRegexLabel => 'Filename regex (optional)';

  @override
  String get telegramVersionRegexLabel => 'Version regex (optional)';

  @override
  String telegramDetectedPublicChannel(String channel) {
    return 'Detected public channel: $channel';
  }

  @override
  String telegramDetectedPrivateChannel(String channel) {
    return 'Detected private channel ($channel) — requires MTProto mode (Recommended)';
  }

  @override
  String get telegramUnsavedChangesTitle => 'Unsaved Telegram setup changes';

  @override
  String get telegramUnsavedChangesBody =>
      'You have unsaved input in the Telegram setup form. Leave without saving?';

  @override
  String get telegramUnsavedKeepEditing => 'Keep editing';

  @override
  String get telegramUnsavedDiscardAndExit => 'Discard and exit';

  @override
  String sourcesPlatformGroup(String platform, int count) {
    return 'Fontes para $platform ($count)';
  }

  @override
  String get sourcesAllPlatforms => 'Fontes de software';

  @override
  String get sourcesOtherPlatformRepositories =>
      'Repositórios para outras plataformas';

  @override
  String get discoverPlatformFilter => 'Filtrar por plataforma';

  @override
  String get discoverAllPlatforms => 'Todas as plataformas';

  @override
  String get syspkgTitle => 'Gerenciadores de pacotes do sistema';

  @override
  String get syspkgDescription =>
      'Lê os programas instalados diretamente dos bancos de dados locais e verifica atualizações sem privilégios de administrador.';

  @override
  String get syspkgAllPlatforms => 'Todas as plataformas';

  @override
  String get syspkgDetected => 'Detectado';

  @override
  String get syspkgNotDetected => 'Não detectado';

  @override
  String get syspkgCheckUpdates => 'Verificar atualizações';

  @override
  String get syspkgSearch => 'Pesquisar pacotes instalados';

  @override
  String get syspkgUpdatesOnly => 'Somente atualizações';

  @override
  String get syspkgNoManagers =>
      'Nenhum gerenciador de pacotes detectado neste dispositivo.';

  @override
  String get syspkgEmpty => 'Nenhum pacote correspondente.';

  @override
  String get syspkgInstall => 'Instalar';

  @override
  String get syspkgUpgrade => 'Atualizar';

  @override
  String get syspkgPackageName => 'Nome do pacote';

  @override
  String get syspkgScopeUser => 'Usuário atual';

  @override
  String get syspkgScopeSystem => 'Todo o sistema';

  @override
  String get syspkgPermissionNotice =>
      'A operação começa sem privilégios de administrador. Se a permissão for negada, o sistema solicitará autorização.';

  @override
  String syspkgInstallPackage(String package) {
    return 'Instalar $package';
  }

  @override
  String syspkgUpgradePackage(String package) {
    return 'Atualizar $package';
  }

  @override
  String syspkgSuccess(String package) {
    return 'Operação concluída para $package.';
  }

  @override
  String syspkgSuccessElevated(String package, String method) {
    return 'Operação concluída para $package com autorização via $method.';
  }

  @override
  String syspkgFailed(String package) {
    return 'Falha na operação para $package.';
  }

  @override
  String syspkgVersionUpdate(String current, String latest) {
    return '$current → $latest';
  }

  @override
  String syspkgInstalledVersion(String current) {
    return 'Instalado: $current';
  }

  @override
  String get syspkgFreeBsdPorts => 'Ports do FreeBSD';

  @override
  String get platformFreeBsd => 'FreeBSD';

  @override
  String get remoteHostsTitle => 'Hosts remotos';

  @override
  String get remoteHostsSubtitle =>
      'Verificar atualizações e executar dependências, downloads e instalações em outras máquinas via SSH';

  @override
  String get remoteHostAdd => 'Adicionar host remoto';

  @override
  String get remoteHostEdit => 'Editar host remoto';

  @override
  String get remoteHostDelete => 'Excluir host remoto';

  @override
  String get remoteHostsEmpty => 'Nenhum host remoto ainda';

  @override
  String get remoteHostLabel => 'Nome';

  @override
  String get remoteHostAddress => 'Anfitrião';

  @override
  String get remoteHostPort => 'Porta';

  @override
  String get remoteHostUser => 'Nome de usuário';

  @override
  String get remoteHostCredential => 'Chave SSH';

  @override
  String get remoteHostCredentialDefault => 'Chaves SSH e agente predefinidos';

  @override
  String get remoteShellCommand => 'Comando de shell remoto personalizado';

  @override
  String get remoteShellCommandHint =>
      'Opcional. Qualquer comando que execute algo no host remoto, por exemplo: tailscale ssh user@host';

  @override
  String get remoteHostCacheDir => 'Diretório de cache remoto';

  @override
  String get remoteHostCacheDirHint =>
      'Opcional. Deixe vazio para usar o diretório de cache do sistema remoto';

  @override
  String get remoteHostDataDir => 'Diretório de dados do getter remoto';

  @override
  String get remoteOperation => 'Operação';

  @override
  String get remoteOpCheck => 'Procurar atualizações';

  @override
  String get remoteOpDeps => 'Ver dependências';

  @override
  String get remoteOpDepclean => 'Limpar dependências não utilizadas';

  @override
  String get remoteOpDownload => 'Baixar';

  @override
  String get remoteOpInstall => 'Instalar ou atualizar';

  @override
  String get remotePackageId => 'ID do pacote';

  @override
  String get remoteCustomArgs => 'Argumentos personalizados do getter';

  @override
  String get remoteCustomArgsHint =>
      'Opcional. Substitui a operação, por exemplo: app check category/package';

  @override
  String get remoteEphemeral =>
      'Remover depois o getter temporário do host remoto';

  @override
  String get remoteRun => 'Executar no host remoto';

  @override
  String get remoteResult => 'Resultado';

  @override
  String get remoteSave => 'Salvar';

  @override
  String get remoteCancel => 'Cancelar';

  @override
  String get diagDownloadIntegrityFailed =>
      'O arquivo baixado falhou na verificação de integridade e foi descartado. Tente baixar novamente.';

  @override
  String get appimageTitle => 'AppImage';

  @override
  String get appimageDescription =>
      'Acompanhe os arquivos AppImage neste computador, veja a versão e atualize-os substituindo o arquivo. Não são necessárias permissões de administrador.';

  @override
  String get appimageAdd => 'Adicionar AppImage…';

  @override
  String get appimageFileTypeLabel => 'Arquivos AppImage';

  @override
  String get appimageScan => 'Procurar novamente';

  @override
  String get appimageFound => 'Encontrados neste computador';

  @override
  String appimageScannedFolders(String dirs) {
    return 'Pastas verificadas: $dirs';
  }

  @override
  String get appimageNoFound =>
      'Nenhum arquivo AppImage novo foi encontrado nessas pastas. Use “Adicionar AppImage…” para escolher um em qualquer lugar.';

  @override
  String get appimageAddFound => 'Adicionar';

  @override
  String get appimageTracked => 'AppImages acompanhadas';

  @override
  String get appimageEmpty => 'Ainda não há AppImages acompanhadas.';

  @override
  String appimageVersion(String version) {
    return 'Versão: $version';
  }

  @override
  String get appimageUnknownVersion => 'Desconhecida';

  @override
  String appimageAdded(String name) {
    return '$name adicionada.';
  }

  @override
  String get appimageBindSource => 'Escolher origem';

  @override
  String appimageBoundTo(String source) {
    return 'Origem: $source';
  }

  @override
  String get appimageUnbound => 'Ainda sem origem escolhida';

  @override
  String get appimageSuggested =>
      'Preenchido com a informação de atualização guardada nesta AppImage.';

  @override
  String get appimageSourceKind => 'Tipo de origem';

  @override
  String get appimageKindGitea => 'Codeberg / Gitea / Forgejo';

  @override
  String get appimageKindPackage => 'Pacote numa origem adicionada';

  @override
  String get appimageKindUrl => 'Link de download direto';

  @override
  String get appimageOwner => 'Proprietário';

  @override
  String get appimageRepo => 'Repositório';

  @override
  String get appimageApiBaseUrl => 'URL base da API (opcional)';

  @override
  String get appimagePackageId => 'ID do pacote';

  @override
  String get appimageRepositoryId => 'ID da origem (opcional)';

  @override
  String get appimageUrl => 'Link de download do .AppImage';

  @override
  String get appimageInclude =>
      'Filtro de nome de arquivo (expressão regular, opcional)';

  @override
  String get appimageSave => 'Guardar';

  @override
  String get appimageCancel => 'Cancelar';

  @override
  String get appimageUnbind => 'Remover origem';

  @override
  String get appimageCheck => 'Procurar atualizações';

  @override
  String get appimageCheckAll => 'Procurar atualizações de todas';

  @override
  String get appimageUpdate => 'Atualizar';

  @override
  String get appimageRemove => 'Parar de acompanhar';

  @override
  String appimageUpdateAvailable(String version) {
    return 'Atualização disponível: $version';
  }

  @override
  String get appimageUpToDate => 'Atualizada';

  @override
  String appimageUpdated(String version) {
    return 'Atualizada para $version.';
  }

  @override
  String get appimageNoMatchingAsset =>
      'A origem não tem nenhum .AppImage para esta arquitetura.';

  @override
  String get appimageNotWritable =>
      'A pasta deste ficheiro não permite escrita, por isso não foi substituído.';

  @override
  String get appImageInstallTitle => 'Instalar o UpgradeAll?';

  @override
  String get appImageInstallBody =>
      'Você está executando o UpgradeAll diretamente do arquivo baixado. Instalá-lo para sua conta de usuário? Ele será copiado para sua pasta pessoal de aplicativos e adicionado ao menu de aplicativos, e depois poderá se atualizar sozinho. O arquivo original continua onde está.';

  @override
  String get appImageInstallAction => 'Instalar';

  @override
  String get appImageInstallNotNow => 'Agora não';

  @override
  String get appImageInstallDontAskAgain => 'Não perguntar novamente';

  @override
  String get appImageInstalledTitle => 'O UpgradeAll está instalado';

  @override
  String get appImageInstalledBody =>
      'O UpgradeAll foi copiado para sua pasta pessoal de aplicativos e adicionado ao menu de aplicativos. Abrir a cópia instalada agora?';

  @override
  String get appImageInstalledLaunch => 'Abrir a cópia instalada';

  @override
  String get appImageInstalledLater => 'Agora não';

  @override
  String appImageInstallFailed(String error) {
    return 'Não foi possível instalar o UpgradeAll: $error';
  }

  @override
  String get appImageUninstall => 'Remover a cópia instalada';

  @override
  String get appImageUninstallSubtitle =>
      'Remove o AppImage instalado, sua entrada no menu de aplicativos e seu ícone';

  @override
  String get appImageUninstallBody =>
      'Isso remove o AppImage instalado, sua entrada no menu de aplicativos e seu ícone. O arquivo que você baixou originalmente não é excluído.';

  @override
  String get appImageUninstallAction => 'Remover';

  @override
  String get appImageUninstalled =>
      'A cópia instalada do UpgradeAll foi removida';

  @override
  String get appImageUpdatedRestart =>
      'O UpgradeAll foi atualizado. Reinicie-o para usar a nova versão.';

  @override
  String get appImageUpdateNotWritable =>
      'Há uma nova versão do UpgradeAll, mas a pasta onde ele está não permite gravação, então ele não foi substituído.';

  @override
  String get appImageUpdateVerificationFailed =>
      'A atualização do UpgradeAll baixada falhou na verificação e não foi instalada.';

  @override
  String get syspkgRefreshMetadata => 'Atualizar fontes';

  @override
  String syspkgRefreshConfirmTitle(String manager) {
    return 'Atualizar $manager';
  }

  @override
  String syspkgRefreshSuccess(String manager) {
    return 'Metadados de $manager atualizados.';
  }

  @override
  String syspkgRefreshSuccessElevated(String manager, String method) {
    return 'Metadados de $manager atualizados com autorização via $method.';
  }

  @override
  String syspkgRefreshFailed(String manager) {
    return 'Falha ao atualizar metadados de $manager.';
  }

  @override
  String get syspkgScopeInstalled => 'Instalados';

  @override
  String get syspkgScopeAll => 'Todos disponíveis';

  @override
  String get syspkgSearchAll => 'Buscar todos os pacotes disponíveis';

  @override
  String get syspkgSearchAllPrompt =>
      'Digite uma palavra-chave para buscar todos os pacotes disponíveis.';

  @override
  String get syspkgInstalledBadge => 'Instalado';

  @override
  String get settingsGetterDaemon => 'Serviço em segundo plano do getter';

  @override
  String get getterDaemonAutoStart => 'Iniciar o getter automaticamente';

  @override
  String get getterDaemonAutoStartBody =>
      'Inicia automaticamente o serviço em segundo plano do getter quando ele não está em execução. É a própria configuração daemon.auto_start do getter.';

  @override
  String get webuiPort => 'Porta da interface web';

  @override
  String get webuiPortBody =>
      'Porta usada pelo iniciador da interface web do UpgradeAll. Padrão: 6262.';

  @override
  String get webuiPortInvalid => 'Digite uma porta entre 1 e 65535.';

  @override
  String get webuiPortUseDefault => 'Usar padrão';

  @override
  String get getterDaemonNotRunning =>
      'O serviço em segundo plano do getter não está em execução';

  @override
  String get getterDaemonNotRunningBody =>
      'A inicialização automática está desativada e nenhum daemon do getter está em execução.';

  @override
  String get getterDaemonStartOnce => 'Iniciar uma vez';

  @override
  String get getterDaemonStartHint =>
      'Você também pode executar getter daemon manualmente ou deixar um gerenciador de serviços como systemd ou launchd mantê-lo em execução.';

  @override
  String getterDaemonStartFailed(String error) {
    return 'Não foi possível iniciar o serviço em segundo plano do getter: $error';
  }

  @override
  String get uninstallSelf => 'Desinstalar o UpgradeAll';

  @override
  String get uninstallSelfSubtitle => 'Remove o UpgradeAll deste dispositivo';

  @override
  String get uninstallSelfTitle => 'Desinstalar o UpgradeAll?';

  @override
  String get uninstallSelfBody =>
      'O UpgradeAll será removido, junto com seus atalhos do menu Iniciar e da área de trabalho. Seus dados serão mantidos, a menos que você escolha excluí-los.';

  @override
  String get uninstallSelfDeleteData => 'Excluir também meus dados';

  @override
  String get uninstallSelfKeepDataHint =>
      'Configurações, apps monitorados e arquivos baixados';

  @override
  String get uninstallSelfAction => 'Desinstalar';

  @override
  String uninstallSelfFailed(String error) {
    return 'Não foi possível desinstalar o UpgradeAll: $error';
  }

  @override
  String get windowsInstallTitle => 'Instalar o UpgradeAll?';

  @override
  String get windowsInstallBody =>
      'Você está executando o UpgradeAll fora do local onde ele foi instalado. Instalar para sua conta de usuário? Ele será instalado na sua pasta pessoal de programas e adicionado ao menu Iniciar, e depois poderá se atualizar sozinho. Não são necessários direitos de administrador.';

  @override
  String get windowsInstallAction => 'Instalar';

  @override
  String get windowsInstallNotNow => 'Agora não';

  @override
  String get windowsInstallDontAskAgain => 'Não perguntar novamente';

  @override
  String get windowsInstalling => 'Baixando o instalador do UpgradeAll…';

  @override
  String windowsInstallFailed(String error) {
    return 'Não foi possível instalar o UpgradeAll: $error';
  }

  @override
  String get windowsUpdatingRestart =>
      'O UpgradeAll será fechado e instalará a atualização. Ele abrirá de novo quando a atualização terminar.';

  @override
  String get windowsUpdateVerificationFailed =>
      'A atualização do UpgradeAll baixada falhou na verificação e não foi instalada.';

  @override
  String get discoverStoreEmpty => 'Esta loja ainda não tem aplicativos.';

  @override
  String discoverPatSet(String provider) {
    return 'O PAT do $provider está definido';
  }

  @override
  String get discoverRemovePatButton => 'Remover PAT';

  @override
  String get discoverCategoryWindowsApps => 'Aplicativos Windows';

  @override
  String get discoverCategoryMacosApps => 'Aplicativos macOS';

  @override
  String platformPackageEscalatedNotice(String method) {
    return 'Concluído com autorização de administrador do sistema ($method).';
  }

  @override
  String get selfInstallManagedExternally =>
      'Gerenciado por um gerenciador de pacotes externo; a autoinstalação está desativada';

  @override
  String get uninstallSelfLinuxBody =>
      'O UpgradeAll, sua entrada no menu e seu ícone serão removidos. Seus dados serão mantidos, a menos que você escolha excluí-los.';

  @override
  String get uninstallSelfMacBody =>
      'O UpgradeAll será movido para a Lixeira. Seus dados serão mantidos, a menos que você escolha excluí-los.';

  @override
  String get uninstallSelfAndroidBody =>
      'O Android vai pedir sua confirmação antes de desinstalar o UpgradeAll.';

  @override
  String get uninstallSelfAndroidDataNote =>
      'Na próxima tela, você pode escolher se quer manter os dados do UpgradeAll.';

  @override
  String get clearCache => 'Limpar cache';

  @override
  String clearCacheSubtitle(String size) {
    return 'Tamanho do cache: $size';
  }

  @override
  String get clearCacheSubtitleUnknown =>
      'Libera espaço usado por arquivos temporários';

  @override
  String clearCacheDone(String size) {
    return 'Cache limpo. Tamanho do cache: $size';
  }

  @override
  String clearCacheFailed(String error) {
    return 'Não foi possível limpar o cache: $error';
  }

  @override
  String get settingsTelemetry => 'Diagnóstico e relatórios de falhas';

  @override
  String get settingsTelemetryBody =>
      'Enviar dados de uso, dados de desempenho e relatórios de falhas para ajudar a melhorar o UpgradeAll';

  @override
  String get settingsTelemetrySaveFailed =>
      'Não foi possível alterar a configuração de diagnóstico e relatórios de falhas';

  @override
  String get addFromPerforce => 'Add from Perforce';

  @override
  String get addFromPerforceBody =>
      'Track depot files, changelists, or labels via p4 CLI or Swarm';

  @override
  String get perforceP4PortLabel => 'Server address (P4PORT)';

  @override
  String get perforceP4PortHint => 'e.g. ssl:perforce.company.com:1666';

  @override
  String get perforceUsernameLabel => 'Perforce username (optional)';

  @override
  String get perforceUnicodeServerLabel => 'Unicode server (UTF-8)';

  @override
  String get perforceUnicodeServerSubtitle =>
      'Set P4CHARSET=utf8 when connecting to a Unicode-enabled server';

  @override
  String get perforceClientLabel => 'Workspace / client name (optional)';

  @override
  String get perforceSslFingerprintLabel => 'SSL fingerprint (optional)';

  @override
  String get perforceSwarmUrlLabel => 'P4 Code Review (Swarm) URL (optional)';

  @override
  String get perforceSwarmUrlHint => 'e.g. https://swarm.company.com';

  @override
  String get perforceP4PathLabel => 'Custom p4 CLI path (optional)';

  @override
  String get perforceAuthNote =>
      'On desktop, existing \'p4 login\' tickets are reused automatically. To save a password or ticket (or use Swarm on Android), bind a credential to this instance in Credentials.';

  @override
  String get perforceTestConnection => 'Test connection';

  @override
  String get perforceTestingConnection => 'Testing...';

  @override
  String get perforceManageCredentials => 'Manage credentials';

  @override
  String get perforceNeedPortOrSwarm =>
      'Enter at least a P4PORT server address or a Swarm URL.';

  @override
  String get perforceInstanceLabel => 'Perforce instance';

  @override
  String get perforceNoInstancesTitle => 'No Perforce instances configured';

  @override
  String get perforceNoInstancesBody =>
      'Add a Perforce server or Swarm URL first, then return here to track a depot file, changelist, or label.';

  @override
  String get perforceConfigureInstance => 'Configure instance';

  @override
  String get perforcePackageNameLabel => 'Package display name (optional)';

  @override
  String get perforceTrackModeLabel => 'Tracking mode';

  @override
  String get perforceModeFile => 'Single file (revision)';

  @override
  String get perforceModeChanges => 'Directory / stream (changelists)';

  @override
  String get perforceModeLabels => 'Labels (releases)';

  @override
  String get perforceDepotPathLabel => 'Depot path';

  @override
  String get perforceDepotPathHintFile => 'e.g. //depot/main/tools/app.exe';

  @override
  String get perforceDepotPathHintDir => 'e.g. //depot/main/...';

  @override
  String get perforceVersionFileLabel => 'Version file path (optional)';

  @override
  String get perforceVersionFileHint => 'e.g. //depot/main/VERSION';

  @override
  String get perforceArtifactPathLabel =>
      'Artifact path to download (optional)';

  @override
  String get perforceLabelPatternLabel => 'Label pattern';

  @override
  String get perforceLabelPatternHint => 'e.g. release-*';

  @override
  String get perforceArchiveZipLabel => 'Download directory as ZIP archive';

  @override
  String get perforceTransportLabel => 'Transport';

  @override
  String get perforceTransportAuto => 'Auto (p4 CLI, fallback to Swarm)';

  @override
  String get perforceTransportCli => 'p4 CLI';

  @override
  String get perforceTransportSwarm => 'Swarm HTTP API';

  @override
  String get perforcePreviewButton => 'Preview candidates';

  @override
  String get perforceSaveButton => 'Save & track package';

  @override
  String get perforceNoCandidates => 'No matching candidates found.';

  @override
  String perforceSavedMessage(String packageId) {
    return 'Saved Perforce package $packageId';
  }

  @override
  String get releaseFilesTitle => 'Release files';

  @override
  String get releaseFileManualOnly => 'Manual selection only';

  @override
  String get releaseFileSelected => 'Selected';
}
