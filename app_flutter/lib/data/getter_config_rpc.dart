/// Typed JSON-RPC 2.0 client for getter configuration, text-state entries,
/// hooks, raw file I/O, and repository sync.
///
/// Contracts match `getter` `61f77a2`:
/// - `config.schema`, `config.get`, `config.classify`, `config.set`
/// - `config.list_entries`, `atom.add`, `atom.remove`
/// - `sets.add`, `sets.remove`, `world_sets.add`, `world_sets.remove`
/// - `tags.set`, `notes.set`
/// - `hooks.list`, `hooks.set_enabled`
/// - `repo.sync`
/// - `file.read`, `file.write`
///
/// - `editor.diagnostics`, `editor.complete`, `editor.hover`
library;

import 'getter_rpc.dart';

/// Canonical JSON-RPC error codes returned by getter's config-ui handlers.
abstract final class ConfigRpcErrorCodes {
  static const int conflict = -32002;
  static const int advanced = -32003;
  static const int readonlyFile = -32004;
  static const int methodNotFound = -32601;
  static const int invalidParams = -32602;

  static const String codeConflict = 'config.conflict';
  static const String codeAdvanced = 'config.advanced';
  static const String codeReadonlyFile = 'config.readonly_file';
  static const String codeInvalid = 'config.invalid';
  static const String codeMissingPackageEnv = 'config.missing_package_env';
}

extension GetterRpcExceptionConfigX on GetterRpcException {
  /// String error code in `error.data.code`, when present.
  String? get configErrorCode {
    final d = data;
    if (d is Map) {
      final code = d['code'];
      if (code is String) return code;
    }
    return null;
  }

  /// True when a `base_hash` mismatch occurred (`-32002` / `config.conflict`).
  bool get isConfigConflict =>
      code == ConfigRpcErrorCodes.conflict ||
      configErrorCode == ConfigRpcErrorCodes.codeConflict;

  /// True when a structured edit targeted an advanced file (`-32003`).
  bool get isConfigAdvanced =>
      code == ConfigRpcErrorCodes.advanced ||
      configErrorCode == ConfigRpcErrorCodes.codeAdvanced;

  /// True when a write targeted a read-only file such as `make.globals.lua`.
  bool get isConfigReadonly =>
      code == ConfigRpcErrorCodes.readonlyFile ||
      configErrorCode == ConfigRpcErrorCodes.codeReadonlyFile;

  /// True when the getter backend does not implement this RPC method.
  bool get isMethodNotFound => code == ConfigRpcErrorCodes.methodNotFound;

  /// Expected `base_hash` from a conflict error payload, if reported.
  String? get conflictExpectedBaseHash =>
      data is Map ? (data as Map)['expected_base_hash'] as String? : null;

  /// Current on-disk `base_hash` from a conflict error payload, if reported.
  String? get conflictActualBaseHash =>
      data is Map ? (data as Map)['actual_base_hash'] as String? : null;

  /// Structured validation diagnostics returned with `config.invalid`.
  List<ConfigDiagnostic> get configDiagnostics {
    final d = data;
    if (d is! Map) return const <ConfigDiagnostic>[];
    final raw = d['diagnostics'];
    if (raw is! List) return const <ConfigDiagnostic>[];
    return <ConfigDiagnostic>[
      for (final item in raw)
        if (item is Map)
          ConfigDiagnostic.fromJson(item.cast<String, Object?>()),
    ];
  }
}

/// Whole-file classification mode returned by `config.classify`, `file.read`,
/// `config.list_entries`, and `hooks.list`.
enum ConfigMode {
  simple('simple'),
  advanced('advanced');

  const ConfigMode(this.wire);
  final String wire;

  static ConfigMode fromWire(Object? raw) =>
      raw == 'simple' ? ConfigMode.simple : ConfigMode.advanced;
}

/// Severity of a diagnostic returned on Save or hook validation.
enum ConfigDiagnosticSeverity {
  error('error'),
  warning('warning');

  const ConfigDiagnosticSeverity(this.wire);
  final String wire;

  static ConfigDiagnosticSeverity fromWire(Object? raw) => raw == 'warning'
      ? ConfigDiagnosticSeverity.warning
      : ConfigDiagnosticSeverity.error;
}

/// Structured line/column diagnostic using stable i18n keys.
class ConfigDiagnostic {
  const ConfigDiagnostic({
    required this.line,
    required this.column,
    required this.endLine,
    required this.endColumn,
    required this.severity,
    required this.messageI18n,
    this.args = const <String, String>{},
  });

  final int line;
  final int column;
  final int endLine;
  final int endColumn;
  final ConfigDiagnosticSeverity severity;
  final String messageI18n;
  final Map<String, String> args;

  factory ConfigDiagnostic.fromJson(Map<String, Object?> json) {
    final rawArgs = json['args'];
    final args = <String, String>{};
    if (rawArgs is Map) {
      for (final entry in rawArgs.entries) {
        final k = entry.key;
        if (k is String) args[k] = '${entry.value}';
      }
    }
    return ConfigDiagnostic(
      line: _asInt(json['line']) ?? 1,
      column: _asInt(json['column']) ?? 1,
      endLine: _asInt(json['end_line']) ?? (_asInt(json['line']) ?? 1),
      endColumn: _asInt(json['end_column']) ?? (_asInt(json['column']) ?? 1),
      severity: ConfigDiagnosticSeverity.fromWire(json['severity']),
      messageI18n: json['message_i18n'] as String? ?? '',
      args: Map<String, String>.unmodifiable(args),
    );
  }
}

/// Reason why a file was classified as `advanced`.
class ClassificationReason {
  const ClassificationReason({
    required this.line,
    required this.column,
    required this.messageI18n,
    this.args = const <String, String>{},
  });

  final int line;
  final int column;
  final String messageI18n;
  final Map<String, String> args;

  factory ClassificationReason.fromJson(Map<String, Object?> json) {
    final rawArgs = json['args'];
    final args = <String, String>{};
    if (rawArgs is Map) {
      for (final entry in rawArgs.entries) {
        final k = entry.key;
        if (k is String) args[k] = '${entry.value}';
      }
    }
    return ClassificationReason(
      line: _asInt(json['line']) ?? 1,
      column: _asInt(json['column']) ?? 1,
      messageI18n: json['message_i18n'] as String? ?? '',
      args: Map<String, String>.unmodifiable(args),
    );
  }
}

// ---------------------------------------------------------------------------
// config.schema
// ---------------------------------------------------------------------------

class ConfigVariableSchema {
  const ConfigVariableSchema({
    required this.name,
    required this.type,
    this.widget,
    this.layer = const <String>[],
    this.itemValues = const <String>[],
    this.defaultValue,
    this.pattern,
    this.rangeMin,
    this.rangeMax,
    this.rangeMaps,
    this.preserveOutOfRange = false,
    this.lockedOn = const <String>[],
    this.neverExecuted = false,
    this.envWins = false,
    this.descriptionI18n = '',
    this.noteI18n,
  });

  final String name;
  final String type;
  final String? widget;
  final List<String> layer;
  final List<String> itemValues;
  final Object? defaultValue;
  final String? pattern;
  final int? rangeMin;
  final int? rangeMax;
  final String? rangeMaps;

  /// **U7**: keep values like `-j32` intact when slider max is `16`.
  final bool preserveOutOfRange;
  final List<String> lockedOn;
  final bool neverExecuted;
  final bool envWins;
  final String descriptionI18n;
  final String? noteI18n;

  factory ConfigVariableSchema.fromJson(Map<String, Object?> json) {
    final item = json['item'];
    final range = json['range'];
    return ConfigVariableSchema(
      name: json['name'] as String? ?? '',
      type: json['type'] as String? ?? 'string',
      widget: json['widget'] as String?,
      layer: _asStringList(json['layer']),
      itemValues: item is Map
          ? _asStringList(item['values'])
          : const <String>[],
      defaultValue: json['default'],
      pattern: json['pattern'] as String?,
      rangeMin: range is Map ? _asInt(range['min']) : null,
      rangeMax: range is Map ? _asInt(range['max']) : null,
      rangeMaps: range is Map ? range['maps'] as String? : null,
      preserveOutOfRange: json['preserve_out_of_range'] as bool? ?? false,
      lockedOn: _asStringList(json['locked_on']),
      neverExecuted: json['never_executed'] as bool? ?? false,
      envWins: json['env_wins'] as bool? ?? false,
      descriptionI18n: json['description_i18n'] as String? ?? '',
      noteI18n: json['note_i18n'] as String?,
    );
  }
}

class ConfigReadonlyVariableSchema {
  const ConfigReadonlyVariableSchema({
    required this.name,
    required this.type,
    required this.value,
    this.descriptionI18n = '',
  });

  final String name;
  final String type;
  final Object? value;
  final String descriptionI18n;

  factory ConfigReadonlyVariableSchema.fromJson(Map<String, Object?> json) =>
      ConfigReadonlyVariableSchema(
        name: json['name'] as String? ?? '',
        type: json['type'] as String? ?? 'string',
        value: json['value'],
        descriptionI18n: json['description_i18n'] as String? ?? '',
      );
}

class ConfigFileSchema {
  const ConfigFileSchema({
    required this.id,
    required this.path,
    required this.entry,
    this.widget,
    this.isDirectory = false,
    this.templateAttributes = const <String>[],
    this.advancedAttributes = const <String>[],
    this.annotations = const <String>[],
    this.knownTags = const <String>[],
    this.tagPattern,
    this.descriptionI18n = '',
    this.noteI18n,
  });

  final String id;
  final String path;
  final String entry;
  final String? widget;
  final bool isDirectory;
  final List<String> templateAttributes;
  final List<String> advancedAttributes;
  final List<String> annotations;
  final List<String> knownTags;
  final String? tagPattern;
  final String descriptionI18n;
  final String? noteI18n;

  factory ConfigFileSchema.fromJson(Map<String, Object?> json) =>
      ConfigFileSchema(
        id: json['id'] as String? ?? '',
        path: json['path'] as String? ?? '',
        entry: json['entry'] as String? ?? '',
        widget: json['widget'] as String?,
        isDirectory: json['is_directory'] as bool? ?? false,
        templateAttributes: _asStringList(json['template_attributes']),
        advancedAttributes: _asStringList(json['advanced_attributes']),
        annotations: _asStringList(json['annotations']),
        knownTags: _asStringList(json['known_tags']),
        tagPattern: json['tag_pattern'] as String?,
        descriptionI18n: json['description_i18n'] as String? ?? '',
        noteI18n: json['note_i18n'] as String?,
      );
}

class ConfigHookPhaseSchema {
  const ConfigHookPhaseSchema({
    required this.phaseFunc,
    this.entryFunc,
    this.pre,
    this.post,
    this.mayAbort = false,
    this.permission,
    required this.status,
    this.descriptionI18n = '',
  });

  final String phaseFunc;
  final String? entryFunc;
  final String? pre;
  final String? post;
  final bool mayAbort;
  final String? permission;
  final String status;
  final String descriptionI18n;

  bool get isExposed => status == 'exposed';

  factory ConfigHookPhaseSchema.fromJson(Map<String, Object?> json) =>
      ConfigHookPhaseSchema(
        phaseFunc: json['phase_func'] as String? ?? '',
        entryFunc: json['entry_func'] as String?,
        pre: json['pre'] as String?,
        post: json['post'] as String?,
        mayAbort: json['may_abort'] as bool? ?? false,
        permission: json['permission'] as String?,
        status: json['status'] as String? ?? 'candidate',
        descriptionI18n: json['description_i18n'] as String? ?? '',
      );
}

class ConfigSchema {
  const ConfigSchema({
    required this.version,
    required this.variables,
    required this.readonlyVariables,
    required this.files,
    required this.hooks,
    this.tagPattern = r'^[A-Za-z0-9-]+$',
    this.knownTags = const <String>['favorite'],
  });

  final int version;
  final List<ConfigVariableSchema> variables;
  final List<ConfigReadonlyVariableSchema> readonlyVariables;
  final List<ConfigFileSchema> files;
  final List<ConfigHookPhaseSchema> hooks;
  final String tagPattern;
  final List<String> knownTags;

  ConfigVariableSchema? variableByName(String name) {
    for (final v in variables) {
      if (v.name == name) return v;
    }
    return null;
  }

  List<ConfigHookPhaseSchema> get exposedHooks =>
      hooks.where((h) => h.isExposed).toList(growable: false);

  factory ConfigSchema.fromJson(Map<String, Object?> json) {
    final annotations = json['annotations'];
    final tags = annotations is Map ? annotations['tags'] : null;
    return ConfigSchema(
      version: _asInt(json['version']) ?? 1,
      variables: _parseObjectList(
        json['variables'],
        ConfigVariableSchema.fromJson,
      ),
      readonlyVariables: _parseObjectList(
        json['readonly_variables'],
        ConfigReadonlyVariableSchema.fromJson,
      ),
      files: _parseObjectList(json['files'], ConfigFileSchema.fromJson),
      hooks: _parseObjectList(json['hooks'], ConfigHookPhaseSchema.fromJson),
      tagPattern: tags is Map
          ? (tags['pattern'] as String? ?? r'^[A-Za-z0-9-]+$')
          : r'^[A-Za-z0-9-]+$',
      knownTags: tags is Map
          ? _asStringList(tags['known_values'])
          : const <String>['favorite'],
    );
  }
}

// ---------------------------------------------------------------------------
// config.get
// ---------------------------------------------------------------------------

class TokenListSummary {
  const TokenListSummary({required this.raw, required this.tokens});

  final String raw;
  final List<String> tokens;

  factory TokenListSummary.fromJson(Object? rawJson) {
    if (rawJson is! Map) {
      return const TokenListSummary(raw: '', tokens: <String>[]);
    }
    return TokenListSummary(
      raw: rawJson['raw'] as String? ?? '',
      tokens: _asStringList(rawJson['tokens']),
    );
  }
}

class MakeOptsSummary {
  const MakeOptsSummary({
    required this.raw,
    this.parallelJobs,
    required this.effectiveJobs,
  });

  final String raw;
  final int? parallelJobs;
  final int effectiveJobs;

  factory MakeOptsSummary.fromJson(Object? rawJson) {
    if (rawJson is! Map) {
      return const MakeOptsSummary(raw: '', effectiveJobs: 1);
    }
    return MakeOptsSummary(
      raw: rawJson['raw'] as String? ?? '',
      parallelJobs: _asInt(rawJson['parallel_jobs']),
      effectiveJobs: _asInt(rawJson['effective_jobs']) ?? 1,
    );
  }
}

class ConfigValuesSummary {
  const ConfigValuesSummary({
    required this.acceptKeywords,
    required this.acceptLicense,
    required this.features,
    required this.useFlags,
    required this.useOrder,
    required this.distdirRaw,
    required this.portageTmpdirRaw,
    required this.portageLogdirRaw,
    required this.gentooMirrors,
    required this.makeopts,
    required this.emergeDefaultOpts,
    this.fetchcommand,
    this.resumecommand,
    this.httpProxy,
    this.httpsProxy,
  });

  final TokenListSummary acceptKeywords;
  final TokenListSummary acceptLicense;
  final TokenListSummary features;
  final TokenListSummary useFlags;
  final String useOrder;
  final String distdirRaw;
  final String portageTmpdirRaw;
  final String portageLogdirRaw;
  final List<String> gentooMirrors;
  final MakeOptsSummary makeopts;
  final String emergeDefaultOpts;
  final String? fetchcommand;
  final String? resumecommand;
  final String? httpProxy;
  final String? httpsProxy;

  factory ConfigValuesSummary.fromJson(Map<String, Object?> json) =>
      ConfigValuesSummary(
        acceptKeywords: TokenListSummary.fromJson(json['ACCEPT_KEYWORDS']),
        acceptLicense: TokenListSummary.fromJson(json['ACCEPT_LICENSE']),
        features: TokenListSummary.fromJson(json['FEATURES']),
        useFlags: TokenListSummary.fromJson(json['USE']),
        useOrder: json['USE_ORDER'] as String? ?? '',
        distdirRaw: json['DISTDIR_RAW'] as String? ?? '',
        portageTmpdirRaw: json['PORTAGE_TMPDIR_RAW'] as String? ?? '',
        portageLogdirRaw: json['PORTAGE_LOGDIR_RAW'] as String? ?? '',
        gentooMirrors: _asStringList(json['GENTOO_MIRRORS']),
        makeopts: MakeOptsSummary.fromJson(json['MAKEOPTS']),
        emergeDefaultOpts: json['EMERGE_DEFAULT_OPTS'] as String? ?? '',
        fetchcommand: json['FETCHCOMMAND'] as String?,
        resumecommand: json['RESUMECOMMAND'] as String?,
        httpProxy: json['http_proxy'] as String?,
        httpsProxy: json['https_proxy'] as String?,
      );
}

class ConfigShowResult {
  const ConfigShowResult({
    required this.values,
    this.userprivEnforced = true,
    this.manifestVerificationImmutable = true,
    this.hasFunctions = false,
  });

  final ConfigValuesSummary values;
  final bool userprivEnforced;
  final bool manifestVerificationImmutable;
  final bool hasFunctions;

  factory ConfigShowResult.fromJson(Map<String, Object?> json) {
    final rawValues = json['values'];
    return ConfigShowResult(
      values: ConfigValuesSummary.fromJson(
        rawValues is Map
            ? rawValues.cast<String, Object?>()
            : const <String, Object?>{},
      ),
      userprivEnforced: json['userpriv_enforced'] as bool? ?? true,
      manifestVerificationImmutable:
          json['manifest_verification_immutable'] as bool? ?? true,
      hasFunctions: json['has_functions'] as bool? ?? false,
    );
  }
}

// ---------------------------------------------------------------------------
// config.classify
// ---------------------------------------------------------------------------

class ClassifiedFileEntry {
  const ClassifiedFileEntry({
    required this.path,
    required this.kind,
    required this.mode,
    required this.exists,
    required this.readonly,
    required this.hidden,
    this.isDirectory = false,
    this.members = const <String>[],
    this.reasons = const <ClassificationReason>[],
  });

  final String path;
  final String kind;
  final ConfigMode mode;
  final bool exists;
  final bool readonly;
  final bool hidden;
  final bool isDirectory;
  final List<String> members;
  final List<ClassificationReason> reasons;

  bool get isSimple => mode == ConfigMode.simple;
  bool get isAdvanced => mode == ConfigMode.advanced;

  factory ClassifiedFileEntry.fromJson(Map<String, Object?> json) =>
      ClassifiedFileEntry(
        path: json['path'] as String? ?? '',
        kind: json['kind'] as String? ?? '',
        mode: ConfigMode.fromWire(json['mode']),
        exists: json['exists'] as bool? ?? false,
        readonly: json['readonly'] as bool? ?? false,
        hidden: json['hidden'] as bool? ?? false,
        isDirectory: json['is_directory'] as bool? ?? false,
        members: _asStringList(json['members']),
        reasons: _parseObjectList(
          json['reasons'],
          ClassificationReason.fromJson,
        ),
      );
}

class ClassifiedDirectorySummary {
  const ClassifiedDirectorySummary({
    required this.kind,
    required this.mode,
    required this.members,
  });

  final String kind;
  final ConfigMode mode;
  final List<String> members;

  factory ClassifiedDirectorySummary.fromJson(Map<String, Object?> json) =>
      ClassifiedDirectorySummary(
        kind: json['kind'] as String? ?? '',
        mode: ConfigMode.fromWire(json['mode']),
        members: _asStringList(json['members']),
      );
}

class ConfigClassifyResult {
  const ConfigClassifyResult({
    required this.files,
    this.directories = const <String, ClassifiedDirectorySummary>{},
  });

  final List<ClassifiedFileEntry> files;
  final Map<String, ClassifiedDirectorySummary> directories;

  ClassifiedFileEntry? findByPath(String path) {
    for (final entry in files) {
      if (entry.path == path) return entry;
    }
    return null;
  }

  factory ConfigClassifyResult.fromJson(Map<String, Object?> json) {
    final dirs = <String, ClassifiedDirectorySummary>{};
    final rawDirs = json['directories'];
    if (rawDirs is Map) {
      for (final entry in rawDirs.entries) {
        final key = entry.key;
        final value = entry.value;
        if (key is String && value is Map) {
          dirs[key] = ClassifiedDirectorySummary.fromJson(
            value.cast<String, Object?>(),
          );
        }
      }
    }
    return ConfigClassifyResult(
      files: _parseObjectList(json['files'], ClassifiedFileEntry.fromJson),
      directories: Map<String, ClassifiedDirectorySummary>.unmodifiable(dirs),
    );
  }
}

// ---------------------------------------------------------------------------
// file.read / file.write / config.set
// ---------------------------------------------------------------------------

class FileReadResult {
  const FileReadResult({
    required this.path,
    required this.kind,
    required this.mode,
    required this.bytes,
    required this.baseHash,
    required this.exists,
    required this.readonly,
    required this.hidden,
    this.reasons = const <ClassificationReason>[],
  });

  final String path;
  final String kind;
  final ConfigMode mode;
  final String bytes;
  final String baseHash;
  final bool exists;
  final bool readonly;
  final bool hidden;
  final List<ClassificationReason> reasons;

  factory FileReadResult.fromJson(Map<String, Object?> json) => FileReadResult(
    path: json['path'] as String? ?? '',
    kind: json['kind'] as String? ?? '',
    mode: ConfigMode.fromWire(json['mode']),
    bytes: json['bytes'] as String? ?? '',
    baseHash: json['base_hash'] as String? ?? '',
    exists: json['exists'] as bool? ?? false,
    readonly: json['readonly'] as bool? ?? false,
    hidden: json['hidden'] as bool? ?? false,
    reasons: _parseObjectList(json['reasons'], ClassificationReason.fromJson),
  );
}

class FileWriteResult {
  const FileWriteResult({
    required this.path,
    required this.kind,
    required this.mode,
    required this.bytes,
    required this.baseHash,
    this.diagnostics = const <ConfigDiagnostic>[],
  });

  final String path;
  final String kind;
  final ConfigMode mode;
  final String bytes;
  final String baseHash;
  final List<ConfigDiagnostic> diagnostics;

  factory FileWriteResult.fromJson(Map<String, Object?> json) =>
      FileWriteResult(
        path: json['path'] as String? ?? '',
        kind: json['kind'] as String? ?? '',
        mode: ConfigMode.fromWire(json['mode']),
        bytes: json['bytes'] as String? ?? '',
        baseHash: json['base_hash'] as String? ?? '',
        diagnostics: _parseObjectList(
          json['diagnostics'],
          ConfigDiagnostic.fromJson,
        ),
      );
}

class ConfigSetResult {
  const ConfigSetResult({
    required this.path,
    required this.kind,
    required this.mode,
    required this.name,
    this.atom,
    required this.bytes,
    required this.baseHash,
    this.diagnostics = const <ConfigDiagnostic>[],
  });

  final String path;
  final String kind;
  final ConfigMode mode;
  final String name;
  final String? atom;
  final String bytes;
  final String baseHash;
  final List<ConfigDiagnostic> diagnostics;

  factory ConfigSetResult.fromJson(Map<String, Object?> json) =>
      ConfigSetResult(
        path: json['path'] as String? ?? '',
        kind: json['kind'] as String? ?? '',
        mode: ConfigMode.fromWire(json['mode']),
        name: json['name'] as String? ?? '',
        atom: json['atom'] as String?,
        bytes: json['bytes'] as String? ?? '',
        baseHash: json['base_hash'] as String? ?? '',
        diagnostics: _parseObjectList(
          json['diagnostics'],
          ConfigDiagnostic.fromJson,
        ),
      );
}

// ---------------------------------------------------------------------------
// config.list_entries / atom.* / sets.* / world_sets.* / tags.set / notes.set
// ---------------------------------------------------------------------------

/// One parsed entry from `config.list_entries`.
///
/// **T7**: [pinVersion] is kept strictly distinct from [version] and is never
/// conflated with `package.mask`.
class ConfigEntryItem {
  const ConfigEntryItem({
    required this.line,
    this.kind = 'atom',
    this.atom,
    this.raw = '',
    this.packageId,
    this.repository,
    this.versionOp,
    this.version,
    this.pinVersion,
    this.tags = const <String>[],
    this.favorite = false,
    this.note,
    this.notes = const <String>[],
    this.setName,
    this.actions = const <String>[],
    this.envNames = const <String>[],
  });

  final int line;
  final String kind;
  final String? atom;
  final String raw;
  final String? packageId;
  final String? repository;
  final String? versionOp;
  final String? version;
  final String? pinVersion;
  final List<String> tags;
  final bool favorite;
  final String? note;
  final List<String> notes;
  final String? setName;
  final List<String> actions;
  final List<String> envNames;

  bool get isSetInclude => kind == 'set' || (setName != null && atom == null);

  factory ConfigEntryItem.fromJson(Map<String, Object?> json) =>
      ConfigEntryItem(
        line: _asInt(json['line']) ?? 0,
        kind:
            json['kind'] as String? ??
            (json['set'] is String && json['atom'] == null ? 'set' : 'atom'),
        atom: json['atom'] as String?,
        raw: json['raw'] as String? ?? '',
        packageId: json['package_id'] as String?,
        repository: json['repository'] as String?,
        versionOp: json['version_op'] as String?,
        version: json['version'] as String?,
        pinVersion: json['pin_version'] as String?,
        tags: _asStringList(json['tags']),
        favorite: json['favorite'] as bool? ?? false,
        note: json['note'] as String?,
        notes: _asStringList(json['notes']),
        setName: json['set'] as String?,
        actions: _asStringList(json['actions']),
        envNames: _asStringList(json['env_names']),
      );
}

class ListEntriesResult {
  const ListEntriesResult({
    required this.file,
    required this.path,
    required this.kind,
    required this.mode,
    required this.exists,
    required this.readonly,
    required this.baseHash,
    required this.entries,
    this.setAnnotationsTags = const <String>[],
    this.setAnnotationsNote,
    this.reasons = const <ClassificationReason>[],
  });

  final String file;
  final String path;
  final String kind;
  final ConfigMode mode;
  final bool exists;
  final bool readonly;
  final String baseHash;
  final List<ConfigEntryItem> entries;
  final List<String> setAnnotationsTags;
  final String? setAnnotationsNote;
  final List<ClassificationReason> reasons;

  bool get isSimple => mode == ConfigMode.simple;

  factory ListEntriesResult.fromJson(Map<String, Object?> json) {
    final ann = json['set_annotations'];
    return ListEntriesResult(
      file: json['file'] as String? ?? '',
      path: json['path'] as String? ?? '',
      kind: json['kind'] as String? ?? '',
      mode: ConfigMode.fromWire(json['mode']),
      exists: json['exists'] as bool? ?? false,
      readonly: json['readonly'] as bool? ?? false,
      baseHash: json['base_hash'] as String? ?? '',
      entries: _parseObjectList(json['entries'], ConfigEntryItem.fromJson),
      setAnnotationsTags: ann is Map
          ? _asStringList(ann['tags'])
          : const <String>[],
      setAnnotationsNote: ann is Map ? ann['note'] as String? : null,
      reasons: _parseObjectList(json['reasons'], ClassificationReason.fromJson),
    );
  }
}

class AtomAddResult {
  const AtomAddResult({
    required this.file,
    required this.path,
    required this.mode,
    required this.baseHash,
    required this.atom,
    required this.line,
    this.setName,
  });

  final String file;
  final String path;
  final ConfigMode mode;
  final String baseHash;
  final String atom;
  final int line;
  final String? setName;

  factory AtomAddResult.fromJson(Map<String, Object?> json) => AtomAddResult(
    file: json['file'] as String? ?? '',
    path: json['path'] as String? ?? '',
    mode: ConfigMode.fromWire(json['mode']),
    baseHash: json['base_hash'] as String? ?? '',
    atom: json['atom'] as String? ?? '',
    line: _asInt(json['line']) ?? 0,
    setName: json['set'] as String?,
  );
}

class AtomRemoveResult {
  const AtomRemoveResult({
    required this.file,
    required this.path,
    required this.mode,
    required this.baseHash,
    required this.removedAtom,
    required this.removedLine,
    this.setName,
  });

  final String file;
  final String path;
  final ConfigMode mode;
  final String baseHash;
  final String removedAtom;
  final int removedLine;
  final String? setName;

  factory AtomRemoveResult.fromJson(Map<String, Object?> json) =>
      AtomRemoveResult(
        file: json['file'] as String? ?? '',
        path: json['path'] as String? ?? '',
        mode: ConfigMode.fromWire(json['mode']),
        baseHash: json['base_hash'] as String? ?? '',
        removedAtom: json['removed_atom'] as String? ?? '',
        removedLine: _asInt(json['removed_line']) ?? 0,
        setName: json['set'] as String?,
      );
}

class WorldSetEditResult {
  const WorldSetEditResult({
    required this.file,
    required this.path,
    required this.setName,
    required this.mode,
    required this.baseHash,
    required this.changed,
  });

  final String file;
  final String path;
  final String setName;
  final ConfigMode mode;
  final String baseHash;
  final bool changed;

  factory WorldSetEditResult.fromJson(Map<String, Object?> json) =>
      WorldSetEditResult(
        file: json['file'] as String? ?? '',
        path: json['path'] as String? ?? '',
        setName: json['set'] as String? ?? '',
        mode: ConfigMode.fromWire(json['mode']),
        baseHash: json['base_hash'] as String? ?? '',
        changed: json['changed'] as bool? ?? false,
      );
}

class TagsSetResult {
  const TagsSetResult({
    required this.file,
    required this.path,
    required this.line,
    required this.tags,
    required this.mode,
    required this.baseHash,
  });

  final String file;
  final String path;
  final int line;
  final List<String> tags;
  final ConfigMode mode;
  final String baseHash;

  factory TagsSetResult.fromJson(Map<String, Object?> json) => TagsSetResult(
    file: json['file'] as String? ?? '',
    path: json['path'] as String? ?? '',
    line: _asInt(json['line']) ?? 0,
    tags: _asStringList(json['tags']),
    mode: ConfigMode.fromWire(json['mode']),
    baseHash: json['base_hash'] as String? ?? '',
  );
}

class NotesSetResult {
  const NotesSetResult({
    required this.file,
    required this.path,
    required this.line,
    required this.text,
    required this.notes,
    required this.mode,
    required this.baseHash,
  });

  final String file;
  final String path;
  final int line;
  final String text;
  final List<String> notes;
  final ConfigMode mode;
  final String baseHash;

  factory NotesSetResult.fromJson(Map<String, Object?> json) => NotesSetResult(
    file: json['file'] as String? ?? '',
    path: json['path'] as String? ?? '',
    line: _asInt(json['line']) ?? 0,
    text: json['text'] as String? ?? '',
    notes: _asStringList(json['notes']),
    mode: ConfigMode.fromWire(json['mode']),
    baseHash: json['base_hash'] as String? ?? '',
  );
}

// ---------------------------------------------------------------------------
// hooks.list / hooks.set_enabled (**U1**)
// ---------------------------------------------------------------------------

class HookFunctionEntry {
  const HookFunctionEntry({
    required this.name,
    required this.phase,
    this.timing,
    required this.file,
    required this.line,
    required this.enabled,
    required this.fileEnabled,
    required this.functionEnabled,
    required this.mayAbort,
    required this.status,
  });

  final String name;
  final String phase;
  final String? timing;
  final String file;
  final int line;
  final bool enabled;
  final bool fileEnabled;
  final bool functionEnabled;
  final bool mayAbort;
  final String status;

  factory HookFunctionEntry.fromJson(Map<String, Object?> json) =>
      HookFunctionEntry(
        name: json['name'] as String? ?? '',
        phase: json['phase'] as String? ?? '',
        timing: json['timing'] as String?,
        file: json['file'] as String? ?? '',
        line: _asInt(json['line']) ?? 0,
        enabled: json['enabled'] as bool? ?? false,
        fileEnabled: json['file_enabled'] as bool? ?? false,
        functionEnabled: json['function_enabled'] as bool? ?? false,
        mayAbort: json['may_abort'] as bool? ?? false,
        status: json['status'] as String? ?? 'exposed',
      );
}

class HookFileSummary {
  const HookFileSummary({
    required this.file,
    required this.path,
    required this.kind,
    required this.mode,
    required this.enabled,
    required this.hidden,
    required this.baseHash,
    required this.valid,
    required this.diagnostics,
    required this.functions,
  });

  final String file;
  final String path;
  final String kind;
  final ConfigMode mode;
  final bool enabled;
  final bool hidden;
  final String baseHash;
  final bool valid;
  final List<ConfigDiagnostic> diagnostics;
  final List<HookFunctionEntry> functions;

  factory HookFileSummary.fromJson(Map<String, Object?> json) =>
      HookFileSummary(
        file: json['file'] as String? ?? '',
        path: json['path'] as String? ?? '',
        kind: json['kind'] as String? ?? '',
        mode: ConfigMode.fromWire(json['mode']),
        enabled: json['enabled'] as bool? ?? false,
        hidden: json['hidden'] as bool? ?? false,
        baseHash: json['base_hash'] as String? ?? '',
        valid: json['valid'] as bool? ?? true,
        diagnostics: _parseObjectList(
          json['diagnostics'],
          ConfigDiagnostic.fromJson,
        ),
        functions: _parseObjectList(
          json['functions'],
          HookFunctionEntry.fromJson,
        ),
      );
}

class HooksListResult {
  const HooksListResult({
    required this.exposedPhases,
    required this.files,
    required this.functions,
  });

  final List<String> exposedPhases;
  final List<HookFileSummary> files;
  final List<HookFunctionEntry> functions;

  factory HooksListResult.fromJson(Map<String, Object?> json) =>
      HooksListResult(
        exposedPhases: _asStringList(json['exposed_phases']),
        files: _parseObjectList(json['files'], HookFileSummary.fromJson),
        functions: _parseObjectList(
          json['functions'],
          HookFunctionEntry.fromJson,
        ),
      );
}

class HookSetEnabledResult {
  const HookSetEnabledResult({
    required this.file,
    required this.previousFile,
    this.function,
    required this.enabled,
    required this.fileEnabled,
    this.functionEnabled,
    required this.mode,
    required this.baseHash,
    this.diagnostics = const <ConfigDiagnostic>[],
  });

  final String file;
  final String previousFile;
  final String? function;
  final bool enabled;
  final bool fileEnabled;
  final bool? functionEnabled;
  final ConfigMode mode;
  final String baseHash;
  final List<ConfigDiagnostic> diagnostics;

  factory HookSetEnabledResult.fromJson(Map<String, Object?> json) =>
      HookSetEnabledResult(
        file: json['file'] as String? ?? '',
        previousFile: json['previous_file'] as String? ?? '',
        function: json['function'] as String?,
        enabled: json['enabled'] as bool? ?? false,
        fileEnabled: json['file_enabled'] as bool? ?? false,
        functionEnabled: json['function_enabled'] as bool?,
        mode: ConfigMode.fromWire(json['mode']),
        baseHash: json['base_hash'] as String? ?? '',
        diagnostics: _parseObjectList(
          json['diagnostics'],
          ConfigDiagnostic.fromJson,
        ),
      );
}

// ---------------------------------------------------------------------------
// repo.sync
// ---------------------------------------------------------------------------

enum RepoSyncStatus { synced, skipped, failed }

class RepoSyncEntryReport {
  const RepoSyncEntryReport({
    required this.repo,
    this.syncType,
    this.syncUri,
    this.location,
    required this.status,
    this.changed = false,
    this.preRev,
    this.postRev,
    this.reason,
    this.errorCode,
    this.error,
  });

  final String repo;
  final String? syncType;
  final String? syncUri;
  final String? location;
  final RepoSyncStatus status;
  final bool changed;
  final String? preRev;
  final String? postRev;
  final String? reason;
  final String? errorCode;
  final String? error;

  factory RepoSyncEntryReport.fromJson(Map<String, Object?> json) {
    final rawStatus = json['status'] as String?;
    final status = switch (rawStatus) {
      'synced' => RepoSyncStatus.synced,
      'failed' => RepoSyncStatus.failed,
      _ => RepoSyncStatus.skipped,
    };
    return RepoSyncEntryReport(
      repo: json['repo'] as String? ?? '',
      syncType: json['sync_type'] as String?,
      syncUri: json['sync_uri'] as String?,
      location: json['location'] as String?,
      status: status,
      changed: json['changed'] as bool? ?? false,
      preRev: json['pre_rev'] as String?,
      postRev: json['post_rev'] as String?,
      reason: json['reason'] as String?,
      errorCode: json['code'] as String?,
      error: json['error'] as String?,
    );
  }
}

class RepoSyncHooksSummary {
  const RepoSyncHooksSummary({required this.executed, this.skippedReason});

  final bool executed;
  final String? skippedReason;

  factory RepoSyncHooksSummary.fromJson(Object? rawJson) {
    if (rawJson is! Map) {
      return const RepoSyncHooksSummary(executed: false);
    }
    return RepoSyncHooksSummary(
      executed: rawJson['executed'] as bool? ?? false,
      skippedReason: rawJson['skipped_reason'] as String?,
    );
  }
}

class RepoSyncReport {
  const RepoSyncReport({
    required this.repoResults,
    required this.changedRepos,
    required this.syncHooks,
  });

  final List<RepoSyncEntryReport> repoResults;
  final List<String> changedRepos;
  final RepoSyncHooksSummary syncHooks;

  int get syncedCount =>
      repoResults.where((r) => r.status == RepoSyncStatus.synced).length;
  int get skippedCount =>
      repoResults.where((r) => r.status == RepoSyncStatus.skipped).length;
  int get failedCount =>
      repoResults.where((r) => r.status == RepoSyncStatus.failed).length;
  bool get hasFailures => failedCount > 0;
  bool get hasPartialFailures => failedCount > 0 && syncedCount > 0;

  factory RepoSyncReport.fromJson(Map<String, Object?> json) => RepoSyncReport(
    repoResults: _parseObjectList(
      json['repo_results'],
      RepoSyncEntryReport.fromJson,
    ),
    changedRepos: _asStringList(json['changed_repos']),
    syncHooks: RepoSyncHooksSummary.fromJson(json['sync_hooks']),
  );
}

// ---------------------------------------------------------------------------
// U7 MAKEOPTS helper
// ---------------------------------------------------------------------------

/// Parses `-jN` from a `MAKEOPTS` string without clamping `N`.
/// Returns `null` if no `-j<digits>` token is present.
int? parseMakeOptsJobs(String raw) {
  final match = RegExp(r'(?:^|\s)-j(\d+)(?:\s|$)').firstMatch(raw.trim());
  if (match == null) return null;
  return int.tryParse(match.group(1)!);
}

// ---------------------------------------------------------------------------
// Typed client
// ---------------------------------------------------------------------------

/// Typed wrapper over [GetterRpcClient] for getter config, entries, hooks,
/// raw file editing, and repository sync.
class GetterConfigRpcClient {
  const GetterConfigRpcClient(this.rpc);

  final GetterRpcClient rpc;

  Future<ConfigSchema> configSchema() async =>
      ConfigSchema.fromJson(await rpc.jsonRpcMap('config.schema'));

  Future<ConfigShowResult> configGet({
    String? atom,
    String? packageId,
    String? version,
    String? repository,
    String? name,
  }) async => ConfigShowResult.fromJson(
    await rpc.jsonRpcMap('config.get', <String, Object?>{
      'atom': ?atom,
      'package_id': ?packageId,
      'version': ?version,
      'repository': ?repository,
      'name': ?name,
    }),
  );

  Future<ConfigClassifyResult> configClassify({List<String>? paths}) async =>
      ConfigClassifyResult.fromJson(
        await rpc.jsonRpcMap('config.classify', <String, Object?>{
          'paths': paths,
        }),
      );

  Future<ConfigSetResult> configSet({
    required String name,
    String? atom,
    required Object? value,
    required String baseHash,
  }) async => ConfigSetResult.fromJson(
    await rpc.jsonRpcMap('config.set', <String, Object?>{
      'name': name,
      'atom': ?atom,
      'value': value,
      'base_hash': baseHash,
    }),
  );

  Future<FileReadResult> fileRead(String path) async => FileReadResult.fromJson(
    await rpc.jsonRpcMap('file.read', <String, Object?>{'path': path}),
  );

  Future<FileWriteResult> fileWrite({
    required String path,
    required String bytes,
    required String baseHash,
  }) async => FileWriteResult.fromJson(
    await rpc.jsonRpcMap('file.write', <String, Object?>{
      'path': path,
      'bytes': bytes,
      'base_hash': baseHash,
    }),
  );

  Future<ListEntriesResult> configListEntries(String file) async =>
      ListEntriesResult.fromJson(
        await rpc.jsonRpcMap('config.list_entries', <String, Object?>{
          'file': file,
        }),
      );

  Future<AtomAddResult> atomAdd({
    required String file,
    required String atom,
    required String baseHash,
  }) async => AtomAddResult.fromJson(
    await rpc.jsonRpcMap('atom.add', <String, Object?>{
      'file': file,
      'atom': atom,
      'base_hash': baseHash,
    }),
  );

  Future<AtomRemoveResult> atomRemove({
    required String file,
    required String atom,
    required int line,
    required String baseHash,
  }) async => AtomRemoveResult.fromJson(
    await rpc.jsonRpcMap('atom.remove', <String, Object?>{
      'file': file,
      'atom': atom,
      'line': line,
      'base_hash': baseHash,
    }),
  );

  Future<AtomAddResult> setsAdd({
    required String set,
    required String atom,
    required String baseHash,
  }) async => AtomAddResult.fromJson(
    await rpc.jsonRpcMap('sets.add', <String, Object?>{
      'set': set,
      'atom': atom,
      'base_hash': baseHash,
    }),
  );

  Future<AtomRemoveResult> setsRemove({
    required String set,
    required String atom,
    required int line,
    required String baseHash,
  }) async => AtomRemoveResult.fromJson(
    await rpc.jsonRpcMap('sets.remove', <String, Object?>{
      'set': set,
      'atom': atom,
      'line': line,
      'base_hash': baseHash,
    }),
  );

  Future<WorldSetEditResult> worldSetsAdd({
    required String set,
    required String baseHash,
  }) async => WorldSetEditResult.fromJson(
    await rpc.jsonRpcMap('world_sets.add', <String, Object?>{
      'set': set,
      'base_hash': baseHash,
    }),
  );

  Future<WorldSetEditResult> worldSetsRemove({
    required String set,
    required String baseHash,
  }) async => WorldSetEditResult.fromJson(
    await rpc.jsonRpcMap('world_sets.remove', <String, Object?>{
      'set': set,
      'base_hash': baseHash,
    }),
  );

  Future<TagsSetResult> tagsSet({
    required String file,
    required int line,
    required List<String> tags,
    required String baseHash,
  }) async => TagsSetResult.fromJson(
    await rpc.jsonRpcMap('tags.set', <String, Object?>{
      'file': file,
      'line': line,
      'tags': tags,
      'base_hash': baseHash,
    }),
  );

  Future<NotesSetResult> notesSet({
    required String file,
    required int line,
    required String text,
    required String baseHash,
  }) async => NotesSetResult.fromJson(
    await rpc.jsonRpcMap('notes.set', <String, Object?>{
      'file': file,
      'line': line,
      'text': text,
      'base_hash': baseHash,
    }),
  );

  Future<HooksListResult> hooksList() async =>
      HooksListResult.fromJson(await rpc.jsonRpcMap('hooks.list'));

  Future<HookSetEnabledResult> hooksSetEnabled({
    required String file,
    String? function,
    required bool enabled,
    required String baseHash,
  }) async => HookSetEnabledResult.fromJson(
    await rpc.jsonRpcMap('hooks.set_enabled', <String, Object?>{
      'file': file,
      'function': function,
      'enabled': enabled,
      'base_hash': baseHash,
    }),
  );

  Future<RepoSyncReport> repoSync({List<String>? repos}) async =>
      RepoSyncReport.fromJson(
        await rpc.jsonRpcMap('repo.sync', <String, Object?>{'repos': ?repos}),
      );

  /// Runs getter's in-memory Save validation pipeline on [bytes] without
  /// writing to disk.
  Future<EditorDiagnosticsResult> editorDiagnostics({
    required String path,
    required String bytes,
  }) async => EditorDiagnosticsResult.fromJson(
    await rpc.jsonRpcMap('editor.diagnostics', <String, Object?>{
      'path': path,
      'bytes': bytes,
    }),
  );

  /// Requests context-aware completion items at 1-based ([line], [column]).
  Future<EditorCompleteResult> editorComplete({
    required String path,
    required int line,
    required int column,
    String? bytes,
  }) async => EditorCompleteResult.fromJson(
    await rpc.jsonRpcMap('editor.complete', <String, Object?>{
      'path': path,
      'line': line,
      'column': column,
      'bytes': ?bytes,
    }),
  );

  /// Requests hover documentation for the token at 1-based ([line], [column]).
  /// Returns `null` when getter has no metadata for that token.
  Future<EditorHoverInfo?> editorHover({
    required String path,
    required int line,
    required int column,
    String? bytes,
  }) async {
    final raw = await rpc.jsonRpc('editor.hover', <String, Object?>{
      'path': path,
      'line': line,
      'column': column,
      'bytes': ?bytes,
    });
    if (raw == null) return null;
    if (raw is Map<String, Object?>) return EditorHoverInfo.fromJson(raw);
    if (raw is Map) {
      return EditorHoverInfo.fromJson(raw.cast<String, Object?>());
    }
    throw GetterRpcException(
      code: -32603,
      message: 'Getter JSON-RPC editor.hover returned a non-object result',
      data: raw,
    );
  }
}

// ---------------------------------------------------------------------------
// Slice 2b: Editor intelligence (`editor.*`)
// ---------------------------------------------------------------------------

/// Result payload of `editor.diagnostics`.
class EditorDiagnosticsResult {
  const EditorDiagnosticsResult({
    required this.path,
    required this.kind,
    required this.mode,
    required this.valid,
    required this.diagnostics,
  });

  final String path;
  final String kind;
  final ConfigMode mode;
  final bool valid;
  final List<ConfigDiagnostic> diagnostics;

  factory EditorDiagnosticsResult.fromJson(Map<String, Object?> json) =>
      EditorDiagnosticsResult(
        path: json['path'] as String? ?? '',
        kind: json['kind'] as String? ?? '',
        mode: ConfigMode.fromWire(json['mode']),
        valid: json['valid'] as bool? ?? false,
        diagnostics: _parseObjectList(
          json['diagnostics'],
          ConfigDiagnostic.fromJson,
        ),
      );
}

/// Single completion item returned by `editor.complete`.
class EditorCompletionItem {
  const EditorCompletionItem({
    required this.label,
    required this.kind,
    required this.detailI18n,
    required this.insert,
  });

  final String label;
  final String kind;
  final String detailI18n;
  final String insert;

  factory EditorCompletionItem.fromJson(Map<String, Object?> json) =>
      EditorCompletionItem(
        label: json['label'] as String? ?? '',
        kind: json['kind'] as String? ?? '',
        detailI18n: json['detail_i18n'] as String? ?? '',
        insert: json['insert'] as String? ?? '',
      );
}

/// Result payload of `editor.complete`.
class EditorCompleteResult {
  const EditorCompleteResult({
    required this.path,
    required this.kind,
    required this.items,
  });

  final String path;
  final String kind;
  final List<EditorCompletionItem> items;

  factory EditorCompleteResult.fromJson(Map<String, Object?> json) =>
      EditorCompleteResult(
        path: json['path'] as String? ?? '',
        kind: json['kind'] as String? ?? '',
        items: _parseObjectList(json['items'], EditorCompletionItem.fromJson),
      );
}

/// Structured hover documentation returned by `editor.hover`.
class EditorHoverInfo {
  const EditorHoverInfo({
    required this.title,
    required this.descriptionI18n,
    required this.kind,
    this.valueType,
    this.defaultValue,
    this.invariants = const <String>[],
  });

  final String title;
  final String descriptionI18n;
  final String kind;
  final String? valueType;
  final String? defaultValue;
  final List<String> invariants;

  factory EditorHoverInfo.fromJson(Map<String, Object?> json) =>
      EditorHoverInfo(
        title: json['title'] as String? ?? '',
        descriptionI18n: json['description_i18n'] as String? ?? '',
        kind: json['kind'] as String? ?? '',
        valueType: json['value_type'] as String?,
        defaultValue: json['default'] as String?,
        invariants: _asStringList(json['invariants']),
      );
}

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

int? _asInt(Object? raw) {
  if (raw is int) return raw;
  if (raw is num) return raw.toInt();
  return null;
}

List<String> _asStringList(Object? raw) {
  if (raw is! List) return const <String>[];
  return raw.whereType<String>().toList(growable: false);
}

List<T> _parseObjectList<T>(
  Object? raw,
  T Function(Map<String, Object?>) parse,
) {
  if (raw is! List) return <T>[];
  return <T>[
    for (final item in raw)
      if (item is Map) parse(item.cast<String, Object?>()),
  ];
}
