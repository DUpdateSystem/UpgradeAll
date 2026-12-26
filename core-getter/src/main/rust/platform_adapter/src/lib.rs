//! Rust-active platform capability adapter for the UpgradeAll Android product.
//!
//! This crate intentionally lives outside the reusable getter submodule. It
//! defines platform facts and Android runtime plumbing for the product/native
//! bridge layer. getter still owns domain decisions such as package ids,
//! repository coverage, Lua generation, and storage writes.

use serde::{Deserialize, Serialize};

#[cfg(target_os = "android")]
pub mod android;

pub const INSTALLED_INVENTORY_FORMAT: &str = "upgradeall-installed-inventory";
pub const INSTALLED_INVENTORY_VERSION: u32 = 1;

/// Integer status codes returned by Kotlin `SecretStoreBridge`.
pub const SECRET_BRIDGE_RESULT_OK: i32 = 0;
pub const SECRET_BRIDGE_RESULT_FALSE: i32 = 0;
pub const SECRET_BRIDGE_RESULT_TRUE: i32 = 1;
pub const SECRET_BRIDGE_RESULT_UNAVAILABLE: i32 = -1;
pub const SECRET_BRIDGE_RESULT_INVALID_REF: i32 = -2;
pub const SECRET_BRIDGE_RESULT_ERROR: i32 = -3;

/// Error returned when calling the Android host secret store bridge.
///
/// Messages intentionally never include raw credential values.
#[derive(Debug, Clone, PartialEq, Eq, thiserror::Error)]
pub enum SecretBridgeError {
    #[error("invalid secret_ref")]
    InvalidRef,
    #[error("secret store bridge unavailable: {0}")]
    Unavailable(String),
}

/// A small Rust-owned interface for platform capabilities.
///
/// Implementations return platform facts only. Callers must not infer getter
/// product decisions from this interface; the native bridge/getter operation is
/// responsible for converting facts into getter-owned workflows.
pub trait PlatformAdapter: Send + Sync {
    fn scan_installed_inventory(
        &self,
        options: InstalledInventoryScanOptions,
    ) -> Result<InstalledInventoryScanResult, PlatformAdapterError>;
}

/// Host/test adapter used when no platform implementation is available.
#[derive(Debug, Default)]
pub struct NoopPlatformAdapter;

impl PlatformAdapter for NoopPlatformAdapter {
    fn scan_installed_inventory(
        &self,
        _options: InstalledInventoryScanOptions,
    ) -> Result<InstalledInventoryScanResult, PlatformAdapterError> {
        Err(PlatformAdapterError::Unsupported {
            capability: "installed_inventory",
        })
    }
}

#[derive(Debug, Clone, Copy, Default, PartialEq, Eq, Serialize, Deserialize)]
pub struct InstalledInventoryScanOptions {
    #[serde(default)]
    pub include_system_apps: bool,
    #[serde(default)]
    pub include_self: bool,
    #[serde(default)]
    pub include_magisk_modules: bool,
}

#[derive(Debug, Clone, PartialEq, Eq, Serialize, Deserialize)]
pub struct InstalledInventoryScanResult {
    pub inventory: InstalledInventory,
    pub stats: InstalledInventoryScanStats,
    #[serde(default)]
    pub diagnostics: Vec<PlatformDiagnostic>,
}

#[derive(Debug, Clone, PartialEq, Eq, Serialize, Deserialize)]
pub struct InstalledInventory {
    pub format: String,
    pub version: u32,
    #[serde(default)]
    pub items: Vec<InstalledInventoryItem>,
}

impl InstalledInventory {
    pub fn new(items: Vec<InstalledInventoryItem>) -> Self {
        Self {
            format: INSTALLED_INVENTORY_FORMAT.to_owned(),
            version: INSTALLED_INVENTORY_VERSION,
            items,
        }
    }
}

/// Getter-compatible installed inventory facts produced by platform code.
///
/// Android platform adapters emit raw package/module identifiers and metadata
/// only. They do not normalize to `android/<package>` or `magisk/<id>` package
/// ids.
#[derive(Debug, Clone, PartialEq, Eq, Serialize, Deserialize)]
#[serde(tag = "kind", rename_all = "snake_case")]
pub enum InstalledInventoryItem {
    AndroidPackage {
        package_name: String,
        #[serde(default)]
        label: Option<String>,
        #[serde(default)]
        version_name: Option<String>,
        #[serde(default)]
        version_code: Option<i64>,
    },
    MagiskModule {
        module_id: String,
        #[serde(default)]
        name: Option<String>,
        #[serde(default)]
        version_name: Option<String>,
        #[serde(default)]
        version_code: Option<i64>,
    },
}

#[derive(Debug, Clone, PartialEq, Eq, Serialize, Deserialize)]
pub struct InstalledInventoryScanStats {
    pub total_seen: u32,
    pub returned: u32,
    pub filtered_system: u32,
    pub filtered_self: u32,
}

#[derive(Debug, Clone, PartialEq, Eq, Serialize, Deserialize)]
pub struct PlatformDiagnostic {
    pub code: String,
    pub message: String,
    #[serde(default)]
    pub detail: Option<String>,
}

#[derive(Debug, Clone, PartialEq, Eq, Serialize, Deserialize)]
pub struct DetectedRootManager {
    pub kind: String,
    pub binary_path: String,
    #[serde(default)]
    pub version: Option<String>,
}

#[derive(Debug, Clone, Default, PartialEq, Eq, Serialize, Deserialize)]
pub struct RootDetectResult {
    #[serde(default)]
    pub root: bool,
    #[serde(default)]
    pub detected: bool,
    #[serde(default)]
    pub manager: Option<String>,
    #[serde(default)]
    pub managers: Vec<DetectedRootManager>,
    #[serde(default)]
    pub error: Option<String>,
}

#[derive(Debug, Clone, PartialEq, Eq, Serialize, Deserialize)]
pub struct RootModuleRecord {
    #[serde(default)]
    pub kind: String,
    pub module_id: String,
    #[serde(default)]
    pub name: Option<String>,
    #[serde(default)]
    pub version_name: Option<String>,
    #[serde(default)]
    pub version_code: Option<i64>,
    #[serde(default)]
    pub enabled: bool,
    #[serde(default)]
    pub pending_reboot: bool,
    #[serde(default)]
    pub remove_marked: bool,
}

#[derive(Debug, Clone, Default, PartialEq, Eq, Serialize, Deserialize)]
pub struct RootModuleListResult {
    pub status: String,
    #[serde(default)]
    pub modules: Vec<RootModuleRecord>,
    #[serde(default)]
    pub error: Option<String>,
}

#[derive(Debug, Clone, PartialEq, Eq, Serialize, Deserialize)]
pub struct RootModuleInstallResult {
    pub status: String,
    #[serde(default)]
    pub manager: Option<String>,
    pub exit_code: i32,
    #[serde(default)]
    pub stdout: String,
    #[serde(default)]
    pub stderr: String,
    #[serde(default)]
    pub error: Option<String>,
}

#[derive(Debug, thiserror::Error)]
pub enum PlatformAdapterError {
    #[error("platform capability '{capability}' is unsupported")]
    Unsupported { capability: &'static str },
    #[error("platform adapter is not initialized")]
    NotInitialized,
    #[error("platform adapter JNI error: {0}")]
    Jni(String),
    #[error("platform adapter response is malformed: {0}")]
    MalformedResponse(String),
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn scan_options_default_to_privacy_preserving_user_inventory() {
        let options = InstalledInventoryScanOptions::default();

        assert!(!options.include_system_apps);
        assert!(!options.include_self);
        assert!(!options.include_magisk_modules);

        let json = serde_json::to_value(options).expect("serialize options");
        assert_eq!(json["include_system_apps"], false);
        assert_eq!(json["include_self"], false);
        assert_eq!(json["include_magisk_modules"], false);
    }

    #[test]
    fn inventory_serializes_to_getter_compatible_android_package_facts() {
        let inventory = InstalledInventory::new(vec![InstalledInventoryItem::AndroidPackage {
            package_name: "org.fdroid.fdroid".to_owned(),
            label: Some("F-Droid".to_owned()),
            version_name: Some("1.20.0".to_owned()),
            version_code: Some(1_020_000),
        }]);

        let json = serde_json::to_value(&inventory).expect("serialize inventory");

        assert_eq!(json["format"], INSTALLED_INVENTORY_FORMAT);
        assert_eq!(json["version"], INSTALLED_INVENTORY_VERSION);
        assert_eq!(json["items"][0]["kind"], "android_package");
        assert_eq!(json["items"][0]["package_name"], "org.fdroid.fdroid");
        assert!(json["items"][0].get("package_id").is_none());
    }

    #[test]
    fn inventory_serializes_magisk_module_compatible_with_getter_core() {
        let inventory = InstalledInventory::new(vec![InstalledInventoryItem::MagiskModule {
            module_id: "zygisk_lsposed".to_owned(),
            name: Some("LSPosed".to_owned()),
            version_name: Some("v1.9.2".to_owned()),
            version_code: Some(7024),
        }]);

        let json = serde_json::to_string(&inventory).expect("serialize magisk inventory");
        let getter_inventory: getter_core::autogen::InstalledInventory =
            serde_json::from_str(&json).expect("getter-core should accept magisk_module");
        getter_core::autogen::validate_installed_inventory(&getter_inventory)
            .expect("inventory format/version should match getter core");
        assert_eq!(getter_inventory.items.len(), 1);
    }

    #[test]
    fn root_bridge_payloads_deserialize_cleanly() {
        let detect: RootDetectResult = serde_json::from_str(
            r#"{
              "root": true,
              "detected": true,
              "manager": "kernelsu",
              "managers": [{"kind":"kernelsu","binary_path":"/data/adb/ksud","version":"ksud 3.3.2"}],
              "error": null
            }"#,
        )
        .expect("deserialize detect");
        assert!(detect.detected);
        assert_eq!(detect.manager.as_deref(), Some("kernelsu"));
        assert_eq!(detect.managers.len(), 1);

        let list: RootModuleListResult = serde_json::from_str(
            r#"{
              "status": "ok",
              "modules": [{
                "kind": "magisk_module",
                "module_id": "zygisk_sui",
                "name": "Sui",
                "version_name": "v13.6.0",
                "version_code": 13600,
                "enabled": true,
                "pending_reboot": true,
                "remove_marked": false
              }],
              "error": null
            }"#,
        )
        .expect("deserialize module list");
        assert_eq!(list.status, "ok");
        assert!(list.modules[0].pending_reboot);
        assert_eq!(list.modules[0].version_code, Some(13600));

        let install: RootModuleInstallResult = serde_json::from_str(
            r#"{
              "status": "ok",
              "manager": "magisk",
              "exit_code": 0,
              "stdout": "done",
              "stderr": "",
              "error": null
            }"#,
        )
        .expect("deserialize install result");
        assert_eq!(install.exit_code, 0);
        assert_eq!(install.manager.as_deref(), Some("magisk"));
    }

    #[test]
    fn scan_result_deserializes_with_default_diagnostics() {
        let json = r#"
        {
          "inventory": {
            "format": "upgradeall-installed-inventory",
            "version": 1,
            "items": []
          },
          "stats": {
            "total_seen": 3,
            "returned": 1,
            "filtered_system": 1,
            "filtered_self": 1
          }
        }
        "#;

        let result: InstalledInventoryScanResult =
            serde_json::from_str(json).expect("deserialize scan result");

        assert!(result.diagnostics.is_empty());
        assert_eq!(result.stats.total_seen, 3);
        assert_eq!(result.inventory.items, Vec::new());
    }

    #[test]
    fn noop_adapter_reports_unsupported_installed_inventory() {
        let adapter = NoopPlatformAdapter;

        let error = adapter
            .scan_installed_inventory(InstalledInventoryScanOptions::default())
            .expect_err("noop adapter should not scan");

        assert!(matches!(
            error,
            PlatformAdapterError::Unsupported {
                capability: "installed_inventory"
            }
        ));
    }

    #[test]
    fn platform_inventory_json_is_accepted_by_getter_core_autogen_schema() {
        let inventory = InstalledInventory::new(vec![InstalledInventoryItem::AndroidPackage {
            package_name: "org.fdroid.fdroid".to_owned(),
            label: Some("F-Droid".to_owned()),
            version_name: Some("1.20.0".to_owned()),
            version_code: Some(1_020_000),
        }]);
        let json = serde_json::to_string(&inventory).expect("serialize platform inventory");

        let getter_inventory: getter_core::autogen::InstalledInventory =
            serde_json::from_str(&json).expect("getter-core should accept platform inventory");

        getter_core::autogen::validate_installed_inventory(&getter_inventory)
            .expect("inventory format/version should match getter core");
        assert_eq!(getter_inventory.items.len(), 1);
    }
}
