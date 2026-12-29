extern crate jni;

#[cfg(target_os = "android")]
use getter::core::provider_setup::{SecretStore, SecretStoreError};
use getter::operations::autogen::{self, AutogenAcceptance, AutogenOperationError};
use getter::operations::fdroid_autogen;
use getter::operations::fdroid_catalog::{self, FdroidEndpointConfig};
use getter::operations::github_autogen;
#[cfg(any(target_os = "android", test))]
use getter::operations::google_play::{self, GooglePlayBridgeError, GooglePlayBridgeResponse};
#[cfg(target_os = "android")]
use getter::operations::google_play::{GooglePlayBridgeRequest, GooglePlayBridgeTransport};
use getter::operations::legacy_room::{self, LegacyRoomOperationError};
use getter::operations::onboarding::{self, SetupAcceptance, SetupPreview};
use getter::operations::provider_cache::{ProviderCacheMode, ProviderCacheSource};
#[cfg(target_os = "android")]
use getter::operations::provider_secrets;
use getter::operations::provider_setup_host::ProviderSetupHost;
#[cfg(target_os = "android")]
use getter::operations::provider_setup_host::{
    DefaultHostCapabilities, DefaultSetupActionHandler, HostCapabilityProvider, SetupActionHandler,
};
use getter::operations::provider_setup_rpc;
use getter::operations::read_model::{self, ReadModelOperationError};
use getter::operations::runtime as runtime_operations;
use getter::operations::startup as startup_operations;
use getter::rpc::server::run_server_hanging;
#[cfg(target_os = "android")]
use getter::rustls_platform_verifier;
use jni::objects::{JObject, JString, JValue};
use jni::JNIEnv;
use serde::Deserialize;
use serde_json::{json, Value};
use std::collections::{BTreeMap, VecDeque};
use std::path::{Path, PathBuf};
use std::sync::mpsc::channel;
use std::sync::{Arc, Mutex, OnceLock, RwLock};
use std::thread;
use upgradeall_platform_adapter::InstalledInventoryScanOptions;
#[cfg(target_os = "android")]
use upgradeall_platform_adapter::PlatformAdapter;

const MAIN_DB_FILE: &str = "main.db";
const CACHE_DB_FILE: &str = "cache.db";
const MAX_RUNTIME_NOTIFICATION_QUEUE: usize = 64;

static GETTER_RUNTIME: OnceLock<Mutex<getter::core::runtime::GetterRuntime>> = OnceLock::new();
static RUNTIME_NOTIFICATIONS: OnceLock<Mutex<VecDeque<Value>>> = OnceLock::new();

#[derive(Debug, Deserialize)]
struct PreviewInstalledAutogenRequest {
    data_dir: PathBuf,
    #[serde(default)]
    scan_options: InstalledInventoryScanOptions,
}

#[derive(Debug, Deserialize)]
struct ApplyInstalledAutogenRequest {
    data_dir: PathBuf,
    preview: Value,
    #[serde(default)]
    acceptance: ApplyAutogenAcceptance,
}

#[derive(Debug, Deserialize)]
#[serde(deny_unknown_fields)]
struct PreviewFreshInstallSetupRequest {
    data_dir: PathBuf,
    #[serde(default)]
    scan_options: InstalledInventoryScanOptions,
}

#[derive(Debug, Deserialize)]
#[serde(deny_unknown_fields)]
struct ApplyFreshInstallSetupRequest {
    data_dir: PathBuf,
    preview_id: String,
    #[serde(default)]
    accepted_package_ids: Option<Vec<String>>,
    #[serde(default)]
    accept_all: bool,
}

#[derive(Debug, Deserialize)]
struct PreviewFdroidAutogenRequest {
    data_dir: PathBuf,
    #[serde(default)]
    payload: Value,
}

#[derive(Debug, Deserialize)]
#[serde(deny_unknown_fields)]
struct RefreshDefaultFdroidCatalogCacheRequest {
    data_dir: PathBuf,
}

#[derive(Debug, Deserialize)]
struct ApplyFdroidAutogenRequest {
    data_dir: PathBuf,
    preview: Value,
    #[serde(default)]
    acceptance: ApplyAutogenAcceptance,
}

#[derive(Debug, Deserialize)]
#[serde(deny_unknown_fields)]
struct PreviewGithubAutogenRequest {
    data_dir: PathBuf,
    owner: String,
    repo: String,
    android_package: String,
    #[serde(default)]
    display_name: Option<String>,
}

#[derive(Debug, Deserialize)]
struct ApplyGithubAutogenRequest {
    data_dir: PathBuf,
    preview: Value,
    #[serde(default)]
    acceptance: ApplyAutogenAcceptance,
}

#[derive(Debug, Deserialize)]
struct ImportLegacyRoomDatabaseRequest {
    data_dir: PathBuf,
    database_path: PathBuf,
}

#[derive(Debug, Deserialize)]
struct LegacyReportListRequest {
    data_dir: PathBuf,
}

#[derive(Debug, Deserialize)]
#[serde(deny_unknown_fields)]
struct StartupRequest {
    data_dir: PathBuf,
    #[serde(default)]
    scan_options: InstalledInventoryScanOptions,
}

#[derive(Debug, Deserialize)]
struct ReadOperationRequest {
    data_dir: PathBuf,
    operation: String,
    #[serde(default)]
    payload: Value,
}

#[derive(Debug, Deserialize)]
struct RuntimeOperationRequest {
    operation: String,
    #[serde(default)]
    payload: Value,
    #[serde(default)]
    data_dir: Option<PathBuf>,
}

#[derive(Debug, Deserialize)]
#[serde(deny_unknown_fields)]
struct PrepareInstallRequest {
    data_dir: PathBuf,
    package_id: getter::core::PackageId,
}

#[derive(Debug, Default, Deserialize)]
struct ApplyAutogenAcceptance {
    #[serde(default)]
    mode: Option<String>,
    #[serde(default)]
    package_ids: Vec<getter::core::PackageId>,
}

#[no_mangle]
pub extern "C" fn Java_net_xzos_upgradeall_getter_NativeLib_runServer<'local>(
    mut env: JNIEnv<'local>,
    _: JObject<'local>,
    context: JObject<'local>,
    callback: JObject<'local>,
) -> JString<'local> {
    if let Err(error) = init_android_integrations(&mut env, &context) {
        return java_string_or_fallback(&mut env, error);
    }

    let (startup_tx, startup_rx) = channel::<Result<String, String>>();
    thread::spawn(move || {
        let runtime = match tokio::runtime::Runtime::new() {
            Ok(rt) => rt,
            Err(e) => {
                let _ = startup_tx.send(Err(format!("Error creating Tokio runtime: {}", e)));
                return;
            }
        };
        runtime.block_on(async move {
            let address = "127.0.0.1:0";
            let startup_error_tx = startup_tx.clone();
            if let Err(e) = run_server_hanging(address, move |url| {
                startup_tx
                    .send(Ok(url.to_string()))
                    .map_err(|_| getter::rpc::server::RpcServerError::StartupCallback)?;
                Ok(())
            })
            .await
            {
                // If startup failed before the URL callback, report it to JNI.
                // If startup succeeded, NativeLib.runServer has already returned
                // to Kotlin and the placeholder server intentionally lives for
                // the lifetime of this background thread.
                let _ = startup_error_tx.send(Err(format!("Error running server: {}", e)));
            }
        });
    });
    let url = match startup_rx.recv() {
        Ok(Ok(url)) => url,
        Ok(Err(error)) => {
            return java_string_or_fallback(&mut env, error);
        }
        Err(e) => {
            return java_string_or_fallback(
                &mut env,
                format!("Error receiving URL from server thread: {}", e),
            );
        }
    };
    let jurl = match env.new_string(url) {
        Ok(jurl) => jurl,
        Err(e) => {
            return java_string_or_fallback(
                &mut env,
                format!("Error creating URL Java string: {e}"),
            );
        }
    };
    let call_result = env.call_method(
        callback,
        "callback",
        "(Ljava/lang/String;)V",
        &[JValue::Object(&jurl)],
    );

    if let Err(e) = call_result {
        return java_string_or_fallback(&mut env, format!("JNI call error: {e}"));
    }

    java_string_or_fallback(&mut env, "")
}

#[no_mangle]
pub extern "C" fn Java_net_xzos_upgradeall_getter_NativeLib_initializeBridge<'local>(
    mut env: JNIEnv<'local>,
    _: JObject<'local>,
    context: JObject<'local>,
) -> JString<'local> {
    let response = match init_android_integrations(&mut env, &context) {
        Ok(()) => {
            init_getter_runtime();
            success_envelope("bridge initialize", json!({ "initialized": true }))
        }
        Err(error) => error_envelope(
            "bridge initialize",
            "bridge.initialize_error",
            "Getter native bridge initialization failed",
            Some(error),
        ),
    };
    java_string_or_fallback(&mut env, response)
}

#[no_mangle]
pub extern "C" fn Java_net_xzos_upgradeall_getter_NativeLib_previewInstalledAutogen<'local>(
    mut env: JNIEnv<'local>,
    _: JObject<'local>,
    context: JObject<'local>,
    request_json: JString<'local>,
) -> JString<'local> {
    let command = "autogen installed preview";
    let response = match jstring_to_string(&mut env, &request_json)
        .and_then(|raw| preview_installed_autogen(&mut env, &context, &raw))
    {
        Ok(data) => success_envelope(command, data),
        Err(error) => operation_error_envelope(command, error),
    };
    java_string_or_fallback(&mut env, response)
}

#[no_mangle]
pub extern "C" fn Java_net_xzos_upgradeall_getter_NativeLib_previewFreshInstallSetup<'local>(
    mut env: JNIEnv<'local>,
    _: JObject<'local>,
    context: JObject<'local>,
    request_json: JString<'local>,
) -> JString<'local> {
    let command = "setup preview";
    let response = match jstring_to_string(&mut env, &request_json)
        .and_then(|raw| preview_fresh_install_setup(&mut env, &context, &raw))
    {
        Ok(data) => success_envelope(command, data),
        Err(error) => operation_error_envelope(command, error),
    };
    java_string_or_fallback(&mut env, response)
}

#[no_mangle]
pub extern "C" fn Java_net_xzos_upgradeall_getter_NativeLib_applyFreshInstallSetup<'local>(
    mut env: JNIEnv<'local>,
    _: JObject<'local>,
    request_json: JString<'local>,
) -> JString<'local> {
    let command = "setup apply";
    let response = match jstring_to_string(&mut env, &request_json)
        .and_then(|raw| apply_fresh_install_setup(&raw))
    {
        Ok(data) => success_envelope(command, data),
        Err(error) => operation_error_envelope(command, error),
    };
    java_string_or_fallback(&mut env, response)
}

#[no_mangle]
pub extern "C" fn Java_net_xzos_upgradeall_getter_NativeLib_previewInstalledFdroidAutogen<
    'local,
>(
    mut env: JNIEnv<'local>,
    _: JObject<'local>,
    context: JObject<'local>,
    request_json: JString<'local>,
) -> JString<'local> {
    let command = "autogen installed fdroid preview";
    let response = match jstring_to_string(&mut env, &request_json)
        .and_then(|raw| preview_installed_fdroid_autogen(&mut env, &context, &raw))
    {
        Ok(data) => success_envelope(command, data),
        Err(error) => operation_error_envelope(command, error),
    };
    java_string_or_fallback(&mut env, response)
}

#[no_mangle]
pub extern "C" fn Java_net_xzos_upgradeall_getter_NativeLib_applyInstalledAutogen<'local>(
    mut env: JNIEnv<'local>,
    _: JObject<'local>,
    request_json: JString<'local>,
) -> JString<'local> {
    let command = "autogen installed apply";
    let response = match jstring_to_string(&mut env, &request_json)
        .and_then(|raw| apply_installed_autogen(&raw))
    {
        Ok(data) => success_envelope(command, data),
        Err(error) => operation_error_envelope(command, error),
    };
    java_string_or_fallback(&mut env, response)
}

#[no_mangle]
pub extern "C" fn Java_net_xzos_upgradeall_getter_NativeLib_applyInstalledFdroidAutogen<'local>(
    mut env: JNIEnv<'local>,
    _: JObject<'local>,
    request_json: JString<'local>,
) -> JString<'local> {
    let command = "autogen installed fdroid apply";
    let response = match jstring_to_string(&mut env, &request_json)
        .and_then(|raw| apply_fdroid_autogen(&raw))
    {
        Ok(data) => success_envelope(command, data),
        Err(error) => operation_error_envelope(command, error),
    };
    java_string_or_fallback(&mut env, response)
}

#[no_mangle]
pub extern "C" fn Java_net_xzos_upgradeall_getter_NativeLib_previewGithubAutogen<'local>(
    mut env: JNIEnv<'local>,
    _: JObject<'local>,
    context: JObject<'local>,
    request_json: JString<'local>,
) -> JString<'local> {
    let command = "autogen github preview";
    let response = match init_android_integrations(&mut env, &context)
        .map_err(BridgeOperationError::Initialize)
        .and_then(|()| jstring_to_string(&mut env, &request_json))
        .and_then(|raw| preview_github_autogen(&raw))
    {
        Ok(data) => success_envelope(command, data),
        Err(error) => operation_error_envelope(command, error),
    };
    java_string_or_fallback(&mut env, response)
}

#[no_mangle]
pub extern "C" fn Java_net_xzos_upgradeall_getter_NativeLib_applyGithubAutogen<'local>(
    mut env: JNIEnv<'local>,
    _: JObject<'local>,
    request_json: JString<'local>,
) -> JString<'local> {
    let command = "autogen github apply";
    let response = match jstring_to_string(&mut env, &request_json)
        .and_then(|raw| apply_github_autogen(&raw))
    {
        Ok(data) => success_envelope(command, data),
        Err(error) => operation_error_envelope(command, error),
    };
    java_string_or_fallback(&mut env, response)
}

#[no_mangle]
pub extern "C" fn Java_net_xzos_upgradeall_getter_NativeLib_previewFdroidAutogen<'local>(
    mut env: JNIEnv<'local>,
    _: JObject<'local>,
    request_json: JString<'local>,
) -> JString<'local> {
    let command = "autogen fdroid preview";
    let response = match jstring_to_string(&mut env, &request_json)
        .and_then(|raw| preview_fdroid_autogen(&raw))
    {
        Ok(data) => success_envelope(command, data),
        Err(error) => operation_error_envelope(command, error),
    };
    java_string_or_fallback(&mut env, response)
}

#[no_mangle]
pub extern "C" fn Java_net_xzos_upgradeall_getter_NativeLib_applyFdroidAutogen<'local>(
    mut env: JNIEnv<'local>,
    _: JObject<'local>,
    request_json: JString<'local>,
) -> JString<'local> {
    let command = "autogen fdroid apply";
    let response = match jstring_to_string(&mut env, &request_json)
        .and_then(|raw| apply_fdroid_autogen(&raw))
    {
        Ok(data) => success_envelope(command, data),
        Err(error) => operation_error_envelope(command, error),
    };
    java_string_or_fallback(&mut env, response)
}

#[no_mangle]
pub extern "C" fn Java_net_xzos_upgradeall_getter_NativeLib_refreshDefaultFdroidCatalogCache<
    'local,
>(
    mut env: JNIEnv<'local>,
    _: JObject<'local>,
    context: JObject<'local>,
    request_json: JString<'local>,
) -> JString<'local> {
    let command = "fdroid catalog refresh";
    // The live catalog fetch verifies TLS with the Android platform verifier,
    // which must be initialized with a Context before the first HTTPS request.
    let response = match init_android_integrations(&mut env, &context)
        .map_err(BridgeOperationError::Initialize)
        .and_then(|()| jstring_to_string(&mut env, &request_json))
        .and_then(|raw| refresh_default_fdroid_catalog_cache(&raw))
    {
        Ok(data) => success_envelope(command, data),
        Err(error) => operation_error_envelope(command, error),
    };
    java_string_or_fallback(&mut env, response)
}

#[no_mangle]
pub extern "C" fn Java_net_xzos_upgradeall_getter_NativeLib_runtimeOperation<'local>(
    mut env: JNIEnv<'local>,
    _: JObject<'local>,
    request_json: JString<'local>,
) -> JString<'local> {
    let command = "runtime operation";
    let response = match jstring_to_string(&mut env, &request_json).and_then(runtime_operation) {
        Ok(data) => success_envelope(command, data),
        Err(error) => operation_error_envelope(command, error),
    };
    java_string_or_fallback(&mut env, response)
}

#[no_mangle]
pub extern "C" fn Java_net_xzos_upgradeall_getter_NativeLib_drainRuntimeNotifications<'local>(
    mut env: JNIEnv<'local>,
    _: JObject<'local>,
) -> JString<'local> {
    let command = "runtime notifications drain";
    let response = match drain_runtime_notifications() {
        Ok(data) => success_envelope(command, data),
        Err(error) => operation_error_envelope(command, error),
    };
    java_string_or_fallback(&mut env, response)
}

#[no_mangle]
pub extern "C" fn Java_net_xzos_upgradeall_getter_NativeLib_importLegacyRoomDatabase<'local>(
    mut env: JNIEnv<'local>,
    _: JObject<'local>,
    request_json: JString<'local>,
) -> JString<'local> {
    let command = "legacy import-room-db";
    let response = match jstring_to_string(&mut env, &request_json)
        .and_then(|raw| import_legacy_room_database(&raw))
    {
        Ok(data) => success_envelope(command, data),
        Err(error) => operation_error_envelope(command, error),
    };
    java_string_or_fallback(&mut env, response)
}

#[no_mangle]
pub extern "C" fn Java_net_xzos_upgradeall_getter_NativeLib_legacyReportList<'local>(
    mut env: JNIEnv<'local>,
    _: JObject<'local>,
    request_json: JString<'local>,
) -> JString<'local> {
    let command = "legacy report-list";
    let response =
        match jstring_to_string(&mut env, &request_json).and_then(|raw| legacy_report_list(&raw)) {
            Ok(data) => success_envelope(command, data),
            Err(error) => operation_error_envelope(command, error),
        };
    java_string_or_fallback(&mut env, response)
}

#[no_mangle]
pub extern "C" fn Java_net_xzos_upgradeall_getter_NativeLib_startup<'local>(
    mut env: JNIEnv<'local>,
    _: JObject<'local>,
    context: JObject<'local>,
    request_json: JString<'local>,
) -> JString<'local> {
    let command = "startup";
    let response = match init_android_integrations(&mut env, &context)
        .map_err(BridgeOperationError::Initialize)
        .and_then(|()| jstring_to_string(&mut env, &request_json))
        .and_then(startup_operation)
    {
        Ok(data) => success_envelope(command, data),
        Err(error) => operation_error_envelope(command, error),
    };
    java_string_or_fallback(&mut env, response)
}

#[no_mangle]
pub extern "C" fn Java_net_xzos_upgradeall_getter_NativeLib_prepareInstall<'local>(
    mut env: JNIEnv<'local>,
    _: JObject<'local>,
    request_json: JString<'local>,
) -> JString<'local> {
    let command = "prepare install";
    let response = match jstring_to_string(&mut env, &request_json).and_then(prepare_install) {
        Ok(data) => success_envelope(command, data),
        Err(error) => operation_error_envelope(command, error),
    };
    java_string_or_fallback(&mut env, response)
}

#[no_mangle]
pub extern "C" fn Java_net_xzos_upgradeall_getter_NativeLib_readOperation<'local>(
    mut env: JNIEnv<'local>,
    _: JObject<'local>,
    request_json: JString<'local>,
) -> JString<'local> {
    let command = "read operation";
    let response = match jstring_to_string(&mut env, &request_json).and_then(read_operation) {
        Ok(data) => success_envelope(command, data),
        Err(error) => operation_error_envelope(command, error),
    };
    java_string_or_fallback(&mut env, response)
}

#[no_mangle]
pub extern "C" fn Java_net_xzos_upgradeall_getter_NativeLib_jsonRpc<'local>(
    mut env: JNIEnv<'local>,
    _: JObject<'local>,
    data_dir: JString<'local>,
    request: JString<'local>,
) -> JString<'local> {
    let response = match (
        jstring_to_string(&mut env, &data_dir),
        jstring_to_string(&mut env, &request),
    ) {
        (Ok(data_dir), Ok(request)) => json_rpc(&data_dir, &request),
        (Err(error), _) | (_, Err(error)) => {
            json_rpc_error_envelope(-32603, &format!("JNI string conversion failed: {error}"))
        }
    };
    java_string_or_fallback(&mut env, response)
}

fn preview_fresh_install_setup(
    env: &mut JNIEnv<'_>,
    context: &JObject<'_>,
    request_json: &str,
) -> Result<Value, BridgeOperationError> {
    init_android_integrations(env, context).map_err(BridgeOperationError::Initialize)?;
    let request: PreviewFreshInstallSetupRequest = serde_json::from_str(request_json)
        .map_err(|source| BridgeOperationError::InvalidRequest(source.to_string()))?;
    let main_db = open_main_db(&request.data_dir)?;
    let cache_db = open_cache_db(&request.data_dir)?;
    let scan = scan_installed_inventory(request.scan_options)?;
    let inventory = serde_json::to_value(&scan.inventory)
        .and_then(serde_json::from_value)
        .map_err(|source| BridgeOperationError::PlatformMalformed(source.to_string()))?;
    let mut value = serde_json::to_value(onboarding::preview_setup(
        &request.data_dir,
        &main_db,
        &cache_db,
        inventory,
    )?)
    .map_err(|source| BridgeOperationError::InvalidRequest(source.to_string()))?;
    value["platform"] = json!({
        "inventory_scan": { "stats": scan.stats, "diagnostics": scan.diagnostics }
    });
    Ok(value)
}

fn apply_fresh_install_setup(request_json: &str) -> Result<Value, BridgeOperationError> {
    let request: ApplyFreshInstallSetupRequest = serde_json::from_str(request_json)
        .map_err(|source| BridgeOperationError::InvalidRequest(source.to_string()))?;
    let acceptance = match (request.accept_all, request.accepted_package_ids) {
        (true, None) => SetupAcceptance::AcceptAll,
        (false, Some(ids)) => SetupAcceptance::Accept(
            ids.into_iter()
                .map(|id| {
                    id.parse().map_err(|source| {
                        BridgeOperationError::InvalidRequest(format!(
                            "invalid accepted package id: {source}"
                        ))
                    })
                })
                .collect::<Result<Vec<_>, _>>()?,
        ),
        _ => {
            return Err(BridgeOperationError::InvalidRequest(
                "exactly one of accept_all or accepted_package_ids is required".into(),
            ))
        }
    };
    let main_db = open_main_db(&request.data_dir)?;
    let preview = SetupPreview {
        format: "getter-setup-preview".into(),
        version: 1,
        preview_id: request.preview_id,
        candidates: Vec::new(),
        diagnostics: Vec::new(),
    };
    serde_json::to_value(onboarding::apply_setup_preview(
        &request.data_dir,
        &main_db,
        &preview,
        &acceptance,
    )?)
    .map_err(|source| BridgeOperationError::InvalidRequest(source.to_string()))
}

fn preview_installed_autogen(
    env: &mut JNIEnv<'_>,
    context: &JObject<'_>,
    request_json: &str,
) -> Result<Value, BridgeOperationError> {
    init_android_integrations(env, context).map_err(BridgeOperationError::Initialize)?;
    let request: PreviewInstalledAutogenRequest = serde_json::from_str(request_json)
        .map_err(|source| BridgeOperationError::InvalidRequest(source.to_string()))?;
    let db = open_main_db(&request.data_dir)?;
    let scan = scan_installed_inventory(request.scan_options)?;
    let inventory: getter::core::autogen::InstalledInventory =
        serde_json::to_value(&scan.inventory)
            .and_then(serde_json::from_value)
            .map_err(|source| BridgeOperationError::PlatformMalformed(source.to_string()))?;
    let plan = autogen::build_installed_autogen_plan(&request.data_dir, &db, &inventory)?;
    let mut preview = autogen::installed_preview_json(&request.data_dir, &plan)?;
    if let Some(object) = preview.as_object_mut() {
        object.insert(
            "scan".to_owned(),
            json!({
                "stats": scan.stats,
                "diagnostics": scan.diagnostics,
            }),
        );
    }
    Ok(preview)
}

fn preview_installed_fdroid_autogen(
    env: &mut JNIEnv<'_>,
    context: &JObject<'_>,
    request_json: &str,
) -> Result<Value, BridgeOperationError> {
    init_android_integrations(env, context).map_err(BridgeOperationError::Initialize)?;
    let request: PreviewInstalledAutogenRequest = serde_json::from_str(request_json)
        .map_err(|source| BridgeOperationError::InvalidRequest(source.to_string()))?;
    let scan = scan_installed_inventory(request.scan_options)?;
    preview_installed_fdroid_autogen_from_scan(&request.data_dir, scan)
}

fn preview_installed_fdroid_autogen_from_scan(
    data_dir: &Path,
    scan: upgradeall_platform_adapter::InstalledInventoryScanResult,
) -> Result<Value, BridgeOperationError> {
    let db = open_main_db(data_dir)?;
    let cache_db = open_cache_db(data_dir)?;
    fdroid_catalog::read_or_refresh_fdroid_catalog(
        &cache_db,
        FdroidEndpointConfig::default(),
        ProviderCacheMode::UseCached,
        || Err("F-Droid catalog cache is empty; refresh provider cache before installed F-Droid autogen preview".to_owned()),
    )
    .map_err(|source| BridgeOperationError::Autogen(source.to_string()))?;
    let inventory: getter::core::autogen::InstalledInventory =
        serde_json::to_value(&scan.inventory)
            .and_then(serde_json::from_value)
            .map_err(|source| BridgeOperationError::PlatformMalformed(source.to_string()))?;
    let payload = json!({ "installed_inventory": inventory });
    let mut preview = fdroid_autogen::preview_fdroid_packages_json(
        data_dir,
        &db,
        &cache_db,
        &payload.to_string(),
    )?;
    if let Some(object) = preview.as_object_mut() {
        object.insert(
            "scan".to_owned(),
            json!({
                "stats": scan.stats,
                "diagnostics": scan.diagnostics,
            }),
        );
    }
    Ok(preview)
}

fn apply_installed_autogen(request_json: &str) -> Result<Value, BridgeOperationError> {
    let request: ApplyInstalledAutogenRequest = serde_json::from_str(request_json)
        .map_err(|source| BridgeOperationError::InvalidRequest(source.to_string()))?;
    let db = open_main_db(&request.data_dir)?;
    let preview = autogen::unwrap_preview_payload(request.preview, "installed.preview")?;
    let acceptance = request.acceptance.into_autogen_acceptance()?;
    Ok(autogen::apply_installed_preview(
        &request.data_dir,
        &db,
        &preview,
        &acceptance,
    )?)
}

fn preview_fdroid_autogen(request_json: &str) -> Result<Value, BridgeOperationError> {
    let request: PreviewFdroidAutogenRequest = serde_json::from_str(request_json)
        .map_err(|source| BridgeOperationError::InvalidRequest(source.to_string()))?;
    let db = open_main_db(&request.data_dir)?;
    let cache_db = open_cache_db(&request.data_dir)?;
    let payload = if request.payload.is_null() {
        "{}".to_owned()
    } else {
        request.payload.to_string()
    };
    Ok(fdroid_autogen::preview_fdroid_packages_json(
        &request.data_dir,
        &db,
        &cache_db,
        &payload,
    )?)
}

fn apply_fdroid_autogen(request_json: &str) -> Result<Value, BridgeOperationError> {
    let request: ApplyFdroidAutogenRequest = serde_json::from_str(request_json)
        .map_err(|source| BridgeOperationError::InvalidRequest(source.to_string()))?;
    let db = open_main_db(&request.data_dir)?;
    let preview = autogen::unwrap_preview_payload(request.preview, "fdroid.autogen.preview")?;
    let acceptance = request.acceptance.into_autogen_acceptance()?;
    Ok(fdroid_autogen::apply_fdroid_preview_json(
        &request.data_dir,
        &db,
        &preview,
        &acceptance,
    )?)
}

fn preview_github_autogen(request_json: &str) -> Result<Value, BridgeOperationError> {
    let request: PreviewGithubAutogenRequest = serde_json::from_str(request_json)
        .map_err(|source| BridgeOperationError::InvalidRequest(source.to_string()))?;
    let db = open_main_db(&request.data_dir)?;
    let cache_db = open_cache_db(&request.data_dir)?;
    let payload = json!({
        "owner": request.owner,
        "repo": request.repo,
        "android_package": request.android_package,
        "display_name": request.display_name,
    });
    Ok(github_autogen::preview_github_android_package_json(
        &request.data_dir,
        &db,
        &cache_db,
        &payload.to_string(),
    )?)
}

fn apply_github_autogen(request_json: &str) -> Result<Value, BridgeOperationError> {
    let request: ApplyGithubAutogenRequest = serde_json::from_str(request_json)
        .map_err(|source| BridgeOperationError::InvalidRequest(source.to_string()))?;
    let db = open_main_db(&request.data_dir)?;
    let preview = autogen::unwrap_preview_payload(request.preview, "github.autogen.preview")?;
    let acceptance = request.acceptance.into_autogen_acceptance()?;
    Ok(github_autogen::apply_github_preview_json(
        &request.data_dir,
        &db,
        &preview,
        &acceptance,
    )?)
}

fn refresh_default_fdroid_catalog_cache(request_json: &str) -> Result<Value, BridgeOperationError> {
    let request: RefreshDefaultFdroidCatalogCacheRequest = serde_json::from_str(request_json)
        .map_err(|source| BridgeOperationError::InvalidRequest(source.to_string()))?;
    refresh_default_fdroid_catalog_cache_with_transport(
        &request.data_dir,
        &onboarding::UreqFdroidCatalogTransport,
    )
}

/// Refreshes the default official F-Droid catalog cache from the live,
/// signature-verified index of the built-in endpoint, using getter's shared
/// catalog transport (getter TLS policy, environment proxy) after checking the
/// usual F-Droid source/network permission grants.
///
/// Unlike getter's provider cache fallback, a failed refresh is reported as an
/// error instead of a successful `stale` result; the previously cached catalog
/// is left untouched either way.
fn refresh_default_fdroid_catalog_cache_with_transport(
    data_dir: &Path,
    transport: &dyn onboarding::FdroidCatalogTransport,
) -> Result<Value, BridgeOperationError> {
    let endpoint = FdroidEndpointConfig::default();
    let known = fdroid_catalog::known_fdroid_endpoint_for_config(&endpoint).ok_or_else(|| {
        BridgeOperationError::ProviderCatalog(
            "default F-Droid endpoint is not a built-in signed endpoint".to_owned(),
        )
    })?;
    let permission_ids = getter::operations::permissions::fdroid_permission_ids(
        known.endpoint_id,
        known.endpoint_url,
    );
    getter::operations::permissions::require_ids(data_dir, &permission_ids)?;

    let cache_db = open_cache_db(data_dir)?;
    let had_cached_catalog = cache_db
        .provider_response(&endpoint.cache_key())
        .map_err(|source| BridgeOperationError::ProviderCatalog(source.to_string()))?
        .is_some();
    let catalog = fdroid_catalog::read_or_refresh_fdroid_catalog(
        &cache_db,
        endpoint,
        ProviderCacheMode::ForceRefresh,
        || transport.fetch_known_endpoint_index_xml(known),
    )
    .map_err(|source| BridgeOperationError::ProviderCatalog(source.to_string()))?;
    if catalog.source == ProviderCacheSource::Stale {
        let reason = catalog
            .diagnostics
            .iter()
            .find(|diagnostic| {
                diagnostic.code != getter::operations::provider_cache::USED_STALE_CACHE
            })
            .map(|diagnostic| diagnostic.message.clone())
            .unwrap_or_else(|| "live F-Droid catalog refresh failed".to_owned());
        let kept = if had_cached_catalog {
            "; the previously cached F-Droid catalog was kept"
        } else {
            ""
        };
        return Err(BridgeOperationError::ProviderCatalog(format!(
            "{reason}{kept}"
        )));
    }
    let release_count: usize = catalog
        .catalog
        .apps
        .iter()
        .map(|app| app.packages.len())
        .sum();

    Ok(json!({
        "operation": "fdroid.catalog.refresh",
        "provider": "fdroid",
        "endpoint_id": catalog.endpoint.endpoint_id,
        "endpoint_url": catalog.endpoint.endpoint_url,
        "cache_key": catalog.cache_key,
        "source": provider_cache_source_json(catalog.source),
        "app_count": catalog.catalog.apps.len(),
        "release_count": release_count,
        "source_response_sha512": catalog.source_response_sha512,
        "provenance_schema_version": catalog.provenance_schema_version,
        "diagnostics": catalog.diagnostics.iter().map(|diagnostic| {
            json!({
                "code": diagnostic.code,
                "message": diagnostic.message,
                "cache_key": diagnostic.cache_key,
                "provider": diagnostic.provider,
                "stale_fetched_at_unix": diagnostic.stale_fetched_at_unix,
            })
        }).collect::<Vec<_>>(),
    }))
}

fn provider_cache_source_json(source: ProviderCacheSource) -> &'static str {
    match source {
        ProviderCacheSource::Cache => "cache",
        ProviderCacheSource::Refreshed => "refreshed",
        ProviderCacheSource::Stale => "stale",
    }
}

fn import_legacy_room_database(request_json: &str) -> Result<Value, BridgeOperationError> {
    let request: ImportLegacyRoomDatabaseRequest = serde_json::from_str(request_json)
        .map_err(|source| BridgeOperationError::InvalidRequest(source.to_string()))?;
    legacy_room::import_room_db_json(&request.data_dir, &request.database_path)
        .map_err(BridgeOperationError::from)
}

fn legacy_report_list(request_json: &str) -> Result<Value, BridgeOperationError> {
    let request: LegacyReportListRequest = serde_json::from_str(request_json)
        .map_err(|source| BridgeOperationError::InvalidRequest(source.to_string()))?;
    legacy_room::report_list_json(&request.data_dir).map_err(BridgeOperationError::from)
}

fn init_getter_runtime() -> &'static Mutex<getter::core::runtime::GetterRuntime> {
    GETTER_RUNTIME.get_or_init(|| {
        let mut runtime = getter::core::runtime::GetterRuntime::new();
        runtime.set_notification_sink(|notification| {
            enqueue_runtime_notification(notification);
        });
        Mutex::new(runtime)
    })
}

fn runtime_notification_queue() -> &'static Mutex<VecDeque<Value>> {
    RUNTIME_NOTIFICATIONS.get_or_init(|| Mutex::new(VecDeque::new()))
}

fn enqueue_runtime_notification(notification: getter::core::runtime::RuntimeNotification) {
    let Ok(value) = serde_json::to_value(notification) else {
        return;
    };
    let Ok(mut queue) = runtime_notification_queue().lock() else {
        return;
    };
    if queue.len() >= MAX_RUNTIME_NOTIFICATION_QUEUE {
        queue.pop_front();
    }
    queue.push_back(value);
}

fn drain_runtime_notifications() -> Result<Value, BridgeOperationError> {
    let mut queue = runtime_notification_queue()
        .lock()
        .map_err(|_| BridgeOperationError::RuntimeNotificationQueuePoisoned)?;
    let notifications: Vec<Value> = queue.drain(..).collect();
    Ok(json!({ "notifications": notifications }))
}

fn startup_operation(request_json: String) -> Result<Value, BridgeOperationError> {
    startup_operation_with_scanner(&request_json, scan_installed_inventory)
}

fn startup_operation_with_scanner<F>(
    request_json: &str,
    scanner: F,
) -> Result<Value, BridgeOperationError>
where
    F: FnOnce(
        InstalledInventoryScanOptions,
    ) -> Result<
        upgradeall_platform_adapter::InstalledInventoryScanResult,
        BridgeOperationError,
    >,
{
    let request: StartupRequest = serde_json::from_str(request_json)
        .map_err(|source| BridgeOperationError::InvalidRequest(source.to_string()))?;
    ensure_host_secret_store_registered(&request.data_dir);
    let scan = scanner(request.scan_options)?;
    let inventory = serde_json::to_value(&scan.inventory)
        .and_then(serde_json::from_value)
        .map_err(|source| BridgeOperationError::PlatformMalformed(source.to_string()))?;
    let mut snapshot = startup_operations::startup(&request.data_dir, inventory)?;
    snapshot
        .diagnostics
        .extend(scan.diagnostics.into_iter().map(|diagnostic| {
            startup_operations::StartupDiagnostic {
                code: diagnostic.code,
                message: diagnostic.message,
                details: None,
                severity: None,
            }
        }));
    let mut value = serde_json::to_value(snapshot)
        .map_err(|source| BridgeOperationError::InvalidRequest(source.to_string()))?;
    value["platform"] = json!({
        "inventory_scan": {
            "stats": scan.stats,
        }
    });
    Ok(value)
}

fn prepare_install(request_json: String) -> Result<Value, BridgeOperationError> {
    let request: PrepareInstallRequest = serde_json::from_str(&request_json)
        .map_err(|source| BridgeOperationError::InvalidRequest(source.to_string()))?;
    ensure_host_secret_store_registered(&request.data_dir);
    let handoff =
        getter::operations::app::prepare_platform_install(&request.data_dir, &request.package_id)
            .map_err(BridgeOperationError::App)?;
    serde_json::to_value(handoff)
        .map_err(|source| BridgeOperationError::InvalidRequest(source.to_string()))
}

/// Lists every package directory (`metadata.jsonc`) in each configured
/// repository, using getter's own `RepositoryPackageDirectoryLayout` loader.
///
/// Repository roots follow getter: the `location` from `repos.conf` (relative
/// locations resolve against `data_dir`), otherwise `{data_dir}/repo/<alias>`.
/// When the checkout keeps its Lua packages under a `packages/` tree (the
/// official `UpgradeAll-rules` `lua-packages-v1` layout) and the checkout root
/// itself holds no package directories, `packages/` is used as the package root.
fn repository_package_list_json(data_dir: &Path) -> Result<Value, ReadModelOperationError> {
    use getter::core::repository::{RepositoryPackageDirectoryLayout, REPOSITORY_ROOT_DIR};

    let repos = read_model::repository_list_json(data_dir)?;
    let mut repositories = Vec::new();
    let mut packages = Vec::new();
    for repo in repos["repositories"].as_array().into_iter().flatten() {
        let Some(id) = repo["id"].as_str() else {
            continue;
        };
        let configured = repo["path"].as_str().filter(|p| !p.trim().is_empty());
        let root = match configured {
            Some(path) if Path::new(path).is_absolute() => PathBuf::from(path),
            Some(path) => data_dir.join(path),
            None => data_dir.join(REPOSITORY_ROOT_DIR).join(id),
        };
        let synced = root.is_dir();
        let mut count = 0usize;
        let mut package_root = root.clone();
        if synced {
            let mut layout = RepositoryPackageDirectoryLayout::load(&root)
                .map_err(|e| ReadModelOperationError::Repository(e))?;
            let nested = root.join("packages");
            if layout.packages.is_empty() && nested.is_dir() {
                layout = RepositoryPackageDirectoryLayout::load(&nested)
                    .map_err(|e| ReadModelOperationError::Repository(e))?;
                package_root = nested;
            }
            for package in &layout.packages {
                let metadata = layout.package_metadata(package).ok();
                let display_name = metadata
                    .as_ref()
                    .map(|m| m.display_name_for(&package.id))
                    .unwrap_or_else(|| package.id.to_string());
                let package_type = metadata.as_ref().map(|m| match &m.package {
                    getter::core::repository::PackageTypeMetadata::AndroidApp { .. } => {
                        "android:app"
                    }
                    getter::core::repository::PackageTypeMetadata::MagiskModule { .. } => {
                        "magisk:module"
                    }
                    getter::core::repository::PackageTypeMetadata::Generic { .. } => "generic",
                });
                packages.push(json!({
                    "repository_id": id,
                    "package_id": package.id.to_string(),
                    "display_name": display_name,
                    "type": package_type,
                }));
                count += 1;
            }
        }
        repositories.push(json!({
            "id": id,
            "priority": repo["priority"],
            "path": root.to_string_lossy(),
            "package_root": package_root.to_string_lossy(),
            "synced": synced,
            "package_count": count,
        }));
    }
    Ok(json!({ "repositories": repositories, "packages": packages }))
}

fn read_operation(request_json: String) -> Result<Value, BridgeOperationError> {
    let request: ReadOperationRequest = serde_json::from_str(&request_json)
        .map_err(|source| BridgeOperationError::InvalidRequest(source.to_string()))?;
    let payload = if request.payload.is_null() {
        "{}".to_owned()
    } else {
        request.payload.to_string()
    };
    match request.operation.as_str() {
        "repository_list" => read_model::repository_list_json(&request.data_dir),
        "tracked_package_list" => read_model::tracked_package_list_json(&request.data_dir),
        "package_eval" => read_model::package_eval_json(&request.data_dir, &payload),
        "repository_package_list" => repository_package_list_json(&request.data_dir),
        other => Err(ReadModelOperationError::InvalidRequest(format!(
            "unsupported read operation '{other}'"
        ))),
    }
    .map_err(BridgeOperationError::ReadModel)
}

fn runtime_operation(request_json: String) -> Result<Value, BridgeOperationError> {
    let runtime = init_getter_runtime();
    let mut runtime = runtime
        .lock()
        .map_err(|_| BridgeOperationError::RuntimePoisoned)?;
    runtime_operation_with_runtime(&mut runtime, &request_json)
}

fn runtime_operation_with_runtime(
    runtime: &mut getter::core::runtime::GetterRuntime,
    request_json: &str,
) -> Result<Value, BridgeOperationError> {
    let request: RuntimeOperationRequest = serde_json::from_str(request_json)
        .map_err(|source| BridgeOperationError::InvalidRequest(source.to_string()))?;
    let payload = if request.payload.is_null() {
        "{}".to_owned()
    } else {
        request.payload.to_string()
    };
    match request.operation.as_str() {
        "task_prepare_install" => {
            let data_dir = request.data_dir.as_ref().ok_or_else(|| {
                BridgeOperationError::InvalidRequest(
                    "data_dir is required for task install preparation".to_owned(),
                )
            })?;
            return task_prepare_install(runtime, data_dir, &payload);
        }
        "task_install_result" => return task_install_result_json(runtime, &payload),
        "update_check_offline_issue_action" => {
            runtime_operations::issue_action_from_offline_update_check_json(runtime, &payload)
        }
        "update_check_package_issue_action" => {
            let data_dir = request.data_dir.as_ref().ok_or_else(|| {
                BridgeOperationError::InvalidRequest(
                    "data_dir is required for package update checks".to_owned(),
                )
            })?;
            ensure_host_secret_store_registered(data_dir);
            let db = open_main_db(data_dir)?;
            runtime_operations::issue_action_from_registered_package_json(
                runtime, data_dir, &db, &payload,
            )
        }
        "task_submit" => {
            if let Some(data_dir) = request.data_dir.as_ref() {
                ensure_host_secret_store_registered(data_dir);
                runtime_operations::submit_action_and_download_json(runtime, data_dir, &payload)
            } else {
                runtime_operations::submit_action_json(runtime, &payload)
            }
        }
        "task_get" => runtime_operations::task_get_json(runtime, &payload),
        "task_list" => runtime_operations::task_list_json(runtime, &payload),
        "task_start" => runtime_operations::task_start_json(runtime, &payload),
        "task_download_progress" => {
            runtime_operations::task_download_progress_json(runtime, &payload)
        }
        "task_complete_download" => {
            runtime_operations::task_complete_download_json(runtime, &payload)
        }
        "task_pause" => runtime_operations::task_pause_json(runtime, &payload),
        "task_resume" => runtime_operations::task_resume_json(runtime, &payload),
        "task_user_result" => runtime_operations::task_user_result_json(runtime, &payload),
        "task_cancel" => runtime_operations::task_cancel_json(runtime, &payload),
        "task_retry" => {
            if let Some(data_dir) = request.data_dir.as_ref() {
                ensure_host_secret_store_registered(data_dir);
                runtime_operations::task_retry_download_json(runtime, data_dir, &payload)
            } else {
                runtime_operations::task_retry_json(runtime, &payload)
            }
        }
        "task_remove" => runtime_operations::task_remove_json(runtime, &payload),
        "task_clean" => runtime_operations::task_clean_json(runtime, &payload),
        other => Err(runtime_operations::RuntimeOperationError::InvalidRequest(
            format!("unsupported runtime operation '{other}'"),
        )),
    }
    .map_err(BridgeOperationError::Runtime)
}

#[derive(Debug, Deserialize)]
struct TaskPrepareInstallPayload {
    task_id: String,
    #[serde(default)]
    confirm_unverified_non_https: bool,
}

/// Returns the verified platform install handoff (Android APK or Magisk module)
/// for a runtime task that is waiting at the install handoff step.
fn task_prepare_install(
    runtime: &getter::core::runtime::GetterRuntime,
    data_dir: &Path,
    payload: &str,
) -> Result<Value, BridgeOperationError> {
    let request: TaskPrepareInstallPayload = serde_json::from_str(payload)
        .map_err(|source| BridgeOperationError::InvalidRequest(source.to_string()))?;
    if request.task_id.trim().is_empty() {
        return Err(BridgeOperationError::InvalidRequest(
            "task_id is required".to_owned(),
        ));
    }
    let handoff = getter::operations::app::prepare_platform_install_for_task_with_options(
        runtime,
        data_dir,
        &request.task_id,
        getter::operations::app::TaskInstallPrepareOptions {
            confirm_unverified_non_https: request.confirm_unverified_non_https,
        },
    )
    .map_err(BridgeOperationError::App)?;
    serde_json::to_value(handoff)
        .map_err(|source| BridgeOperationError::InvalidRequest(source.to_string()))
}

#[derive(Debug, Deserialize)]
struct TaskInstallResultPayload {
    task_id: String,
    status: String,
    #[serde(default)]
    message: Option<String>,
}

/// Records the platform install outcome for a task waiting at the install
/// handoff: `succeeded` completes the task, `failed` / `canceled` mark it
/// failed with the platform message so it can be retried.
fn task_install_result_json(
    runtime: &mut getter::core::runtime::GetterRuntime,
    payload: &str,
) -> Result<Value, BridgeOperationError> {
    let request: TaskInstallResultPayload = serde_json::from_str(payload)
        .map_err(|source| BridgeOperationError::InvalidRequest(source.to_string()))?;
    let (result, default_reason) = match request.status.as_str() {
        "succeeded" | "success" => (getter::core::runtime::UserResult::Accepted, None),
        "canceled" | "cancelled" | "aborted" => (
            getter::core::runtime::UserResult::Rejected,
            Some("Install was cancelled"),
        ),
        "failed" | "failure" => (
            getter::core::runtime::UserResult::Rejected,
            Some("Install failed"),
        ),
        other => {
            return Err(BridgeOperationError::InvalidRequest(format!(
                "unsupported install result status '{other}'"
            )))
        }
    };
    let reason = request
        .message
        .as_deref()
        .filter(|message| !message.trim().is_empty())
        .or(default_reason);
    let user_payload = json!({
        "task_id": request.task_id,
        "result": match result {
            getter::core::runtime::UserResult::Accepted => "accepted",
            getter::core::runtime::UserResult::Rejected => "rejected",
        },
        "reason": reason,
    })
    .to_string();
    runtime_operations::task_user_result_json(runtime, &user_payload)
        .map_err(BridgeOperationError::Runtime)
}

impl ApplyAutogenAcceptance {
    fn into_autogen_acceptance(self) -> Result<AutogenAcceptance, BridgeOperationError> {
        match self.mode.as_deref().unwrap_or("all") {
            "all" => Ok(AutogenAcceptance::AcceptAll),
            "packages" => Ok(AutogenAcceptance::Accept(self.package_ids)),
            other => Err(BridgeOperationError::InvalidRequest(format!(
                "unsupported autogen acceptance mode '{other}'"
            ))),
        }
    }
}

fn json_rpc(data_dir: &str, request: &str) -> String {
    let trimmed = data_dir.trim();
    if trimmed.is_empty() {
        return json_rpc_error_envelope(-32602, "data_dir is required");
    }
    let data_dir_path = Path::new(trimmed);
    let result = std::panic::catch_unwind(std::panic::AssertUnwindSafe(|| {
        ensure_host_secret_store_registered(data_dir_path);
        let is_provider_setup = serde_json::from_str::<Value>(request)
            .ok()
            .and_then(|value| {
                value
                    .get("method")
                    .and_then(Value::as_str)
                    .map(str::to_owned)
            })
            .is_some_and(|method| method.starts_with("provider.setup."));
        if is_provider_setup {
            let host = provider_setup_host_for_data_dir(data_dir_path);
            provider_setup_rpc::handle_json_rpc_with_host(&host, request)
        } else if let Some(response) =
            getter::rpc::handle_server_control_json_rpc(data_dir_path, request)
        {
            response
        } else {
            getter::operations::handle_json_rpc_at(data_dir_path, request)
        }
    }));
    match result {
        Ok(response) => response,
        Err(_) => json_rpc_error_envelope(-32603, "getter JSON-RPC panicked"),
    }
}

fn json_rpc_error_envelope(code: i64, message: &str) -> String {
    json!({
        "jsonrpc": "2.0",
        "id": Value::Null,
        "error": {
            "code": code,
            "message": message,
        },
    })
    .to_string()
}

// Compatibility handle only: getter 61f77a2 stores authoritative state in
// Portage-style text files, while a few getter::operations entrypoints still
// accept an unused &MainDb parameter.
fn open_main_db(data_dir: &Path) -> Result<getter::storage::MainDb, BridgeOperationError> {
    std::fs::create_dir_all(data_dir)
        .map_err(|source| BridgeOperationError::Storage(source.to_string()))?;
    getter::storage::CacheDb::open(data_dir.join(CACHE_DB_FILE))?;
    Ok(getter::storage::MainDb::open(data_dir.join(MAIN_DB_FILE))?)
}

fn open_cache_db(data_dir: &Path) -> Result<getter::storage::CacheDb, BridgeOperationError> {
    std::fs::create_dir_all(data_dir)
        .map_err(|source| BridgeOperationError::Storage(source.to_string()))?;
    Ok(getter::storage::CacheDb::open(
        data_dir.join(CACHE_DB_FILE),
    )?)
}

fn scan_installed_inventory(
    options: InstalledInventoryScanOptions,
) -> Result<upgradeall_platform_adapter::InstalledInventoryScanResult, BridgeOperationError> {
    #[cfg(target_os = "android")]
    {
        let include_magisk = options.include_magisk_modules;
        let mut result = upgradeall_platform_adapter::android::AndroidPlatformAdapter
            .scan_installed_inventory(options)
            .map_err(BridgeOperationError::Platform)?;
        if include_magisk {
            match upgradeall_platform_adapter::android::root_modules_list() {
                Ok(list) if list.status == "ok" => {
                    let added = list.modules.len() as u32;
                    for module in list.modules {
                        result.inventory.items.push(
                            upgradeall_platform_adapter::InstalledInventoryItem::MagiskModule {
                                module_id: module.module_id,
                                name: module.name,
                                version_name: module.version_name,
                                version_code: module.version_code,
                            },
                        );
                    }
                    result.stats.total_seen += added;
                    result.stats.returned += added;
                }
                Ok(list) => {
                    result
                        .diagnostics
                        .push(upgradeall_platform_adapter::PlatformDiagnostic {
                            code: "magisk.root_unavailable".to_owned(),
                            message: list
                                .error
                                .unwrap_or_else(|| "Root module scan unavailable".to_owned()),
                            detail: Some(list.status),
                        });
                }
                Err(error) => {
                    result
                        .diagnostics
                        .push(upgradeall_platform_adapter::PlatformDiagnostic {
                            code: "magisk.root_scan_failed".to_owned(),
                            message: error.to_string(),
                            detail: None,
                        });
                }
            }
        }
        Ok(result)
    }
    #[cfg(not(target_os = "android"))]
    {
        let _ = options;
        Err(BridgeOperationError::Platform(
            upgradeall_platform_adapter::PlatformAdapterError::Unsupported {
                capability: "installed_inventory.android",
            },
        ))
    }
}

static SETUP_HOSTS_BY_DATA_DIR: OnceLock<RwLock<BTreeMap<PathBuf, Arc<ProviderSetupHost>>>> =
    OnceLock::new();

fn normalized_data_dir_key(data_dir: &Path) -> PathBuf {
    let absolute = std::path::absolute(data_dir).unwrap_or_else(|_| data_dir.to_path_buf());
    let mut normalized = PathBuf::new();
    for component in absolute.components() {
        match component {
            std::path::Component::CurDir => {}
            std::path::Component::ParentDir => {
                normalized.pop();
            }
            other => normalized.push(other.as_os_str()),
        }
    }
    normalized
}

#[cfg(target_os = "android")]
#[derive(Debug, Default)]
struct AndroidSecretStore;

#[cfg(target_os = "android")]
impl SecretStore for AndroidSecretStore {
    fn has(&self, secret_ref: &str) -> Result<bool, SecretStoreError> {
        upgradeall_platform_adapter::android::secret_store_has(secret_ref)
            .map_err(map_secret_bridge_error(secret_ref))
    }

    fn put(&self, secret_ref: &str, value: &str) -> Result<(), SecretStoreError> {
        upgradeall_platform_adapter::android::secret_store_put(secret_ref, value)
            .map_err(map_secret_bridge_error(secret_ref))
    }

    fn delete(&self, secret_ref: &str) -> Result<bool, SecretStoreError> {
        upgradeall_platform_adapter::android::secret_store_delete(secret_ref)
            .map_err(map_secret_bridge_error(secret_ref))
    }

    fn get_for_host(&self, secret_ref: &str) -> Result<Option<String>, SecretStoreError> {
        upgradeall_platform_adapter::android::secret_store_get_for_host(secret_ref)
            .map_err(map_secret_bridge_error(secret_ref))
    }
}

#[cfg(target_os = "android")]
fn map_secret_bridge_error(
    secret_ref: &str,
) -> impl FnOnce(upgradeall_platform_adapter::SecretBridgeError) -> SecretStoreError + '_ {
    move |error| match error {
        upgradeall_platform_adapter::SecretBridgeError::InvalidRef => {
            SecretStoreError::InvalidRef(secret_ref.to_owned(), "invalid format")
        }
        upgradeall_platform_adapter::SecretBridgeError::Unavailable(message) => {
            SecretStoreError::Unavailable(message)
        }
    }
}

#[cfg(target_os = "android")]
#[derive(Debug, Default)]
struct AndroidGooglePlayBridge;

#[cfg(target_os = "android")]
impl GooglePlayBridgeTransport for AndroidGooglePlayBridge {
    fn fetch_release(
        &self,
        request: &GooglePlayBridgeRequest,
    ) -> Result<GooglePlayBridgeResponse, GooglePlayBridgeError> {
        let request_json = serde_json::to_string(request)
            .map_err(|error| GooglePlayBridgeError::new(format!("encode request: {error}")))?;
        let response_json =
            upgradeall_platform_adapter::android::google_play_fetch_release(&request_json)
                .map_err(|error| GooglePlayBridgeError::new(error.to_string()))?;
        parse_google_play_bridge_response(&response_json)
    }
}

#[cfg(any(target_os = "android", test))]
fn parse_google_play_bridge_response(
    response_json: &str,
) -> Result<GooglePlayBridgeResponse, GooglePlayBridgeError> {
    serde_json::from_str(response_json)
        .map_err(|error| GooglePlayBridgeError::new(format!("decode response: {error}")))
}

#[cfg(target_os = "android")]
#[derive(Debug, Default)]
struct AndroidHostCapabilities;

#[cfg(target_os = "android")]
impl HostCapabilityProvider for AndroidHostCapabilities {
    fn has_capability(&self, capability_id: &str) -> bool {
        match capability_id {
            "play.anonymous_checkin" => {
                upgradeall_platform_adapter::android::google_play_is_available()
            }
            "play.webview_login" => true,
            "root.detect_module_manager" => true,