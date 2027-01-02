extern crate jni;

#[cfg(any(target_os = "linux", target_os = "windows", target_os = "macos"))]
mod desktop;
#[cfg(target_os = "android")]
pub mod peer;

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
use getter::rpc::pairing::{LocalHost, PairingReply};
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
static PEER_HOST: Mutex<PeerHost> = Mutex::new(PeerHost::Off);

enum PeerHost {
    Off,
    Running(Arc<LocalHost>),
    Stopping,
}

/// Process startup, outside Tokio. Activity and worker initialization never replace an owner.
#[cfg(any(not(target_os = "android"), test))]
pub fn initialize_bridge(peers: Option<LocalHost>) -> bool {
    install_host(peers)
}

fn install_host(peers: Option<LocalHost>) -> bool {
    init_getter_runtime();
    let Some(host) = peers else {
        return true;
    };
    if host.runtime().handle().runtime_flavor() != tokio::runtime::RuntimeFlavor::MultiThread {
        return false;
    }
    let Ok(mut slot) = PEER_HOST.lock() else {
        return false;
    };
    if !matches!(*slot, PeerHost::Off) {
        return false;
    }
    *slot = PeerHost::Running(Arc::new(host));
    true
}

/// Only the process owner stops peers. Do not hold the registry lock while joining tasks.
pub fn stop_peer_host() -> bool {
    if tokio::runtime::Handle::try_current().is_ok() {
        return false;
    }
    let host = {
        let mut slot = PEER_HOST.lock().unwrap_or_else(|e| e.into_inner());
        let PeerHost::Running(host) = &*slot else {
            return false;
        };
        let host = Arc::clone(host);
        *slot = PeerHost::Stopping;
        host
    };
    host.stop();
    drop(host);
    *PEER_HOST.lock().unwrap_or_else(|e| e.into_inner()) = PeerHost::Off;
    true
}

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
            install_host(None);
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
    let inventory: getter::core::autogen::InstalledInventory =
        serde_json::to_value(&scan.inventory)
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
    let inventory: getter::core::autogen::InstalledInventory =
        serde_json::to_value(&scan.inventory)
            .and_then(serde_json::from_value)
            .map_err(|source| BridgeOperationError::PlatformMalformed(source.to_string()))?;
    let has_items = !inventory.items.is_empty();
    let mut snapshot = startup_operations::startup(&request.data_dir, inventory)?;
    // Record in peer-only in-memory state (never writing installed-inventory.json) only for
    // completed non-degraded scans (either non-empty or empty with zero scan diagnostics).
    if has_items || scan.diagnostics.is_empty() {
        getter::rpc::pairing::record_local_startup_snapshot(snapshot.clone());
        if let Ok(guard) = PEER_HOST.lock() {
            if let PeerHost::Running(host) = &*guard {
                if host.data_dir() == request.data_dir {
                    host.publish_startup_snapshot(snapshot.clone());
                }
            }
        }
    }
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
    json_rpc_at(Path::new(trimmed), request)
}

fn json_rpc_at(data_dir_path: &Path, request: &str) -> String {
    let result = std::panic::catch_unwind(std::panic::AssertUnwindSafe(|| {
        let envelope = serde_json::from_str::<Value>(request).unwrap_or_default();
        let method = envelope["method"].as_str().unwrap_or_default();
        if method == "local.settings" {
            use getter::operations::local_settings;
            let host = PEER_HOST.lock().ok().and_then(|slot| match &*slot {
                PeerHost::Running(host) if host.data_dir() == data_dir_path => Some(host.clone()),
                _ => None,
            });
            let id = envelope.get("id").cloned().unwrap_or(Value::Null);
            let action = envelope
                .get("params")
                .and_then(|p| p.get("action"))
                .and_then(Value::as_str);
            if action == Some("peer_network_recovered") {
                let notified = host.as_ref().is_some_and(|h| h.notify_network_recovered());
                return json!({"jsonrpc":"2.0","id":id,"result":{"notified":notified}}).to_string();
            }
            if action == Some("peer_remote_permissions") {
                let Some(peer_id) = envelope
                    .get("params")
                    .and_then(|p| p.get("peer_id"))
                    .and_then(Value::as_str)
                    .filter(|s| {
                        let b = s.as_bytes();
                        b.len() == 36
                            && b.iter().enumerate().all(|(i, c)| match i {
                                8 | 13 | 18 | 23 => *c == b'-',
                                _ => c.is_ascii_hexdigit(),
                            })
                    })
                else {
                    return json!({"jsonrpc":"2.0","id":id,"error":{"code":-32602,"message":"valid peer_id is required"}}).to_string();
                };
                let peer_id = peer_id.to_ascii_lowercase();
                let snapshot = match host.as_ref() {
                    Some(host) => match host.remote_permissions_for_peer(&peer_id) {
                        Ok(snap) => snap,
                        Err(err) => {
                            return json!({"jsonrpc":"2.0","id":id,"error":{"code":-32603,"message":err.to_string()}}).to_string();
                        }
                    },
                    None => None,
                };
                return json!({"jsonrpc":"2.0","id":id,"result":{"peer_id":peer_id,"remote_permissions":snapshot}}).to_string();
            }
            if action == Some("peer_discovered_addresses") {
                let Some(peer_id) = envelope
                    .get("params")
                    .and_then(|p| p.get("peer_id"))
                    .and_then(Value::as_str)
                    .filter(|s| {
                        let b = s.as_bytes();
                        b.len() == 36
                            && b.iter().enumerate().all(|(i, c)| match i {
                                8 | 13 | 18 | 23 => *c == b'-',
                                _ => c.is_ascii_hexdigit(),
                            })
                    })
                else {
                    return json!({"jsonrpc":"2.0","id":id,"error":{"code":-32602,"message":"valid peer_id is required"}}).to_string();
                };
                let peer_id = peer_id.to_ascii_lowercase();
                let discovered = match host.as_ref() {
                    Some(host) => match host.discovered_addresses_for_peer(&peer_id) {
                        Ok(found) => found,
                        Err(err) => {
                            return json!({"jsonrpc":"2.0","id":id,"error":{"code":-32603,"message":err.to_string()}}).to_string();
                        }
                    },
                    None => None,
                };
                return json!({"jsonrpc":"2.0","id":id,"result":{"peer_id":peer_id,"discovered_addresses":discovered}}).to_string();
            }
            if action == Some("peer_inventory_capture") {
                let Some(host) = host.as_ref() else {
                    return json!({"jsonrpc":"2.0","id":id,"error":{"code":-32603,"message":"peer host not running"}}).to_string();
                };
                return match host.capture_inventory() {
                    Ok(published) => json!({
                        "jsonrpc":"2.0",
                        "id":id,
                        "result":{
                            "captured":true,
                            "root":published.root(),
                            "apps":published.apps().len()
                        }
                    })
                    .to_string(),
                    Err(err) => json!({"jsonrpc":"2.0","id":id,"error":{"code":-32603,"message":err.to_string()}}).to_string(),
                };
            }
            let Some(host) = host else {
                return local_settings::handle_json_rpc(data_dir_path, &envelope);
            };
            return local_settings::handle_json_rpc_with_pairing(
                data_dir_path,
                &envelope,
                |action| {
                    host.contact(data_dir_path, action)
                        .map(PairingReply::into_json)
                },
            );
        }
        ensure_host_secret_store_registered(data_dir_path);
        if method.starts_with("provider.setup.") {
            let host = provider_setup_host_for_data_dir(data_dir_path);
            provider_setup_rpc::handle_json_rpc_with_host(&host, request)
        } else if let Some(response) =
            getter::rpc::permissions::handle_server_control_json_rpc(data_dir_path, request)
        {
            response
        } else {
            let out = getter::operations::handle_json_rpc_at(data_dir_path, request);
            if let Some(cleared) = getter::rpc::pairing::device_inventory_set_outcome(request, &out)
            {
                getter::rpc::pairing::record_device_inventory_set(data_dir_path, cleared);
                if let Ok(guard) = PEER_HOST.lock() {
                    if let PeerHost::Running(host) = &*guard {
                        if host.data_dir() == data_dir_path {
                            host.record_device_inventory_set(cleared);
                        }
                    }
                }
            }
            out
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
    fn is_available(&self) -> bool {
        upgradeall_platform_adapter::android::google_play_is_available()
    }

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
            _ => DefaultHostCapabilities.has_capability(capability_id),
        }
    }
}

#[cfg(target_os = "android")]
#[derive(Debug, Default)]
struct AndroidSetupActionHandler;

#[cfg(target_os = "android")]
impl SetupActionHandler for AndroidSetupActionHandler {
    fn run_action(&self, data_dir: Option<&Path>, action_id: &str, params: &Value) -> Value {
        match action_id {
            "play.anonymous_checkin" => {
                match upgradeall_platform_adapter::android::google_play_probe_anonymous() {
                    Ok(raw) => serde_json::from_str(&raw).unwrap_or_else(|error| {
                        json!({
                            "ok": false,
                            "message": format!("Invalid Play probe response: {error}"),
                        })
                    }),
                    Err(error) => json!({
                        "ok": false,
                        "message": error.to_string(),
                    }),
                }
            }
            "root.detect_module_manager" => {
                match upgradeall_platform_adapter::android::root_modules_detect(false) {
                    Ok(result) => serde_json::to_value(result).unwrap_or_else(|error| {
                        json!({
                            "root": false,
                            "detected": false,
                            "error": error.to_string(),
                        })
                    }),
                    Err(error) => json!({
                        "root": false,
                        "detected": false,
                        "error": error.to_string(),
                    }),
                }
            }
            _ => DefaultSetupActionHandler.run_action(data_dir, action_id, params),
        }
    }
}

#[cfg(target_os = "android")]
fn host_secret_store() -> Arc<dyn SecretStore> {
    static STORE: OnceLock<Arc<dyn SecretStore>> = OnceLock::new();
    Arc::clone(STORE.get_or_init(|| Arc::new(AndroidSecretStore)))
}

fn ensure_host_secret_store_registered(data_dir: &Path) {
    #[cfg(target_os = "android")]
    {
        provider_secrets::register_secret_store_for_data_dir(data_dir, host_secret_store());
    }
    #[cfg(not(target_os = "android"))]
    {
        let _ = data_dir;
    }
}

fn provider_setup_host_for_data_dir(data_dir: &Path) -> Arc<ProviderSetupHost> {
    let key = normalized_data_dir_key(data_dir);
    let map = SETUP_HOSTS_BY_DATA_DIR.get_or_init(|| RwLock::new(BTreeMap::new()));
    if let Ok(read) = map.read() {
        if let Some(host) = read.get(&key) {
            return Arc::clone(host);
        }
    }
    #[cfg(target_os = "android")]
    let created = Arc::new(ProviderSetupHost::with_services(
        Some(data_dir.to_path_buf()),
        host_secret_store(),
        Arc::new(AndroidHostCapabilities),
        Arc::new(AndroidSetupActionHandler),
    ));
    #[cfg(not(target_os = "android"))]
    let created = Arc::new(ProviderSetupHost::new(Some(data_dir.to_path_buf())));
    if let Ok(mut write) = map.write() {
        return Arc::clone(write.entry(key).or_insert(created));
    }
    created
}

fn init_android_integrations(env: &mut JNIEnv<'_>, context: &JObject<'_>) -> Result<(), String> {
    // Initialize Android-hosted Rust platform integrations for future use.
    // https://github.com/rustls/rustls-platform-verifier/tree/3edb4d278215a8603020351b8b519d907a26041f?tab=readme-ov-file#crate-initialization
    #[cfg(target_os = "android")]
    {
        // rustls-platform-verifier 0.7 dropped `init_hosted`; `init_with_env` takes
        // jni 0.22 `Env`/`JObject` values. api_proxy stays on jni 0.21, so wrap the
        // same raw JNI pointers in the jni 0.22 types. Neither wrapper deletes the
        // local reference or detaches the thread on drop.
        let raw_env = env.get_raw() as *mut jni_0_22::sys::JNIEnv;
        let raw_context: jni_0_22::sys::jobject = context.as_raw();
        // Safety: `raw_env` is the JNIEnv of the current native call on this thread.
        let mut verifier_env = unsafe { jni_0_22::EnvUnowned::from_raw(raw_env) };
        let outcome = verifier_env.with_env(|verifier_env| {
            // Safety: `raw_context` is a valid local reference in this JNI frame.
            let rustls_context =
                unsafe { jni_0_22::objects::JObject::from_raw(verifier_env, raw_context) };
            rustls_platform_verifier::android::init_with_env(verifier_env, rustls_context)
        });
        match outcome.into_outcome() {
            jni_0_22::Outcome::Ok(()) => {}
            jni_0_22::Outcome::Err(e) => {
                return Err(format!("Error initializing certificate verifier: {e}"));
            }
            jni_0_22::Outcome::Panic(_) => {
                return Err("Error initializing certificate verifier: panic".to_owned());
            }
        }

        let platform_context = env
            .new_local_ref(context)
            .map_err(|e| format!("Error creating platform adapter context ref: {e}"))?;
        upgradeall_platform_adapter::android::init_with_env(env, platform_context)
            .map_err(|e| format!("Error initializing platform adapter: {e}"))?;
        google_play::register_google_play_bridge(Some(Arc::new(AndroidGooglePlayBridge)));
    }
    #[cfg(not(target_os = "android"))]
    {
        let _ = env;
        let _ = context;
    }
    Ok(())
}

fn jstring_to_string(
    env: &mut JNIEnv<'_>,
    value: &JString<'_>,
) -> Result<String, BridgeOperationError> {
    env.get_string(value)
        .map(|value| value.into())
        .map_err(|source| BridgeOperationError::Jni(source.to_string()))
}

fn java_string_or_fallback<'local>(
    env: &mut JNIEnv<'local>,
    value: impl AsRef<str>,
) -> JString<'local> {
    env.new_string(value.as_ref()).unwrap_or_else(|_| {
        env.new_string("JNI string allocation failed")
            .expect("fallback string")
    })
}

fn success_envelope(command: &str, data: Value) -> String {
    json!({
        "ok": true,
        "command": command,
        "data": data,
        "warnings": [],
    })
    .to_string()
}

fn operation_error_envelope(command: &str, error: BridgeOperationError) -> String {
    let remediation = match &error {
        BridgeOperationError::Runtime(runtime_err) => runtime_err
            .remediation()
            .and_then(|rem| serde_json::to_value(rem).ok()),
        _ => None,
    };
    let (code, message, detail) = error.parts();
    error_envelope_with_remediation(command, code, message, detail, remediation)
}

fn error_envelope(command: &str, code: &str, message: &str, detail: Option<String>) -> String {
    error_envelope_with_remediation(command, code, message, detail, None)
}

fn error_envelope_with_remediation(
    command: &str,
    code: &str,
    message: &str,
    detail: Option<String>,
    remediation: Option<Value>,
) -> String {
    let mut err = json!({
        "code": code,
        "message": message,
        "detail": detail,
    });
    if let Some(rem) = remediation {
        err["remediation"] = rem;
    }
    json!({
        "ok": false,
        "command": command,
        "error": err,
    })
    .to_string()
}

#[derive(Debug, thiserror::Error)]
enum BridgeOperationError {
    #[error("invalid bridge request: {0}")]
    InvalidRequest(String),
    #[error("JNI error: {0}")]
    Jni(String),
    #[error("bridge initialization failed: {0}")]
    Initialize(String),
    #[error("platform error: {0}")]
    Platform(#[from] upgradeall_platform_adapter::PlatformAdapterError),
    #[error("platform inventory response is malformed: {0}")]
    PlatformMalformed(String),
    #[error("storage error: {0}")]
    Storage(String),
    #[error("repository error: {0}")]
    Repository(String),
    #[error("autogen error: {0}")]
    Autogen(String),
    #[error(transparent)]
    Permission(#[from] getter::operations::permissions::PermissionError),
    #[error("F-Droid catalog provider error: {0}")]
    ProviderCatalog(String),
    #[error("migration error: {0}")]
    Migration(#[from] LegacyRoomOperationError),
    #[error("app operation error: {0}")]
    App(#[from] getter::operations::app::AppOperationError),
    #[error("read model error: {0}")]
    ReadModel(#[from] ReadModelOperationError),
    #[error("startup error: {0}")]
    Startup(#[from] startup_operations::StartupError),
    #[error("runtime error: {0}")]
    Runtime(#[from] runtime_operations::RuntimeOperationError),
    #[error("runtime lock is poisoned")]
    RuntimePoisoned,
    #[error("runtime notification queue is poisoned")]
    RuntimeNotificationQueuePoisoned,
}

impl BridgeOperationError {
    fn parts(self) -> (&'static str, &'static str, Option<String>) {
        match self {
            Self::InvalidRequest(detail) => (
                "bridge.invalid_request",
                "Getter native bridge request is invalid",
                Some(detail),
            ),
            Self::Jni(detail) => (
                "bridge.jni_error",
                "Getter native bridge JNI operation failed",
                Some(detail),
            ),
            Self::Initialize(detail) => (
                "bridge.initialize_error",
                "Getter native bridge initialization failed",
                Some(detail),
            ),
            Self::Platform(upgradeall_platform_adapter::PlatformAdapterError::Unsupported {
                capability,
            }) => (
                "platform.unsupported",
                "Android platform capability is unsupported",
                Some(capability.to_owned()),
            ),
            Self::Platform(upgradeall_platform_adapter::PlatformAdapterError::NotInitialized) => (
                "platform.not_initialized",
                "Android platform adapter is not initialized",
                None,
            ),
            Self::Platform(upgradeall_platform_adapter::PlatformAdapterError::Jni(detail)) => (
                "platform.jni_error",
                "Android platform adapter JNI operation failed",
                Some(detail),
            ),
            Self::Platform(
                upgradeall_platform_adapter::PlatformAdapterError::MalformedResponse(detail),
            ) => (
                "platform.malformed_response",
                "Android platform adapter response is malformed",
                Some(detail),
            ),
            Self::PlatformMalformed(detail) => (
                "platform.malformed_response",
                "Android platform inventory response is malformed",
                Some(detail),
            ),
            Self::Storage(detail) => (
                "storage.error",
                "Getter storage operation failed",
                Some(detail),
            ),
            Self::Repository(detail) => (
                "repository.error",
                "Getter repository operation failed",
                Some(detail),
            ),
            Self::Permission(getter::operations::permissions::PermissionError::Required(
                required,
            )) => (
                "getter.permission_required",
                "Getter permission grant is required",
                Some(getter::operations::permissions::format_permission_required(
                    &required.missing,
                )),
            ),
            Self::Permission(error) => (
                "bridge.permission_error",
                "Getter permission check failed",
                Some(error.to_string()),
            ),
            Self::Autogen(detail) => (
                "autogen.error",
                "Getter autogen operation failed",
                Some(detail),
            ),
            Self::ProviderCatalog(detail) => (
                "provider.fdroid_catalog.error",
                "F-Droid catalog cache refresh failed",
                Some(detail),
            ),
            Self::App(error) => (
                error.code(),
                "Getter platform install preparation failed",
                Some(error.to_string()),
            ),
            Self::Migration(error) => (
                error.code(),
                error.message(),
                error
                    .detail()
                    .or_else(|| error.report_path().map(|path| path.display().to_string())),
            ),
            Self::ReadModel(error) => (error.code(), error.message(), error.detail()),
            Self::Startup(error) => (
                "startup.failed",
                "Getter startup failed",
                Some(error.to_string()),
            ),
            Self::Runtime(error) => (error.code(), error.message(), error.detail()),
            Self::RuntimePoisoned => ("runtime.poisoned", "Getter runtime lock is poisoned", None),
            Self::RuntimeNotificationQueuePoisoned => (
                "runtime.notification_queue_poisoned",
                "Getter runtime notification queue is poisoned",
                None,
            ),
        }
    }
}

impl From<getter::storage::StorageError> for BridgeOperationError {
    fn from(value: getter::storage::StorageError) -> Self {
        Self::Storage(value.to_string())
    }
}

impl From<AutogenOperationError> for BridgeOperationError {
    fn from(value: AutogenOperationError) -> Self {
        match value {
            AutogenOperationError::Storage(source) => Self::Storage(source.to_string()),
            AutogenOperationError::Repository(detail) => Self::Repository(detail),
            AutogenOperationError::MissingGeneratedRepository { .. } => {
                Self::Autogen(value.to_string())
            }
            AutogenOperationError::Autogen(detail) => Self::Autogen(detail),
            AutogenOperationError::Permission(error) => Self::Permission(error),
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn prepare_install_request_is_strict() {
        let request: PrepareInstallRequest = serde_json::from_value(json!({
            "data_dir": "/getter",
            "package_id": "android/app/com.example.app"
        }))
        .unwrap();
        assert_eq!(request.data_dir, PathBuf::from("/getter"));
        assert_eq!(
            request.package_id.to_string(),
            "android/app/com.example.app"
        );

        let unknown = serde_json::from_value::<PrepareInstallRequest>(json!({
            "data_dir": "/getter",
            "package_id": "android/app/com.example.app",
            "execute": true
        }))
        .unwrap_err();
        assert!(unknown.to_string().contains("unknown field"));
    }

    #[test]
    fn platform_install_handoff_serializes_the_bridge_contract() {
        use getter::operations::app::{
            AndroidInstallTarget, PlatformInstallHandoff, PlatformInstallRequest, StagedArtifact,
        };

        let handoff = PlatformInstallHandoff {
            format: "getter-platform-install-handoff".into(),
            version: 1,
            task_id: None,
            package_id: "android/app/com.example.app".parse().unwrap(),
            repository_id: "local".into(),
            package_version: "1.2.3".into(),
            request: PlatformInstallRequest::AndroidApk {
                target: AndroidInstallTarget {
                    kind: "android".into(),
                    package_name: "com.example.app".into(),
                },
                artifact: StagedArtifact {
                    name: "app.apk".into(),
                    path: PathBuf::from("/getter/downloads/app.apk"),
                    sha256: "a".repeat(64),
                    status: "downloaded".into(),
                    integrity_source: None,
                    transport_security: None,
                },
            },
        };

        assert_eq!(
            serde_json::to_value(handoff).unwrap(),
            json!({
                "format": "getter-platform-install-handoff",
                "version": 1,
                "package_id": "android/app/com.example.app",
                "repository_id": "local",
                "package_version": "1.2.3",
                "request": {
                    "kind": "android_apk",
                    "target": {
                        "kind": "android",
                        "package_name": "com.example.app"
                    },
                    "artifact": {
                        "name": "app.apk",
                        "path": "/getter/downloads/app.apk",
                        "sha256": "a".repeat(64),
                        "status": "downloaded"
                    }
                }
            })
        );
    }
    use getter::core::{
        autogen::{FDROID_AUTOGEN_GENERATOR, GITHUB_AUTOGEN_GENERATOR},
        repository::RepositoryPackageDirectoryLayout,
        runtime::{PackageVersionLuaObject, SealedActionPlan},
        RepositoryPriority, UpdateAction,
    };
    use std::fs;
    use std::io::{Read, Write};
    use std::net::TcpListener;
    use std::thread;

    const GITHUB_RELEASES_FIXTURE: &str =
        include_str!("../../getter/tests/files/web/github_api_release.json");

    #[test]
    fn packages_acceptance_defaults_to_all() {
        let acceptance = ApplyAutogenAcceptance::default()
            .into_autogen_acceptance()
            .expect("acceptance");

        assert!(matches!(acceptance, AutogenAcceptance::AcceptAll));
    }

    #[test]
    fn packages_acceptance_preserves_getter_package_ids() {
        let acceptance = ApplyAutogenAcceptance {
            mode: Some("packages".to_owned()),
            package_ids: vec!["android/org.fdroid.fdroid".parse().expect("package id")],
        }
        .into_autogen_acceptance()
        .expect("acceptance");

        match acceptance {
            AutogenAcceptance::Accept(ids) => {
                assert_eq!(ids[0].to_string(), "android/org.fdroid.fdroid")
            }
            AutogenAcceptance::AcceptAll => panic!("expected explicit package acceptance"),
        }
    }

    #[test]
    fn fdroid_autogen_bridge_preview_and_apply_write_package_directories() {
        let temp = tempfile::tempdir().unwrap();
        let data_dir = temp.path().join("data");
        let request = json!({
            "data_dir": data_dir,
            "payload": {
                "index_xml": fdroid_fixture(),
                "package_names": ["org.fdroid.fdroid"]
            }
        });

        let preview = preview_fdroid_autogen(&request.to_string()).expect("F-Droid preview");

        assert_eq!(preview["operation"], "fdroid.autogen.preview");
        assert_eq!(
            preview["candidates"][0]["package_id"],
            "android/f-droid/app/org.fdroid.fdroid"
        );

        let apply = apply_fdroid_autogen(
            &json!({
                "data_dir": data_dir,
                "preview": preview,
                "acceptance": { "mode": "packages", "package_ids": ["android/f-droid/app/org.fdroid.fdroid"] }
            })
            .to_string(),
        )
        .expect("F-Droid apply");

        assert_eq!(apply["applied_count"], 1);
        assert_eq!(
            apply["applied"][0]["package_id"],
            "android/f-droid/app/org.fdroid.fdroid"
        );
        let repo_root = temp.path().join("data/repo/autogen");
        let package_dir = repo_root.join("android/f-droid/app/org.fdroid.fdroid");
        assert!(package_dir.join("metadata.jsonc").is_file());
        assert!(package_dir.join("Manifest").is_file());
        assert!(package_dir.join("9999.lua").is_file());
        assert!(package_dir.join(".autogen.jsonc").is_file());
        let record: Value = serde_json::from_str(
            &std::fs::read_to_string(package_dir.join(".autogen.jsonc")).unwrap(),
        )
        .unwrap();
        assert_eq!(record["generator"], FDROID_AUTOGEN_GENERATOR);
        assert_eq!(record["input"]["package_name"], "org.fdroid.fdroid");
        let layout = RepositoryPackageDirectoryLayout::load(&repo_root).unwrap();
        assert!(layout
            .package(&"android/f-droid/app/org.fdroid.fdroid".parse().unwrap())
            .is_some());
    }

    pub(super) fn cache_github_releases(data_dir: &Path) {
        let cache_db = open_cache_db(data_dir).unwrap();
        getter::operations::github_releases::read_or_refresh_github_releases(
            &cache_db,
            getter::operations::github_releases::GithubReleaseConfig {
                api_base_url: getter::operations::github_releases::DEFAULT_GITHUB_API_BASE_URL
                    .to_owned(),
                owner: "DUpdateSystem".to_owned(),
                repo: "UpgradeAll".to_owned(),
            },
            ProviderCacheMode::UseCached,
            || Ok(GITHUB_RELEASES_FIXTURE.to_owned()),
        )
        .unwrap();
    }

    #[test]
    fn github_autogen_bridge_preview_and_apply_write_package_directories_from_cache() {
        let temp = tempfile::tempdir().unwrap();
        let data_dir = temp.path().join("data");
        cache_github_releases(&data_dir);

        let preview = preview_github_autogen(
            &json!({
                "data_dir": data_dir,
                "owner": "DUpdateSystem",
                "repo": "UpgradeAll",
                "android_package": "net.xzos.upgradeall",
                "display_name": "UpgradeAll"
            })
            .to_string(),
        )
        .expect("GitHub preview");

        assert_eq!(preview["operation"], "github.autogen.preview");
        assert_eq!(preview["source"], "cache");
        assert_eq!(
            preview["candidates"][0]["package_id"],
            "android/github/DUpdateSystem/UpgradeAll/net.xzos.upgradeall"
        );
        assert!(!preview.to_string().contains("releases_json"));

        let apply = apply_github_autogen(
            &json!({
                "data_dir": data_dir,
                "preview": preview,
                "acceptance": {
                    "mode": "packages",
                    "package_ids": ["android/github/DUpdateSystem/UpgradeAll/net.xzos.upgradeall"]
                }
            })
            .to_string(),
        )
        .expect("GitHub apply");

        assert_eq!(apply["applied_count"], 1);
        let repo_root = temp.path().join("data/repo/autogen");
        let package_dir =
            repo_root.join("android/github/DUpdateSystem/UpgradeAll/net.xzos.upgradeall");
        assert!(package_dir.join("metadata.jsonc").is_file());
        assert!(package_dir.join("Manifest").is_file());
        assert!(package_dir.join("9999.lua").is_file());
        assert!(package_dir.join(".autogen.jsonc").is_file());
        let record: Value = serde_json::from_str(
            &std::fs::read_to_string(package_dir.join(".autogen.jsonc")).unwrap(),
        )
        .unwrap();
        assert_eq!(record["generator"], GITHUB_AUTOGEN_GENERATOR);
    }

    #[test]
    fn github_autogen_preview_rejects_product_provider_controls() {
        let temp = tempfile::tempdir().unwrap();
        let data_dir = temp.path().join("data");

        let error = preview_github_autogen(
            &json!({
                "data_dir": data_dir,
                "owner": "DUpdateSystem",
                "repo": "UpgradeAll",
                "android_package": "net.xzos.upgradeall",
                "releases_json": "[]"
            })
            .to_string(),
        )
        .unwrap_err();

        let (code, _, detail) = error.parts();
        assert_eq!(code, "bridge.invalid_request");
        let detail = detail.unwrap();
        assert!(detail.contains("unknown field"));
        assert!(detail.contains("releases_json"));
    }

    #[test]
    fn installed_fdroid_preview_reuses_platform_inventory_as_provider_request() {
        let temp = tempfile::tempdir().unwrap();
        let data_dir = temp.path().join("data");
        let cache_db = open_cache_db(&data_dir).unwrap();
        fdroid_catalog::read_or_refresh_fdroid_catalog(
            &cache_db,
            FdroidEndpointConfig::default(),
            ProviderCacheMode::UseCached,
            || Ok(fdroid_fixture().to_owned()),
        )
        .unwrap();
        let scan = upgradeall_platform_adapter::InstalledInventoryScanResult {
            inventory: upgradeall_platform_adapter::InstalledInventory::new(vec![
                upgradeall_platform_adapter::InstalledInventoryItem::AndroidPackage {
                    package_name: "org.fdroid.fdroid".to_owned(),
                    label: Some("F-Droid".to_owned()),
                    version_name: Some("1.20.0".to_owned()),
                    version_code: Some(1_020_000),
                },
            ]),
            stats: upgradeall_platform_adapter::InstalledInventoryScanStats {
                total_seen: 2,
                returned: 1,
                filtered_system: 1,
                filtered_self: 0,
            },
            diagnostics: vec![upgradeall_platform_adapter::PlatformDiagnostic {
                code: "platform.note".to_owned(),
                message: "scan diagnostic".to_owned(),
                detail: None,
            }],
        };

        let preview = preview_installed_fdroid_autogen_from_scan(&data_dir, scan).unwrap();

        assert_eq!(preview["operation"], "fdroid.autogen.preview");
        assert_eq!(preview["source"], "cache");
        assert_eq!(preview["scan"]["stats"]["returned"], 1);
        assert_eq!(preview["scan"]["diagnostics"][0]["code"], "platform.note");
        assert_eq!(
            preview["candidates"][0]["package_id"],
            "android/f-droid/app/org.fdroid.fdroid"
        );
    }

    #[test]
    fn installed_fdroid_preview_requires_cached_catalog() {
        let temp = tempfile::tempdir().unwrap();
        let data_dir = temp.path().join("data");
        let scan = upgradeall_platform_adapter::InstalledInventoryScanResult {
            inventory: upgradeall_platform_adapter::InstalledInventory::new(vec![
                upgradeall_platform_adapter::InstalledInventoryItem::AndroidPackage {
                    package_name: "org.fdroid.fdroid".to_owned(),
                    label: None,
                    version_name: None,
                    version_code: None,
                },
            ]),
            stats: upgradeall_platform_adapter::InstalledInventoryScanStats {
                total_seen: 1,
                returned: 1,
                filtered_system: 0,
                filtered_self: 0,
            },
            diagnostics: Vec::new(),
        };

        let error = preview_installed_fdroid_autogen_from_scan(&data_dir, scan).unwrap_err();

        let detail = error.to_string();
        assert!(detail.contains("F-Droid catalog cache is empty"));
        assert!(!detail.contains("index_xml"));
    }

    #[test]
    fn default_fdroid_catalog_refresh_populates_installed_preview_cache() {
        let temp = tempfile::tempdir().unwrap();
        let data_dir = temp.path().join("data");
        grant_official_fdroid_permissions(&data_dir);
        let transport = StubFdroidTransport::new(Ok(fdroid_fixture().to_owned()));
        let refresh = refresh_default_fdroid_catalog_cache_with_transport(&data_dir, &transport)
            .expect("refresh default catalog");

        assert_eq!(refresh["operation"], "fdroid.catalog.refresh");
        assert_eq!(refresh["provider"], "fdroid");
        assert_eq!(refresh["endpoint_id"], "official");
        assert_eq!(refresh["source"], "refreshed");
        assert!(refresh["app_count"].as_u64().unwrap() > 0);
        assert!(refresh["release_count"].as_u64().unwrap() > 0);
        assert_eq!(
            refresh["source_response_sha512"].as_array().unwrap().len(),
            1
        );
        assert_eq!(
            refresh["provenance_schema_version"],
            getter::operations::provider_cache::PROVIDER_RESPONSE_PROVENANCE_SCHEMA_V1
        );
        assert!(!refresh.to_string().contains("index_xml"));

        let scan = upgradeall_platform_adapter::InstalledInventoryScanResult {
            inventory: upgradeall_platform_adapter::InstalledInventory::new(vec![
                upgradeall_platform_adapter::InstalledInventoryItem::AndroidPackage {
                    package_name: "org.fdroid.fdroid".to_owned(),
                    label: Some("F-Droid".to_owned()),
                    version_name: Some("1.20.0".to_owned()),
                    version_code: Some(1_020_000),
                },
            ]),
            stats: upgradeall_platform_adapter::InstalledInventoryScanStats {
                total_seen: 1,
                returned: 1,
                filtered_system: 0,
                filtered_self: 0,
            },
            diagnostics: Vec::new(),
        };
        let preview = preview_installed_fdroid_autogen_from_scan(&data_dir, scan)
            .expect("installed F-Droid preview after refresh");

        assert_eq!(preview["source"], "cache");
        assert_eq!(
            preview["candidates"][0]["package_id"],
            "android/f-droid/app/org.fdroid.fdroid"
        );
    }

    #[test]
    fn startup_scans_platform_inventory_and_surfaces_stable_scan_facts() {
        let temp = tempfile::tempdir().unwrap();
        let data_dir = temp.path().join("data");
        let repo_root = temp.path().join("repo");
        write_static_update_repo(&repo_root);
        startup_operations::bootstrap_data_dir(&data_dir).unwrap();
        let repository_id: getter::core::RepositoryId = "official".parse().unwrap();
        getter::operations::text_state_store::upsert_repository(
            &data_dir,
            &repository_id,
            Some(&repo_root),
            Some(RepositoryPriority::DEFAULT),
            None,
            false,
        )
        .unwrap();
        getter::operations::text_state_store::upsert_tracked_package(
            &data_dir,
            &getter::storage::TrackedPackageUpsert {
                package_id: "android/org.fdroid.fdroid".parse().unwrap(),
                enabled: true,
                favorite: false,
                pin_version: None,
                repository_id: Some(repository_id),
                package_resolution:
                    getter::storage::StoredPackageResolution::OfficialRepositoryPackage,
            },
        )
        .unwrap();
        let mut scanned_options = None;

        let snapshot = startup_operation_with_scanner(
            &json!({
                "data_dir": data_dir,
                "scan_options": {"include_system_apps": true, "include_self": false}
            })
            .to_string(),
            |options| {
                scanned_options = Some(options);
                Ok(upgradeall_platform_adapter::InstalledInventoryScanResult {
                    inventory: upgradeall_platform_adapter::InstalledInventory::new(vec![
                        upgradeall_platform_adapter::InstalledInventoryItem::AndroidPackage {
                            package_name: "org.fdroid.fdroid".to_owned(),
                            label: Some("F-Droid".to_owned()),
                            version_name: Some("2.4.0".to_owned()),
                            version_code: Some(24),
                        },
                    ]),
                    stats: upgradeall_platform_adapter::InstalledInventoryScanStats {
                        total_seen: 2,
                        returned: 1,
                        filtered_system: 1,
                        filtered_self: 0,
                    },
                    diagnostics: vec![upgradeall_platform_adapter::PlatformDiagnostic {
                        code: "platform.partial_inventory".to_owned(),
                        message: "One package could not be inspected".to_owned(),
                        detail: Some("platform-only detail".to_owned()),
                    }],
                })
            },
        )
        .unwrap();

        assert!(scanned_options.unwrap().include_system_apps);
        assert_eq!(snapshot["apps"][0]["installed_version"], "2.4.0");
        assert_eq!(
            snapshot["platform"]["inventory_scan"]["stats"]["returned"],
            1
        );
        assert!(snapshot["diagnostics"]
            .as_array()
            .unwrap()
            .iter()
            .any(|item| {
                item["code"] == "platform.partial_inventory"
                    && item["message"] == "One package could not be inspected"
                    && item.get("detail").is_none()
            }));
    }

    #[test]
    fn fresh_install_setup_request_contract_rejects_controls_and_ambiguous_acceptance() {
        let preview_error = serde_json::from_value::<PreviewFreshInstallSetupRequest>(json!({
            "data_dir": "/tmp/getter",
            "scan_options": {},
            "endpoint": "https://evil.invalid/index.xml"
        }))
        .unwrap_err();
        assert!(preview_error.to_string().contains("unknown field"));

        let apply_error = apply_fresh_install_setup(
            &json!({
                "data_dir": "/tmp/getter",
                "preview_id": "opaque",
                "accept_all": true,
                "accepted_package_ids": []
            })
            .to_string(),
        )
        .unwrap_err();
        assert!(apply_error
            .to_string()
            .contains("exactly one of accept_all or accepted_package_ids"));
    }

    #[test]
    fn startup_rejects_domain_and_transport_inputs_before_platform_scan() {
        let temp = tempfile::tempdir().unwrap();
        for forbidden in [
            (
                "inventory",
                json!({"format": "upgradeall-installed-inventory", "version": 1, "items": []}),
            ),
            ("provider", json!("github")),
            ("cache", json!(true)),
            ("endpoint", json!("https://example.invalid")),
            ("transport", json!("live")),
        ] {
            let mut request = serde_json::Map::from_iter([
                ("data_dir".to_owned(), json!(temp.path().join("data"))),
                ("scan_options".to_owned(), json!({})),
            ]);
            request.insert(forbidden.0.to_owned(), forbidden.1);

            let error = startup_operation(Value::Object(request).to_string()).unwrap_err();
            assert!(
                matches!(error, BridgeOperationError::InvalidRequest(_)),
                "{} must be rejected at the startup request boundary: {error}",
                forbidden.0,
            );
        }
    }

    struct StubFdroidTransport {
        response: Result<String, String>,
        calls: std::cell::Cell<usize>,
    }

    impl StubFdroidTransport {
        fn new(response: Result<String, String>) -> Self {
            Self {
                response,
                calls: std::cell::Cell::new(0),
            }
        }
    }

    impl getter::operations::onboarding::FdroidCatalogTransport for StubFdroidTransport {
        fn fetch_official_index_xml(&self) -> Result<String, String> {
            self.calls.set(self.calls.get() + 1);
            self.response.clone()
        }
    }

    fn grant_official_fdroid_permissions(data_dir: &std::path::Path) {
        for id in ["source:fdroid", "network:host:f-droid.org"] {
            getter::operations::permissions::grant(data_dir, id).unwrap();
        }
    }

    fn cached_official_fdroid_catalog(
        data_dir: &std::path::Path,
    ) -> Option<getter::storage::StoredProviderResponse> {
        let cache_db = open_cache_db(data_dir).unwrap();
        cache_db
            .provider_response(&FdroidEndpointConfig::default().cache_key())
            .unwrap()
    }

    #[test]
    fn default_fdroid_catalog_refresh_requires_fdroid_permissions_without_fetching() {
        let temp = tempfile::tempdir().unwrap();
        let data_dir = temp.path().join("data");
        let transport = StubFdroidTransport::new(Ok(fdroid_fixture().to_owned()));

        let error =
            refresh_default_fdroid_catalog_cache_with_transport(&data_dir, &transport).unwrap_err();

        let (code, _, detail) = error.parts();
        assert_eq!(code, "getter.permission_required");
        let detail = detail.unwrap();
        assert!(
            detail.starts_with("getter.permission_required:"),
            "{detail}"
        );
        assert!(detail.contains("source:fdroid"), "{detail}");
        assert!(detail.contains("network:host:f-droid.org"), "{detail}");
        assert_eq!(transport.calls.get(), 0);
        assert!(cached_official_fdroid_catalog(&data_dir).is_none());
    }

    #[test]
    fn default_fdroid_catalog_refresh_failure_keeps_existing_cache_and_reports_error() {
        let temp = tempfile::tempdir().unwrap();
        let data_dir = temp.path().join("data");
        grant_official_fdroid_permissions(&data_dir);
        let ok = StubFdroidTransport::new(Ok(fdroid_fixture().to_owned()));
        refresh_default_fdroid_catalog_cache_with_transport(&data_dir, &ok)
            .expect("initial live refresh");
        let before = cached_official_fdroid_catalog(&data_dir).expect("cached catalog");

        let failing =
            StubFdroidTransport::new(Err("F-Droid index.jar request failed: offline".to_owned()));
        let error =
            refresh_default_fdroid_catalog_cache_with_transport(&data_dir, &failing).unwrap_err();

        let (code, message, detail) = error.parts();
        assert_eq!(code, "provider.fdroid_catalog.error");
        assert_eq!(message, "F-Droid catalog cache refresh failed");
        let detail = detail.unwrap();
        assert!(detail.contains("offline"), "{detail}");
        assert!(
            detail.contains("previously cached F-Droid catalog was kept"),
            "{detail}"
        );
        assert_eq!(failing.calls.get(), 1);
        let after = cached_official_fdroid_catalog(&data_dir).expect("cached catalog kept");
        assert_eq!(before.response_json, after.response_json);
        assert_eq!(before.source_response_sha512, after.source_response_sha512);

        // Revoking the grant after a successful refresh must not fall back to stale success.
        getter::operations::permissions::revoke(&data_dir, "source:fdroid").unwrap();
        let unused = StubFdroidTransport::new(Ok(fdroid_fixture().to_owned()));
        let error =
            refresh_default_fdroid_catalog_cache_with_transport(&data_dir, &unused).unwrap_err();
        assert_eq!(error.parts().0, "getter.permission_required");
        assert_eq!(unused.calls.get(), 0);
    }

    #[test]
    fn default_fdroid_catalog_refresh_failure_without_cache_reports_error() {
        let temp = tempfile::tempdir().unwrap();
        let data_dir = temp.path().join("data");
        grant_official_fdroid_permissions(&data_dir);
        let failing =
            StubFdroidTransport::new(Err("F-Droid index.jar verification failed".to_owned()));

        let error =
            refresh_default_fdroid_catalog_cache_with_transport(&data_dir, &failing).unwrap_err();

        let (code, _, detail) = error.parts();
        assert_eq!(code, "provider.fdroid_catalog.error");
        assert!(detail.unwrap().contains("verification failed"));
        assert!(cached_official_fdroid_catalog(&data_dir).is_none());
    }

    #[test]
    fn default_fdroid_catalog_refresh_replaces_cache_with_live_catalog() {
        let temp = tempfile::tempdir().unwrap();
        let data_dir = temp.path().join("data");
        grant_official_fdroid_permissions(&data_dir);
        let first = StubFdroidTransport::new(Ok(fdroid_fixture().to_owned()));
        refresh_default_fdroid_catalog_cache_with_transport(&data_dir, &first).unwrap();
        let updated =
            fdroid_fixture().replace("<version>1.20.0</version>", "<version>1.21.0</version>");
        let second = StubFdroidTransport::new(Ok(updated));

        let refresh =
            refresh_default_fdroid_catalog_cache_with_transport(&data_dir, &second).unwrap();

        assert_eq!(refresh["source"], "refreshed");
        assert_eq!(second.calls.get(), 1);
        let cached = cached_official_fdroid_catalog(&data_dir).unwrap();
        assert!(cached.response_json.to_string().contains("1.21.0"));
    }

    #[test]
    fn default_fdroid_catalog_refresh_rejects_provider_controls() {
        let temp = tempfile::tempdir().unwrap();
        let data_dir = temp.path().join("data");
        let error = refresh_default_fdroid_catalog_cache(
            &json!({
                "data_dir": data_dir,
                "index_xml": "<fdroid />",
            })
            .to_string(),
        )
        .unwrap_err();

        let (code, _, detail) = error.parts();
        assert_eq!(code, "bridge.invalid_request");
        let detail = detail.unwrap();
        assert!(detail.contains("unknown field"));
        assert!(detail.contains("index_xml"));
    }

    #[test]
    fn read_operation_lists_repositories_and_evaluates_packages() {
        let temp = tempfile::tempdir().unwrap();
        let data_dir = temp.path().join("data");
        let repo_root = temp.path().join("repo");
        write_static_update_repo(&repo_root);
        let repository_id: getter::core::RepositoryId = "official".parse().unwrap();
        getter::operations::text_state_store::upsert_repository(
            &data_dir,
            &repository_id,
            Some(&repo_root),
            Some(RepositoryPriority::new(0)),
            None,
            false,
        )
        .unwrap();

        let repositories = read_operation(
            json!({
                "operation": "repository_list",
                "data_dir": data_dir,
            })
            .to_string(),
        )
        .expect("repository list");
        assert_eq!(repositories["repositories"][0]["id"], "official");

        let package = read_operation(
            json!({
                "operation": "package_eval",
                "data_dir": data_dir,
                "payload": { "package_id": "android/org.fdroid.fdroid" }
            })
            .to_string(),
        )
        .expect("package eval");
        assert_eq!(package["package"]["id"], "android/org.fdroid.fdroid");
        assert_eq!(package["package"]["repository"], "official");
    }

    #[test]
    fn runtime_dispatcher_issues_action_from_registered_package_update_check() {
        let temp = tempfile::tempdir().unwrap();
        let data_dir = temp.path().join("data");
        let repo_root = temp.path().join("repo");
        write_static_update_repo(&repo_root);
        let repository_id: getter::core::RepositoryId = "official".parse().unwrap();
        getter::operations::text_state_store::upsert_repository(
            &data_dir,
            &repository_id,
            Some(&repo_root),
            Some(RepositoryPriority::new(0)),
            None,
            false,
        )
        .unwrap();
        let mut runtime = getter::core::runtime::GetterRuntime::new();

        let issued = runtime_operation_with_runtime(
            &mut runtime,
            &json!({
                "operation": "update_check_package_issue_action",
                "data_dir": data_dir,
                "payload": {
                    "package_id": "android/org.fdroid.fdroid",
                    "installed_version": "1.0.0"
                }
            })
            .to_string(),
        )
        .expect("issue action");

        assert_eq!(issued["package"]["repository"], "official");
        assert_eq!(issued["update"]["status"], "update_available");
        assert!(issued["action"]["action_id"].as_str().is_some());
    }

    #[test]
    fn runtime_dispatcher_issues_action_from_offline_update_check() {
        let mut runtime = getter::core::runtime::GetterRuntime::new();

        let issued = runtime_operation_with_runtime(
            &mut runtime,
            &json!({
                "operation": "update_check_offline_issue_action",
                "payload": {
                    "fixture": {
                        "format": "getter-offline-update-check",
                        "version": 1,
                        "package_id": "android/org.fdroid.fdroid",
                        "installed_version": "1.0.0",
                        "candidates": [
                            {
                                "version": "1.2.0",
                                "artifacts": [
                                    {
                                        "name": "app.apk",
                                        "url": "https://example.invalid/app.apk",
                                        "file_name": "app.apk"
                                    }
                                ]
                            }
                        ]
                    }
                }
            })
            .to_string(),
        )
        .expect("issue action");

        assert_eq!(issued["update"]["status"], "update_available");
        let action_id = issued["action"]["action_id"].as_str().expect("action id");
        let submitted = runtime_operation_with_runtime(
            &mut runtime,
            &json!({
                "operation": "task_submit",
                "payload": { "action_id": action_id }
            })
            .to_string(),
        )
        .expect("submit issued action");
        assert_eq!(submitted["package_id"], "android/org.fdroid.fdroid");
    }

    #[test]
    fn runtime_dispatcher_submit_with_data_dir_downloads_bytes() {
        let temp = tempfile::tempdir().unwrap();
        let data_dir = temp.path().join("data");
        let (url, handle) = serve_one_download_response(b"bridge bytes");
        let mut runtime = getter::core::runtime::GetterRuntime::new();
        let action = runtime_operations::issue_action(
            &mut runtime,
            SealedActionPlan {
                package_id: "generic/example".parse().expect("package id"),
                actions: vec![UpdateAction::Download {
                    url,
                    file_name: "source.bin".to_owned(),
                }],
                android_apk_install: None,
                magisk_module_install: None,
                expected_sha256: None,
                checksum_url: None,
                lua_object: PackageVersionLuaObject {
                    object_id: "lua:generic/example".to_owned(),
                    dependency_digest: "sha256:test".to_owned(),
                },
            },
        );
        let action_id = action["action_id"].as_str().expect("action id");

        let completed = runtime_operation_with_runtime(
            &mut runtime,
            &json!({
                "operation": "task_submit",
                "data_dir": data_dir,
                "payload": { "action_id": action_id }
            })
            .to_string(),
        )
        .expect("submit and download");

        assert_eq!(completed["status"], "completed");
        assert_eq!(completed["downloaded_file"]["file_name"], "source.bin");
        assert_eq!(completed["downloaded_file"]["size_bytes"], 12);
        let local_path = completed["downloaded_file"]["local_path"].as_str().unwrap();
        assert_eq!(fs::read(local_path).unwrap(), b"bridge bytes");
        assert!(local_path.contains("var/cache/distfiles/task-1/source.bin"));
        assert!(handle
            .join()
            .unwrap()
            .starts_with("GET /source.bin HTTP/1.1"));
    }

    #[test]
    fn runtime_dispatcher_retry_with_data_dir_downloads_failed_task_again() {
        let temp = tempfile::tempdir().unwrap();
        let data_dir = temp.path().join("data");
        // This test covers the manual `task_retry` operation, so disable getter's
        // automatic download retries (#105); otherwise the first submit would
        // already retry into the server's successful second response.
        let etc_portage = data_dir.join("etc/portage");
        fs::create_dir_all(&etc_portage).unwrap();
        fs::write(
            etc_portage.join("make.conf.lua"),
            "DOWNLOAD_AUTO_RETRY_MAX_ATTEMPTS = \"0\"\n",
        )
        .unwrap();
        let (url, handle) = serve_failing_then_successful_download_response(b"retry bytes");
        let mut runtime = getter::core::runtime::GetterRuntime::new();
        let action = runtime_operations::issue_action(
            &mut runtime,
            SealedActionPlan {
                package_id: "generic/example".parse().expect("package id"),
                actions: vec![UpdateAction::Download {
                    url,
                    file_name: "retry.bin".to_owned(),
                }],
                android_apk_install: None,
                magisk_module_install: None,
                expected_sha256: None,
                checksum_url: None,
                lua_object: PackageVersionLuaObject {
                    object_id: "lua:generic/example".to_owned(),
                    dependency_digest: "sha256:test".to_owned(),
                },
            },
        );
        let action_id = action["action_id"].as_str().expect("action id");
        let failed = runtime_operation_with_runtime(
            &mut runtime,
            &json!({
                "operation": "task_submit",
                "data_dir": data_dir,
                "payload": { "action_id": action_id }
            })
            .to_string(),
        )
        .expect("initial failed download task");
        assert_eq!(failed["status"], "failed");

        let task_id = failed["task_id"].as_str().expect("task id");
        let retried = runtime_operation_with_runtime(
            &mut runtime,
            &json!({
                "operation": "task_retry",
                "data_dir": data_dir,
                "payload": { "task_id": task_id }
            })
            .to_string(),
        )
        .expect("retry download task");

        assert_eq!(retried["task_id"], task_id);
        assert_eq!(retried["status"], "completed");
        assert_eq!(retried["downloaded_file"]["size_bytes"], 11);
        let local_path = retried["downloaded_file"]["local_path"].as_str().unwrap();
        assert_eq!(fs::read(local_path).unwrap(), b"retry bytes");
        let requests = handle.join().unwrap();
        assert_eq!(requests.len(), 2);
        assert!(requests[0].starts_with("GET /source.bin HTTP/1.1"));
        assert!(requests[1].starts_with("GET /source.bin HTTP/1.1"));
    }

    #[test]
    fn runtime_dispatcher_uses_in_memory_runtime_controls() {
        let mut runtime = getter::core::runtime::GetterRuntime::new();
        let action = runtime_operations::issue_action(
            &mut runtime,
            SealedActionPlan {
                package_id: "android/org.fdroid.fdroid".parse().expect("package id"),
                actions: vec![
                    UpdateAction::Download {
                        url: "https://example.invalid/app.apk".to_owned(),
                        file_name: "app.apk".to_owned(),
                    },
                    UpdateAction::Install {
                        installer: "android_package".to_owned(),
                        file: "app.apk".to_owned(),
                    },
                ],
                android_apk_install: None,
                magisk_module_install: None,
                expected_sha256: None,
                checksum_url: None,
                lua_object: PackageVersionLuaObject {
                    object_id: "lua:android/org.fdroid.fdroid".to_owned(),
                    dependency_digest: "sha256:test".to_owned(),
                },
            },
        );
        let action_id = action["action_id"].as_str().expect("action id");

        let submitted = runtime_operation_with_runtime(
            &mut runtime,
            &json!({
                "operation": "task_submit",
                "payload": { "action_id": action_id }
            })
            .to_string(),
        )
        .expect("submit");
        let task_id = submitted["task_id"].as_str().expect("task id");
        assert_eq!(submitted["status"], "queued");

        runtime_operation_with_runtime(
            &mut runtime,
            &json!({ "operation": "task_start", "payload": { "task_id": task_id } }).to_string(),
        )
        .expect("start");
        let waiting = runtime_operation_with_runtime(
            &mut runtime,
            &json!({
                "operation": "task_complete_download",
                "payload": { "task_id": task_id }
            })
            .to_string(),
        )
        .expect("complete download");
        assert_eq!(waiting["status"], "running");
        assert_eq!(waiting["phase"]["category"], "waiting_user");

        let completed = runtime_operation_with_runtime(
            &mut runtime,
            &json!({
                "operation": "task_user_result",
                "payload": { "task_id": task_id, "result": "accepted" }
            })
            .to_string(),
        )
        .expect("user result");
        assert_eq!(completed["status"], "completed");
    }

    #[test]
    fn runtime_dispatcher_records_install_results() {
        let mut runtime = getter::core::runtime::GetterRuntime::new();
        let error = runtime_operation_with_runtime(
            &mut runtime,
            &json!({ "operation": "task_install_result", "payload": { "task_id": "missing", "status": "succeeded" } }).to_string(),
        )
        .unwrap_err();
        let (_, _, detail) = error.parts();
        assert!(!detail
            .unwrap_or_default()
            .contains("unsupported runtime operation"));

        let invalid = runtime_operation_with_runtime(
            &mut runtime,
            &json!({ "operation": "task_install_result", "payload": { "task_id": "missing", "status": "pending" } }).to_string(),
        )
        .unwrap_err();
        let (code, _, detail) = invalid.parts();
        assert_eq!(code, "bridge.invalid_request");
        assert!(detail
            .unwrap()
            .contains("unsupported install result status"));
    }

    #[test]
    fn runtime_dispatcher_rejects_unknown_operation() {
        let mut runtime = getter::core::runtime::GetterRuntime::new();

        let error = runtime_operation_with_runtime(
            &mut runtime,
            &json!({ "operation": "task_install_unknown", "payload": {} }).to_string(),
        )
        .unwrap_err();

        let (code, _, detail) = error.parts();
        assert_eq!(code, "runtime.invalid_request");
        assert!(detail.unwrap().contains("unsupported runtime operation"));
    }

    fn fdroid_fixture() -> &'static str {
        r#"<?xml version="1.0" encoding="utf-8"?>
<fdroid>
  <repo name="F-Droid" timestamp="1700000000" url="https://f-droid.org/repo" />
  <application id="org.fdroid.fdroid">
    <name>F-Droid</name>
    <summary>App repository client</summary>
    <package>
      <version>1.20.0</version>
      <versioncode>1020000</versioncode>
      <apkname>org.fdroid.fdroid_1020000.apk</apkname>
      <hash type="sha256">aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa</hash>
      <size>1234567</size>
    </package>
  </application>
</fdroid>
"#
    }

    fn write_static_update_repo(root: &std::path::Path) {
        let package_dir = root.join("android/org.fdroid.fdroid");
        fs::create_dir_all(&package_dir).unwrap();
        fs::write(
            package_dir.join("metadata.jsonc"),
            r#"{
  "type": "android:app",
  "display_name": "F-Droid",
  "android": { "package_name": "org.fdroid.fdroid" }
}"#,
        )
        .unwrap();
        fs::write(package_dir.join("Manifest"), "").unwrap();
        fs::write(
            package_dir.join("9999.lua"),
            r#"#!/bin/upa-lua v1
return package_version {
  updates = {
    {
      version = "1.2.0",
      artifacts = {
        {
          name = "app.apk",
          url = "https://example.invalid/app.apk",
          file_name = "app.apk",
        },
      },
    },
  },
}
"#,
        )
        .unwrap();
    }

    fn serve_one_download_response(body: &'static [u8]) -> (String, thread::JoinHandle<String>) {
        let listener = TcpListener::bind("127.0.0.1:0").unwrap();
        let address = listener.local_addr().unwrap();
        let handle = thread::spawn(move || {
            let (request, mut stream) = accept_request(&listener);
            write_success_response(&mut stream, body);
            request
        });
        (format!("http://{address}/source.bin"), handle)
    }

    fn serve_failing_then_successful_download_response(
        body: &'static [u8],
    ) -> (String, thread::JoinHandle<Vec<String>>) {
        let listener = TcpListener::bind("127.0.0.1:0").unwrap();
        let address = listener.local_addr().unwrap();
        let handle = thread::spawn(move || {
            let (first, mut first_stream) = accept_request(&listener);
            write!(
                first_stream,
                "HTTP/1.1 500 Internal Server Error\r\nContent-Length: 0\r\nConnection: close\r\n\r\n"
            )
            .unwrap();
            // Close so an automatic retry (getter #105) opens a new connection
            // instead of reusing a kept-alive one this server never reads again.
            let _ = first_stream.shutdown(std::net::Shutdown::Both);
            let (second, mut second_stream) = accept_request(&listener);
            write_success_response(&mut second_stream, body);
            vec![first, second]
        });
        (format!("http://{address}/source.bin"), handle)
    }

    fn accept_request(listener: &TcpListener) -> (String, std::net::TcpStream) {
        let (mut stream, _) = listener.accept().unwrap();
        let mut request = Vec::new();
        let mut buffer = [0_u8; 1024];
        loop {
            let read = stream.read(&mut buffer).unwrap();
            if read == 0 {
                break;
            }
            request.extend_from_slice(&buffer[..read]);
            if request.windows(4).any(|window| window == b"\r\n\r\n") {
                break;
            }
        }
        (String::from_utf8_lossy(&request).into_owned(), stream)
    }

    fn write_success_response(stream: &mut std::net::TcpStream, body: &[u8]) {
        write!(
            stream,
            "HTTP/1.1 200 OK\r\nContent-Length: {}\r\nContent-Type: application/octet-stream\r\nConnection: close\r\n\r\n",
            body.len()
        )
        .unwrap();
        stream.write_all(body).unwrap();
    }

    #[test]
    fn native_settings_use_the_local_getter_identity() {
        let temp = tempfile::tempdir().unwrap();
        let path = temp.path().to_str().unwrap();
        let request =
            r#"{"jsonrpc":"2.0","id":42,"method":"local.settings","params":{"action":"node_id"}}"#;
        let reply: Value = serde_json::from_str(&json_rpc(path, request)).unwrap();
        assert_eq!(reply["id"], 42);
        let id = getter::operations::local_settings::local_node_id(temp.path()).unwrap();
        assert_eq!(reply["result"]["node_id"], id.to_string());
    }

    #[test]
    fn native_peer_addresses_require_explicit_offline_save() {
        let temp = tempfile::tempdir().unwrap();
        let path = temp.path().to_str().unwrap();
        let call = |params: Value| {
            let input = serde_json::json!({"jsonrpc":"2.0","id":42,"method":"local.settings","params":params});
            serde_json::from_str::<Value>(&json_rpc(path, &input.to_string())).unwrap()
        };
        let mut params = serde_json::json!({"action":"peer_save", "address":"pc:7420", "name":"PC", "force":false});
        assert_eq!(call(params.clone())["error"]["code"], -32001);
        assert_eq!(
            call(serde_json::json!({"action":"peer_list"}))["result"]["peers"],
            serde_json::json!([])
        );
        params["force"] = Value::Bool(true);
        let saved = call(params);
        let entry = &saved["result"]["peers"][0];
        assert_eq!(entry.get("id"), Some(&Value::Null));
        assert_eq!(entry["seeds"][0], "pc:7420");
        let imported = call(
            serde_json::json!({"action":"peer_list", "legacy":[{"name":"Old", "endpoint":"tcp://old:7000"}]}),
        );
        assert_eq!(imported["result"]["peers"][0], *entry);
        assert_eq!(imported["result"]["peers"][1]["seeds"][0], "old:7000");
    }

    #[test]
    fn native_subscription_edits_only_local_interest_without_an_address() {
        use getter::operations::local_settings::{grants::PeerSession, local_node_id};
        use serde_json::json;
        let temp = tempfile::tempdir().unwrap();
        let dir = temp.path();
        let id = "6b7f65f1-d448-44dc-9d14-648efc275752";
        let call = |params: Value| {
            let input = json!({"jsonrpc":"2.0","id":1,"method":"local.settings","params":params});
            serde_json::from_str::<Value>(&json_rpc(dir.to_str().unwrap(), &input.to_string()))
                .unwrap()
        };
        let read = || call(json!({"action":"peer_subscription", "peer_id":id}));
        let inventory = || call(json!({"action":"peer_inventory", "peer_id":id}));
        assert_eq!(inventory()["error"]["code"], -32602);
        assert_eq!(read()["error"]["code"], -32602);
        let peer = PeerSession::from_transport(
            dir,
            &local_node_id(dir).unwrap().to_string(),
            [1; 32],
            id,
            [2; 32],
        )
        .unwrap();
        peer.commit_confirmed(vec![]).unwrap();
        let grant = peer.granted_permissions().unwrap();
        for enabled in [true, false] {
            let current = read()["result"].take();
            assert_eq!(current["inventory"], !enabled);
            let result = call(json!({"action":"set_peer_subscription", "peer_id":id,
                "base_hash":current["base_hash"], "inventory":enabled}));
            assert_eq!(result["result"]["inventory"], enabled);
            assert_eq!(result["result"], read()["result"]);
            assert_eq!(peer.granted_permissions().unwrap(), grant);
        }
        assert_eq!(
            inventory()["result"],
            json!({"peer_id":id, "peer_fingerprint":"02".repeat(32), "cached_inventory":null})
        );
        assert!(!dir.join("cache.db").exists());

        let generation = "5e65b6c6-f775-45d7-a4ad-341870bc7de5";
        let head = json!({"source_id":id, "source_fingerprint":"02".repeat(32),
            "generation":generation, "revision":1, "captured_at_unix":100,
            "root":"828f92ad1e526d6ce3f19d5b01f7480b27f1fe14c07b86f820c4d9ed8e58cd78"});
        peer.set_inventory_subscription(true).unwrap();
        let mut cache = getter::storage::CacheDb::open(dir.join("cache.db")).unwrap();
        let getter::operations::local_settings::grants::InventoryPlan::Refresh(update) = peer
            .inventory_for(&mut cache, id)
            .unwrap()
            .plan(head.clone())
            .unwrap()
        else {
            panic!("expected a fresh inventory")
        };
        assert!(update.commit(head, std::iter::empty()).unwrap());
        drop((peer, cache));
        assert_eq!(
            inventory()["result"]["cached_inventory"],
            json!({"generation":generation, "revision":1, "captured_at_unix":100, "apps":[]})
        );
    }

    #[test]
    fn native_peer_reconcile_interval_shares_the_local_profile() {
        use getter::operations::local_settings::{execute, Request};
        let temp = tempfile::tempdir().unwrap();
        let path = temp.path().to_str().unwrap();
        let write = r#"{"jsonrpc":"2.0","id":1,"method":"local.settings","params":{"action":"set_peer_reconcile","seconds":120}}"#;
        let result: Value = serde_json::from_str(&json_rpc(path, write)).unwrap();
        assert_eq!(result["result"]["seconds"], 120);
        assert_eq!(
            execute(temp.path(), Request::PeerReconcile {}).unwrap(),
            result["result"]
        );
        execute(temp.path(), Request::SetPeerReconcile { seconds: 0 }).unwrap();
        let read = r#"{"jsonrpc":"2.0","id":2,"method":"local.settings","params":{"action":"peer_reconcile"}}"#;
        let result: Value = serde_json::from_str(&json_rpc(path, read)).unwrap();
        assert_eq!(result["result"]["seconds"], 0);
    }

    static TEST_PEER_HOST_LOCK: Mutex<()> = Mutex::new(());

    #[test]
    fn a_native_review_keeps_its_original_stream_between_calls() {
        let _peer_host_guard = TEST_PEER_HOST_LOCK
            .lock()
            .unwrap_or_else(|e| e.into_inner());
        use getter::operations::local_settings::{
            grants::PeerSession, local_node_id, pairing::Failure,
        };
        use getter::rpc::pairing::Contact;
        use std::time::Duration;
        use tokio::{
            io::{AsyncReadExt, AsyncWriteExt},
            time::{timeout, Instant},
        };
        let profile = tempfile::tempdir().unwrap();
        let other = tempfile::tempdir().unwrap();
        let dir = profile.path();
        let (send, streams) = std::sync::mpsc::sync_channel(2);
        let limit = Duration::from_secs(5);
        let remote_runtime = tokio::runtime::Builder::new_current_thread()
            .enable_time()
            .build()
            .unwrap();
        let make_host = || {
            let send = send.clone();
            let runtime = tokio::runtime::Builder::new_multi_thread()
                .worker_threads(1)
                .enable_all()
                .build()
                .unwrap();
            LocalHost::new(
                dir,
                runtime,
                2.try_into().unwrap(),
                limit,
                move |dir, target| {
                    let send = send.clone();
                    async move {
                        let (mut stream, remote) = tokio::io::duplex(128);
                        send.try_send(remote).unwrap();
                        let (id, key) = if target.address == "desk:7420" {
                            ("6b7f65f1-d448-44dc-9d14-648efc275752", [2; 32])
                        } else {
                            ("ab735623-a091-41d0-8c00-130840ce6712", [4; 32])
                        };
                        let peer = Arc::new(
                            PeerSession::from_transport(
                                &dir,
                                &local_node_id(&dir)?.to_string(),
                                [1; 32],
                                id,
                                key,
                            )?
                            .with_target(target),
                        );
                        let channel = [3; 32];
                        Ok(Contact::First {
                            review: Box::new(peer.review(channel)?),
                            channel,
                            deadline: Instant::now() + limit,
                            confirm: async move {
                                if stream.read_u8().await.ok() != Some(1) {
                                    return Err(Failure::Unconfirmed.into());
                                }
                                Ok((stream, peer))
                            },
                        })
                    }
                },
                |mut stream, peer| async move {
                    while let Ok(2) = stream.read_u8().await {
                        let grant = peer.granted_permissions().unwrap();
                        let reply = serde_json::to_vec(&grant.permissions).unwrap();
                        if stream.write_all(&reply).await.is_err() {
                            break;
                        }
                    }
                },
            )
        };
        // The bytes below stand in for verified remote confirmation and one read, not a wire protocol.
        assert!(initialize_bridge(Some(make_host())));
        let call = |path: &Path, params: Value| -> Value {
            let input = json!({"jsonrpc":"2.0","id":1,"method":"local.settings","params":params});
            serde_json::from_str(&json_rpc(path.to_str().unwrap(), &input.to_string())).unwrap()
        };
        let add = || call(dir, json!({"action":"peer_save","address":"desk:7420"}));
        let list = || call(dir, json!({"action":"peer_list"}))["result"]["peers"].take();
        let first = add();
        let prompt = &first["result"]["pairing"];
        assert_eq!(prompt["address"], "desk:7420", "{first}");
        assert!(initialize_bridge(None));
        assert!(!initialize_bridge(Some(make_host())));
        assert_eq!(list(), json!([]));
        let answer = json!({"action":"peer_decide", "pairing_id":prompt["pairing_id"],
            "peer_fingerprint":prompt["peer_fingerprint"], "permissions":["inventory"]});
        assert_eq!(call(other.path(), answer.clone())["error"]["code"], -32014);
        let waiting = call(dir, json!({"action":"peer_save","address":"tablet:7420"}));
        let waiting = &waiting["result"]["pairing"];
        assert_eq!(waiting["address"], "tablet:7420");
        assert_eq!(add()["error"]["code"], -32014);
        let mut remote = streams.recv_timeout(limit).unwrap();
        let mut unanswered = streams.recv_timeout(limit).unwrap();
        remote_runtime.block_on(remote.write_u8(1)).unwrap();
        assert_eq!(call(dir, answer.clone())["result"], json!({"paired":true}));
        assert_eq!(call(dir, answer.clone())["error"]["code"], -32014);
        assert_eq!(list()[0]["id"], prompt["peer_id"]);
        remote_runtime.block_on(async {
            remote.write_u8(2).await.unwrap();
            let expected = br#"["inventory"]"#;
            let mut reply = vec![0; expected.len()];
            timeout(limit, remote.read_exact(&mut reply))
                .await
                .unwrap()
                .unwrap();
            assert_eq!(&reply, expected);
        });
        assert!(stop_peer_host());
        assert!(!stop_peer_host());
        remote_runtime.block_on(async {
            for stream in [&mut remote, &mut unanswered] {
                assert!(timeout(limit, stream.read_u8()).await.unwrap().is_err());
            }
        });
        let late = json!({"action":"peer_decide", "pairing_id":waiting["pairing_id"],
            "peer_fingerprint":waiting["peer_fingerprint"], "permissions":[]});
        assert_eq!(call(dir, late.clone())["error"]["code"], -32014);
        assert_eq!(list().as_array().unwrap().len(), 1);
        assert_eq!(call(dir, answer)["error"]["code"], -32014);
        assert_eq!(add()["error"]["code"], -32001);
        assert!(initialize_bridge(Some(make_host())));
        let again = call(dir, json!({"action":"peer_save","address":"tablet:7420"}));
        let next = &again["result"]["pairing"];
        assert_eq!(next["address"], "tablet:7420");
        assert_ne!(next["pairing_id"], waiting["pairing_id"]);
        assert_eq!(call(dir, late)["error"]["code"], -32014);
        assert!(stop_peer_host());
        assert_eq!(list().as_array().unwrap().len(), 1);
    }

    #[cfg(target_os = "linux")]
    #[test]
    fn peer_host_wires_network_recovery_and_authenticated_permission_refresh() {
        use getter::operations::local_settings::{
            local_node_id,
            pairing::{Action, Decision, Failure},
            Error,
        };
        use getter::rpc::pairing::{LocalHost, PairingReply};
        use std::os::unix::fs::PermissionsExt;
        use std::time::Duration;
        use tokio::net::{TcpListener, TcpStream};

        let _peer_host_guard = TEST_PEER_HOST_LOCK
            .lock()
            .unwrap_or_else(|e| e.into_inner());
        let dir_a = tempfile::tempdir().unwrap();
        let dir_b = tempfile::tempdir().unwrap();
        for d in [dir_a.path(), dir_b.path()] {
            std::fs::set_permissions(d, std::fs::Permissions::from_mode(0o700)).unwrap();
        }
        let id_a = local_node_id(dir_a.path()).unwrap().to_string();
        let id_b = local_node_id(dir_b.path()).unwrap().to_string();

        let call = |path: &Path, params: Value| -> Value {
            let input = json!({"jsonrpc":"2.0","id":1,"method":"local.settings","params":params});
            serde_json::from_str(&json_rpc(path.to_str().unwrap(), &input.to_string())).unwrap()
        };

        // Safe no-op when PEER_HOST is Off.
        assert_eq!(
            call(dir_a.path(), json!({"action": "peer_network_recovered"}))["result"]["notified"],
            false
        );
        assert_eq!(
            call(
                dir_a.path(),
                json!({"action": "peer_remote_permissions", "peer_id": id_b})
            )["result"]["remote_permissions"],
            Value::Null
        );

        let tcp_dial = |address: String| async move {
            let addr: std::net::SocketAddr = address.parse().map_err(|_| Failure::Unreachable)?;
            assert!(addr.ip().is_loopback());
            TcpStream::connect(addr)
                .await
                .map_err(|_| Error::from(Failure::Unreachable))
        };

        let rt_b = tokio::runtime::Builder::new_multi_thread()
            .worker_threads(2)
            .enable_all()
            .build()
            .unwrap();
        let host_b = LocalHost::with_sessions(
            dir_b.path(),
            rt_b,
            4.try_into().unwrap(),
            Duration::from_secs(5),
            tcp_dial,
        )
        .unwrap();
        let incoming_b = host_b.incoming();
        let control_b = host_b.control();
        let listener_b: TcpListener = host_b
            .runtime()
            .block_on(async { TcpListener::bind("127.0.0.1:0").await.unwrap() });
        let addr_b = listener_b.local_addr().unwrap().to_string();

        let rt_a = tokio::runtime::Builder::new_multi_thread()
            .worker_threads(2)
            .enable_all()
            .build()
            .unwrap();
        let host_a = LocalHost::with_sessions(
            dir_a.path(),
            rt_a,
            4.try_into().unwrap(),
            Duration::from_secs(5),
            tcp_dial,
        )
        .unwrap();
        assert!(initialize_bridge(Some(host_a)));

        // Passive B accepts real TLS connection via Incoming::accept_session.
        let accept_b = host_b.runtime().spawn(async move {
            let (stream, addr) = listener_b.accept().await.unwrap();
            incoming_b.accept_session(addr, stream).await.unwrap()
        });

        // A initiates real TLS pairing through NativeLib_jsonRpc -> local.settings peer_save.
        let first = call(
            dir_a.path(),
            json!({"action": "peer_save", "address": addr_b}),
        );
        let prompt_a = first["result"]["pairing"].clone();
        let PairingReply::Review(prompt_b, _) = host_b.runtime().block_on(accept_b).unwrap() else {
            panic!("expected review on passive end B");
        };

        let dir_a_path = dir_a.path().to_owned();
        let pid_a = prompt_a["pairing_id"].as_str().unwrap().to_owned();
        let fp_b = prompt_b.local_fingerprint.clone();
        let decide_a_thread = std::thread::spawn(move || {
            let input = json!({
                "jsonrpc":"2.0","id":1,"method":"local.settings","params":{
                    "action": "peer_decide",
                    "pairing_id": pid_a,
                    "peer_fingerprint": fp_b,
                    "permissions": ["inventory"],
                }
            });
            serde_json::from_str::<Value>(&json_rpc(
                dir_a_path.to_str().unwrap(),
                &input.to_string(),
            ))
            .unwrap()
        });
        host_b
            .contact(
                dir_b.path(),
                Action::Decide(Decision {
                    pairing_id: prompt_b.pairing_id,
                    peer_fingerprint: Some(
                        prompt_a["local_fingerprint"].as_str().unwrap().to_owned(),
                    ),
                    permissions: Some(vec!["control".into()]),
                }),
            )
            .unwrap();
        assert_eq!(decide_a_thread.join().unwrap()["result"]["paired"], true);

        // Network recovery call returns notified: true while host is running.
        assert_eq!(
            call(dir_a.path(), json!({"action": "peer_network_recovered"}))["result"]["notified"],
            true
        );

        // Both ends refresh advisory remote permissions over the real TLS PeerSessions stream!
        let deadline = std::time::Instant::now() + Duration::from_secs(5);
        loop {
            let a_view = call(
                dir_a.path(),
                json!({"action": "peer_remote_permissions", "peer_id": id_b}),
            );
            let b_view = control_b.remote_permissions(&id_a).unwrap();
            if let Some(b_snap) = b_view {
                if a_view["result"]["remote_permissions"].is_object() {
                    assert_eq!(
                        a_view["result"]["remote_permissions"],
                        json!({"revision": 1, "permissions": ["control"]})
                    );
                    assert_eq!(b_snap.permissions, vec!["inventory"]);
                    let a_upper = call(
                        dir_a.path(),
                        json!({"action": "peer_remote_permissions", "peer_id": id_b.to_ascii_uppercase()}),
                    );
                    assert_eq!(a_upper["result"]["peer_id"], id_b);
                    assert_eq!(
                        a_upper["result"]["remote_permissions"],
                        json!({"revision": 1, "permissions": ["control"]})
                    );
                    break;
                }
            }
            assert!(
                std::time::Instant::now() < deadline,
                "timed out waiting for TLS permission sync"
            );
            std::thread::sleep(Duration::from_millis(20));
        }

        host_b.stop();
        assert!(stop_peer_host());
        assert_eq!(
            call(dir_a.path(), json!({"action": "peer_network_recovered"}))["result"]["notified"],
            false
        );
    }

    #[test]
    fn native_pairing_presets_are_shared_with_local_operations() {
        use getter::operations::local_settings::{execute, Request};
        let temp = tempfile::tempdir().unwrap();
        let path = temp.path().to_str().unwrap();
        let write = r#"{"jsonrpc":"2.0","id":1,"method":"local.settings","params":{"action":"set_pairing_permissions","permissions":[]}}"#;
        let result: Value = serde_json::from_str(&json_rpc(path, write)).unwrap();
        assert_eq!(result["result"]["permissions"], serde_json::json!([]));
        let read = Request::PairingPermissions { permissions: None };
        assert_eq!(execute(temp.path(), read).unwrap(), result["result"]);
        let once = r#"{"jsonrpc":"2.0","id":2,"method":"local.settings","params":{"action":"peer_save","address":"pc:7420","permissions":["inventory"]}}"#;
        let result: Value = serde_json::from_str(&json_rpc(path, once)).unwrap();
        assert_eq!(result["error"]["code"], -32001);
        assert!(result["error"]["message"]
            .as_str()
            .unwrap()
            .contains("inventory"));
        let read = r#"{"jsonrpc":"2.0","id":3,"method":"local.settings","params":{"action":"pairing_permissions"}}"#;
        let result: Value = serde_json::from_str(&json_rpc(path, read)).unwrap();
        assert_eq!(result["result"]["permissions"], serde_json::json!([]));
    }

    #[test]
    fn json_rpc_routes_backup_export_and_restore() {
        let temp = tempfile::tempdir().unwrap();
        let src = temp.path().join("src");
        std::fs::create_dir_all(src.join("var/lib/portage")).unwrap();
        std::fs::create_dir_all(src.join("repo/autogen/android/org.example.gen")).unwrap();
        std::fs::write(
            src.join("var/lib/portage/world"),
            "android/org.example.gen\n",
        )
        .unwrap();
        std::fs::write(
            src.join("repo/autogen/android/org.example.gen/metadata.jsonc"),
            "{}\n",
        )
        .unwrap();
        let exported: Value = serde_json::from_str(&json_rpc(
            &src.to_string_lossy(),
            r#"{"jsonrpc":"2.0","id":1,"method":"backup.export","params":{}}"#,
        ))
        .unwrap();
        let bundle = exported["result"]["bundle"].clone();
        assert!(
            bundle["files"].is_array(),
            "backup.export failed: {exported}"
        );
        let paths: Vec<&str> = bundle["files"]
            .as_array()
            .unwrap()
            .iter()
            .filter_map(|f| f["path"].as_str())
            .collect();
        assert!(paths.contains(&"repo/autogen/android/org.example.gen/metadata.jsonc"));

        let dst = temp.path().join("dst");
        std::fs::create_dir_all(&dst).unwrap();
        let request = serde_json::json!({
            "jsonrpc": "2.0",
            "id": 2,
            "method": "backup.restore",
            "params": { "bundle": bundle, "restore_permissions": false },
        });
        let restored: Value =
            serde_json::from_str(&json_rpc(&dst.to_string_lossy(), &request.to_string())).unwrap();
        assert!(
            restored["result"]["restored"].is_array(),
            "backup.restore failed: {restored}"
        );
        assert!(dst
            .join("repo/autogen/android/org.example.gen/metadata.jsonc")
            .is_file());
    }

    #[test]
    fn json_rpc_handles_permissions_and_error_envelopes() {
        let temp = tempfile::tempdir().unwrap();
        let data_dir = temp.path().join("data");
        std::fs::create_dir_all(&data_dir).unwrap();
        let data_dir_str = data_dir.to_string_lossy().into_owned();

        let empty_dir: Value = serde_json::from_str(&json_rpc(
            "   ",
            r#"{"jsonrpc":"2.0","id":1,"method":"permissions.list","params":{}}"#,
        ))
        .unwrap();
        assert_eq!(empty_dir["error"]["code"], -32602);
        assert_eq!(empty_dir["id"], Value::Null);

        let parse_err: Value = serde_json::from_str(&json_rpc(&data_dir_str, "{not-json")).unwrap();
        assert_eq!(parse_err["error"]["code"], -32700);

        let listed: Value = serde_json::from_str(&json_rpc(
            &data_dir_str,
            r#"{"jsonrpc":"2.0","id":2,"method":"permissions.list","params":{"source":"github"}}"#,
        ))
        .unwrap();
        assert_eq!(listed["id"], 2);
        assert!(listed["result"]["pending"]
            .as_array()
            .unwrap()
            .iter()
            .any(|v| v == "source:github"));

        let granted: Value = serde_json::from_str(&json_rpc(
            &data_dir_str,
            r#"{"jsonrpc":"2.0","id":3,"method":"permissions.grant","params":{"id":"source:github"}}"#,
        ))
        .unwrap();
        assert_eq!(granted["result"]["granted"], true);

        let revoked: Value = serde_json::from_str(&json_rpc(
            &data_dir_str,
            r#"{"jsonrpc":"2.0","id":4,"method":"permissions.revoke","params":{"id":"source:github"}}"#,
        ))
        .unwrap();
        assert_eq!(revoked["result"]["granted"], false);

        let granted_all: Value = serde_json::from_str(&json_rpc(
            &data_dir_str,
            r#"{"jsonrpc":"2.0","id":5,"method":"permissions.grantAllPending","params":{}}"#,
        ))
        .unwrap();
        assert_eq!(
            granted_all["result"]["pending"].as_array().unwrap().len(),
            0
        );
    }

    #[test]
    fn runtime_notification_queue_is_bounded_and_drained() {
        drain_runtime_notifications().expect("clear queue");
        for index in 0..(MAX_RUNTIME_NOTIFICATION_QUEUE + 1) {
            enqueue_runtime_notification(getter::core::runtime::RuntimeNotification::TaskChanged {
                task: getter::core::runtime::TaskSnapshot {
                    task_id: format!("task-{index}"),
                    package_id: "android/org.fdroid.fdroid".parse().expect("package id"),
                    status: getter::core::runtime::RuntimeTaskStatus::Running,
                    phase: getter::core::runtime::TaskPhase::new(
                        getter::core::runtime::TaskPhaseCategory::Download,
                    ),
                    progress: None,
                    capabilities: getter::core::runtime::TaskCapabilities::default(),
                    current_diagnostic: None,
                    downloaded_file: None,
                    updated_at: index as u64,
                },
            });
        }

        // Use the ABI here so parallel tests never compete for the same queue.
        // Desktop drains the daemon's queue over IPC; this test covers the
        // in-process queue used by Android and by the daemon bridge.
        let drained = drain_runtime_notifications().expect("drain notifications");
        let notifications = drained["notifications"].as_array().expect("notifications");

        assert_eq!(notifications.len(), MAX_RUNTIME_NOTIFICATION_QUEUE);
        assert_eq!(notifications[0]["task"]["task_id"], "task-1");
        assert_eq!(notifications.last().unwrap()["task"]["task_id"], "task-64");
        let empty = drain_runtime_notifications().expect("drain empty queue");
        assert_eq!(empty["notifications"].as_array().unwrap().len(), 0);
    }

    #[test]
    fn json_rpc_dispatches_provider_setup_methods() {
        let temp = tempfile::tempdir().unwrap();
        let data_dir = temp.path().join("setup_data");
        std::fs::create_dir_all(&data_dir).unwrap();
        let data_dir_str = data_dir.to_string_lossy().into_owned();

        let listed: Value = serde_json::from_str(&json_rpc(
            &data_dir_str,
            r#"{"jsonrpc":"2.0","id":10,"method":"provider.setup.list","params":{}}"#,
        ))
        .unwrap();
        assert_eq!(listed["id"], 10);
        let providers = listed["result"]["providers"]
            .as_array()
            .expect("providers array");
        let ids: Vec<&str> = providers
            .iter()
            .filter_map(|p| p["provider_id"].as_str())
            .collect();
        for expected in [
            "github",
            "gitlab",
            "coolapk",
            "fdroid",
            "google_play",
            "magisk",
        ] {
            assert!(
                ids.contains(&expected),
                "missing provider '{expected}' in {ids:?}"
            );
        }

        let described: Value = serde_json::from_str(&json_rpc(
            &data_dir_str,
            r#"{"jsonrpc":"2.0","id":11,"method":"provider.setup.describe","params":{"provider_id":"google_play"}}"#,
        ))
        .unwrap();
        assert_eq!(described["result"]["provider_id"], "google_play");

        let status: Value = serde_json::from_str(&json_rpc(
            &data_dir_str,
            r#"{"jsonrpc":"2.0","id":12,"method":"provider.setup.status","params":{"provider_id":"magisk"}}"#,
        ))
        .unwrap();
        assert_eq!(status["result"]["provider_id"], "magisk");

        let started: Value = serde_json::from_str(&json_rpc(
            &data_dir_str,
            r#"{"jsonrpc":"2.0","id":13,"method":"provider.setup.start","params":{"provider_id":"github","mode":"token"}}"#,
        ))
        .unwrap();
        let session_id = started["result"]["session_id"]
            .as_str()
            .expect("session_id for github token flow");
        let cancelled: Value = serde_json::from_str(&json_rpc(
            &data_dir_str,
            &json!({
                "jsonrpc": "2.0",
                "id": 14,
                "method": "provider.setup.cancel",
                "params": { "session_id": session_id }
            })
            .to_string(),
        ))
        .unwrap();
        assert_eq!(cancelled["result"]["cancelled"], true);
    }

    #[test]
    fn google_play_bridge_response_parses_files_and_error_statuses() {
        let ok = parse_google_play_bridge_response(
            r#"{
              "status": "ok",
              "title": "Demo",
              "version_name": "2.0",
              "version_code": 200,
              "files": [
                {"name": "base.apk", "url": "https://example.invalid/base.apk", "kind": "base", "size": 100},
                {"name": "split_arm64.apk", "url": "https://example.invalid/split.apk", "kind": "split"},
                {"name": "main.obb", "url": "https://example.invalid/main.obb", "kind": "obb"},
                {"name": "patch.obb", "url": "https://example.invalid/patch.obb", "kind": "patch"}
              ]
            }"#,
        )
        .expect("parse ok response");
        assert_eq!(ok.status, google_play::GooglePlayBridgeStatus::Ok);
        assert_eq!(ok.files.len(), 4);
        assert_eq!(ok.files[0].kind, google_play::GooglePlayFileKind::Base);
        assert_eq!(ok.files[1].kind, google_play::GooglePlayFileKind::Split);
        assert_eq!(ok.files[2].kind, google_play::GooglePlayFileKind::Obb);
        assert_eq!(ok.files[3].kind, google_play::GooglePlayFileKind::Patch);

        for (raw, expected) in [
            (
                r#"{"status":"not_found"}"#,
                google_play::GooglePlayBridgeStatus::NotFound,
            ),
            (
                r#"{"status":"requires_account","message":"paid"}"#,
                google_play::GooglePlayBridgeStatus::RequiresAccount,
            ),
            (
                r#"{"status":"rate_limited"}"#,
                google_play::GooglePlayBridgeStatus::RateLimited,
            ),
            (
                r#"{"status":"unavailable","message":"offline"}"#,
                google_play::GooglePlayBridgeStatus::Unavailable,
            ),
        ] {
            let parsed = parse_google_play_bridge_response(raw).expect("parse status");
            assert_eq!(parsed.status, expected);
        }
    }

    #[cfg(target_os = "linux")]
    #[test]
    fn startup_peer_publication_preserves_shared_inventory_and_handles_degraded_and_healthy_scans()
    {
        use getter::operations::device_inventory;

        let empty_stats = || upgradeall_platform_adapter::InstalledInventoryScanStats {
            total_seen: 0,
            returned: 0,
            filtered_system: 0,
            filtered_self: 0,
        };

        // A. Degraded empty scan (empty items + diagnostic) must NOT create or clobber
        // installed-inventory.json and must NOT record a known-empty peer snapshot.
        let temp_deg = tempfile::tempdir().unwrap();
        let dir_deg = temp_deg.path().join("degraded");
        startup_operations::bootstrap_data_dir(&dir_deg).unwrap();

        let deg_out =
            startup_operation_with_scanner(&json!({ "data_dir": dir_deg }).to_string(), |_opts| {
                Ok(upgradeall_platform_adapter::InstalledInventoryScanResult {
                    inventory: upgradeall_platform_adapter::InstalledInventory::new(vec![]),
                    stats: empty_stats(),
                    diagnostics: vec![upgradeall_platform_adapter::PlatformDiagnostic {
                        code: "permission_denied".to_owned(),
                        message: "simulated permission error".to_owned(),
                        detail: None,
                    }],
                })
            })
            .unwrap();
        assert_eq!(deg_out["diagnostics"].as_array().unwrap().len(), 1);
        assert!(
            device_inventory::load_installed_inventory(&dir_deg).is_none(),
            "degraded empty scan must not create installed-inventory.json"
        );

        // Save a valid inventory, then run degraded scan again: must NOT overwrite valid inventory.
        device_inventory::save_installed_inventory(
            &dir_deg,
            &getter::core::autogen::InstalledInventory::new(vec![
                getter::core::autogen::InstalledInventoryItem::AndroidPackage {
                    package_name: "org.example.valid".to_owned(),
                    label: Some("Valid".to_owned()),
                    version_name: Some("1.0".to_owned()),
                    version_code: Some(1),
                },
            ]),
        )
        .unwrap();
        let _ =
            startup_operation_with_scanner(&json!({ "data_dir": dir_deg }).to_string(), |_opts| {
                Ok(upgradeall_platform_adapter::InstalledInventoryScanResult {
                    inventory: upgradeall_platform_adapter::InstalledInventory::new(vec![]),
                    stats: empty_stats(),
                    diagnostics: vec![upgradeall_platform_adapter::PlatformDiagnostic {
                        code: "permission_denied".to_owned(),
                        message: "simulated permission error".to_owned(),
                        detail: None,
                    }],
                })
            })
            .unwrap();
        let preserved = device_inventory::load_installed_inventory(&dir_deg).unwrap();
        assert_eq!(
            preserved.inventory.items.len(),
            1,
            "degraded empty scan must not clobber existing installed-inventory.json"
        );

        // B. Healthy empty scan (empty items, NO diagnostics) does NOT touch installed-inventory.json,
        // but DOES record the in-memory peer snapshot so starting PEER_HOST publishes known-empty [].
        let temp_ok = tempfile::tempdir().unwrap();
        let dir_ok = temp_ok.path().join("healthy");
        startup_operations::bootstrap_data_dir(&dir_ok).unwrap();
        {
            let peer_dir = tempfile::tempdir().unwrap();
            let id_self = getter::operations::local_settings::local_node_id(&dir_ok)
                .unwrap()
                .to_string();
            let id_peer = getter::operations::local_settings::local_node_id(peer_dir.path())
                .unwrap()
                .to_string();
            let sess = getter::operations::local_settings::grants::PeerSession::from_transport(
                &dir_ok, &id_self, [11u8; 32], &id_peer, [22u8; 32],
            )
            .unwrap();
            sess.commit_confirmed(vec!["inventory".into(), "cache".into()])
                .unwrap();
        }

        let _ =
            startup_operation_with_scanner(&json!({ "data_dir": dir_ok }).to_string(), |_opts| {
                Ok(upgradeall_platform_adapter::InstalledInventoryScanResult {
                    inventory: upgradeall_platform_adapter::InstalledInventory::new(vec![]),
                    stats: empty_stats(),
                    diagnostics: vec![],
                })
            })
            .unwrap();
        assert!(
            device_inventory::load_installed_inventory(&dir_ok).is_none(),
            "healthy empty scan must not write shared installed-inventory.json"
        );

        let rt = tokio::runtime::Builder::new_current_thread()
            .enable_all()
            .build()
            .unwrap();
        let host = getter::rpc::pairing::LocalHost::new(
            &dir_ok,
            rt,
            std::num::NonZeroUsize::new(2).unwrap(),
            std::time::Duration::from_secs(2),
            |_dir, _target| async move {
                Err::<
                    getter::rpc::pairing::Contact<
                        (
                            tokio::io::DuplexStream,
                            std::sync::Arc<getter::operations::local_settings::grants::PeerSession>,
                        ),
                        std::future::Ready<
                            Result<
                                (
                                    tokio::io::DuplexStream,
                                    std::sync::Arc<
                                        getter::operations::local_settings::grants::PeerSession,
                                    >,
                                ),
                                getter::operations::local_settings::Error,
                            >,
                        >,
                    >,
                    _,
                >(getter::operations::local_settings::Error::from(
                    getter::operations::local_settings::pairing::Failure::Unreachable,
                ))
            },
            |_stream, _peer| async {},
        );
        let deadline = std::time::Instant::now() + std::time::Duration::from_secs(5);
        while host.inventory_runtime().latest().is_none() && std::time::Instant::now() < deadline {
            std::thread::sleep(std::time::Duration::from_millis(15));
        }
        let published = host.inventory_runtime().latest().expect(
            "healthy empty scan before LocalHost start should publish via in-memory peer cache",
        );
        assert!(published.apps().is_empty());
        assert!(
            device_inventory::load_installed_inventory(&dir_ok).is_none(),
            "peer host startup must not create shared installed-inventory.json"
        );
        host.stop();
    }

    #[cfg(target_os = "linux")]
    #[test]
    fn startup_scan_then_device_inventory_set_wins_on_localhost_start_and_clear_invalidates() {
        let temp = tempfile::tempdir().unwrap();
        let data_dir = temp.path().join("ordering");
        let repo_root = temp.path().join("repo");
        write_static_update_repo(&repo_root);
        startup_operations::bootstrap_data_dir(&data_dir).unwrap();
        let repository_id: getter::core::RepositoryId = "official".parse().unwrap();
        getter::operations::text_state_store::upsert_repository(
            &data_dir,
            &repository_id,
            Some(&repo_root),
            Some(RepositoryPriority::DEFAULT),
            None,
            false,
        )
        .unwrap();
        getter::operations::text_state_store::upsert_tracked_package(
            &data_dir,
            &getter::storage::TrackedPackageUpsert {
                package_id: "android/org.fdroid.fdroid".parse().unwrap(),
                enabled: true,
                favorite: false,
                pin_version: None,
                repository_id: Some(repository_id),
                package_resolution:
                    getter::storage::StoredPackageResolution::OfficialRepositoryPackage,
            },
        )
        .unwrap();
        {
            let peer_dir = tempfile::tempdir().unwrap();
            let id_self = getter::operations::local_settings::local_node_id(&data_dir)
                .unwrap()
                .to_string();
            let id_peer = getter::operations::local_settings::local_node_id(peer_dir.path())
                .unwrap()
                .to_string();
            let sess = getter::operations::local_settings::grants::PeerSession::from_transport(
                &data_dir, &id_self, [31u8; 32], &id_peer, [42u8; 32],
            )
            .unwrap();
            sess.commit_confirmed(vec!["inventory".into(), "cache".into()])
                .unwrap();
        }

        // 1. Scanned startup records S1 (1.0.0) in the shared single source of truth.
        let _ =
            startup_operation_with_scanner(&json!({ "data_dir": data_dir }).to_string(), |_opts| {
                Ok(upgradeall_platform_adapter::InstalledInventoryScanResult {
                    inventory: upgradeall_platform_adapter::InstalledInventory::new(vec![
                        upgradeall_platform_adapter::InstalledInventoryItem::AndroidPackage {
                            package_name: "org.fdroid.fdroid".to_owned(),
                            label: Some("F-Droid".to_owned()),
                            version_name: Some("1.0.0".to_owned()),
                            version_code: Some(1),
                        },
                    ]),
                    stats: upgradeall_platform_adapter::InstalledInventoryScanStats {
                        total_seen: 1,
                        returned: 1,
                        filtered_system: 0,
                        filtered_self: 0,
                    },
                    diagnostics: vec![],
                })
            })
            .unwrap();

        // 2. Newer device.inventory.set writes V2 (2.0.0) via api_proxy JSON-RPC.
        let set_resp_raw = json_rpc(
            &data_dir.to_string_lossy(),
            &json!({
                "jsonrpc": "2.0",
                "id": 1,
                "method": "device.inventory.set",
                "params": {
                    "inventory": serde_json::to_value(getter::core::autogen::InstalledInventory::new(vec![
                        getter::core::autogen::InstalledInventoryItem::AndroidPackage {
                            package_name: "org.fdroid.fdroid".to_owned(),
                            label: Some("F-Droid".to_owned()),
                            version_name: Some("2.0.0".to_owned()),
                            version_code: Some(2),
                        },
                    ])).unwrap()
                }
            })
            .to_string(),
        );
        let set_resp: Value = serde_json::from_str(&set_resp_raw).unwrap();
        assert!(set_resp.get("result").is_some(), "set failed: {set_resp}");

        // 3. Starting LocalHost must publish V2 (2.0.0), NOT stale S1 (1.0.0).
        let make_host = || {
            let rt = tokio::runtime::Builder::new_current_thread()
                .enable_all()
                .build()
                .unwrap();
            getter::rpc::pairing::LocalHost::new(
                &data_dir,
                rt,
                std::num::NonZeroUsize::new(2).unwrap(),
                std::time::Duration::from_secs(2),
                |_dir, _target| async move {
                    Err::<
                        getter::rpc::pairing::Contact<
                            (
                                tokio::io::DuplexStream,
                                std::sync::Arc<
                                    getter::operations::local_settings::grants::PeerSession,
                                >,
                            ),
                            std::future::Ready<
                                Result<
                                    (
                                        tokio::io::DuplexStream,
                                        std::sync::Arc<
                                            getter::operations::local_settings::grants::PeerSession,
                                        >,
                                    ),
                                    getter::operations::local_settings::Error,
                                >,
                            >,
                        >,
                        _,
                    >(getter::operations::local_settings::Error::from(
                        getter::operations::local_settings::pairing::Failure::Unreachable,
                    ))
                },
                |_stream, _peer| async {},
            )
        };

        let host = make_host();
        let deadline = std::time::Instant::now() + std::time::Duration::from_secs(5);
        while host.inventory_runtime().latest().is_none() && std::time::Instant::now() < deadline {
            std::thread::sleep(std::time::Duration::from_millis(15));
        }
        let published = host.inventory_runtime().latest().unwrap();
        assert_eq!(
            published.apps()[0]["installed_version"].as_str(),
            Some("2.0.0"),
            "newer device.inventory.set must not be shadowed by stale in-memory startup snapshot"
        );
        host.stop();

        // 4. device.inventory.set with clear: true invalidates the source so a restarted host
        // stays unpublished (None / null) rather than reviving stale S1.
        let clear_resp_raw = json_rpc(
            &data_dir.to_string_lossy(),
            &json!({
                "jsonrpc": "2.0",
                "id": 2,
                "method": "device.inventory.set",
                "params": { "clear": true }
            })
            .to_string(),
        );
        let clear_resp: Value = serde_json::from_str(&clear_resp_raw).unwrap();
        assert!(
            clear_resp.get("result").is_some(),
            "clear failed: {clear_resp}"
        );

        let host2 = make_host();
        std::thread::sleep(std::time::Duration::from_millis(80));
        assert!(
            host2.inventory_runtime().latest().is_none(),
            "cleared inventory must not revive stale in-memory startup snapshot on restart"
        );
        host2.stop();
    }
}
