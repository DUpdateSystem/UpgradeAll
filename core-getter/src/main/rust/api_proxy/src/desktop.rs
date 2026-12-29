use super::*;
use std::ffi::{c_char, CStr, CString};
use upgradeall_platform_adapter::{
    InstalledInventory, InstalledInventoryScanResult, InstalledInventoryScanStats,
};

/// # Safety
/// Each non-null argument must point to a NUL-terminated UTF-8 string valid
/// throughout this call. Release the returned string once with `upa_free`.
#[no_mangle]
pub unsafe extern "C" fn upa_call(
    data_dir: *const c_char,
    method: *const c_char,
    args_json: *const c_char,
) -> *mut c_char {
    let response = std::panic::catch_unwind(|| {
        let utf8 = |ptr: *const c_char| {
            if ptr.is_null() {
                return None;
            }
            unsafe { CStr::from_ptr(ptr) }.to_str().ok()
        };
        let method = utf8(method).unwrap_or("");
        match (utf8(data_dir), utf8(args_json)) {
            (Some(dir), Some(args)) if Path::new(dir).is_absolute() && !method.is_empty() => {
                dispatch(dir, method, args)
            }
            _ => invalid(
                method,
                "expected absolute data_dir, method and UTF-8 arguments",
            ),
        }
    })
    .unwrap_or_else(|_| error_envelope("bridge", "bridge.panic", "Getter bridge panicked", None));
    // All responses are JSON, so embedded NULs are escaped.
    CString::new(response).map_or(std::ptr::null_mut(), CString::into_raw)
}

/// # Safety
/// `response` must be null or an unmodified, not-yet-freed `upa_call` result.
#[no_mangle]
pub unsafe extern "C" fn upa_free(response: *mut c_char) {
    if !response.is_null() {
        drop(unsafe { CString::from_raw(response) });
    }
}

fn invalid(method: &str, message: &str) -> String {
    if method == "jsonRpc" {
        json_rpc_error_envelope(-32602, message)
    } else {
        operation_error_envelope(
            method,
            BridgeOperationError::InvalidRequest(message.to_owned()),
        )
    }
}

fn dispatch(data_dir: &str, method: &str, args_json: &str) -> String {
    let Ok(Value::Object(mut args)) = serde_json::from_str(args_json) else {
        return invalid(method, "arguments must be a JSON object");
    };
    if args.contains_key("data_dir") {
        return invalid(method, "data_dir is host-owned");
    }
    if method == "jsonRpc" {
        return match args.get("request").and_then(Value::as_str) {
            Some(request) => json_rpc_at(Path::new(data_dir), request),
            None => invalid(method, "request must be a JSON-RPC string"),
        };
    }
    if method == "applyGithubAutogen" {
        let Some(Value::String(preview)) = args.remove("preview_json") else {
            return invalid(method, "preview_json is required");
        };
        let Ok(preview) = serde_json::from_str(&preview) else {
            return invalid(method, "invalid preview_json");
        };
        args.insert("preview".into(), preview);
    }
    args.insert("data_dir".into(), json!(data_dir));
    let request = Value::Object(args).to_string();
    let (command, result) = match method {
        "startup" => (
            "startup",
            startup_operation_with_scanner(&request, |_| {
                Ok(InstalledInventoryScanResult {
                    inventory: InstalledInventory::new(vec![]),
                    stats: InstalledInventoryScanStats {
                        total_seen: 0,
                        returned: 0,
                        filtered_system: 0,
                        filtered_self: 0,
                    },
                    diagnostics: vec![],
                })
            }),
        ),
        "readOperation" => ("read operation", read_operation(request)),
        "runtimeOperation" => ("runtime operation", runtime_operation(request)),
        "drainRuntimeNotifications" => {
            ("runtime notifications drain", drain_runtime_notifications())
        }
        "previewGithubAutogen" => ("autogen github preview", preview_github_autogen(&request)),
        "applyGithubAutogen" => ("autogen github apply", apply_github_autogen(&request)),
        _ => {
            return error_envelope(
                method,
                "bridge.unavailable",
                "Getter method unavailable on Linux",
                None,
            )
        }
    };
    match result {
        Ok(data) => success_envelope(command, data),
        Err(error) => operation_error_envelope(command, error),
    }
}

#[cfg(test)]
pub(super) mod tests {
    use super::*;

    pub(crate) fn call(dir: &Path, method: &str, args: Value) -> Value {
        let dir = CString::new(dir.to_str().unwrap()).unwrap();
        let method = CString::new(method).unwrap();
        let args = CString::new(args.to_string()).unwrap();
        unsafe {
            let ptr = upa_call(dir.as_ptr(), method.as_ptr(), args.as_ptr());
            assert!(!ptr.is_null());
            let response = serde_json::from_slice(CStr::from_ptr(ptr).to_bytes());
            upa_free(ptr);
            response.unwrap()
        }
    }

    #[test]
    fn startup_and_read_use_host_directory_without_android_inventory() {
        let temp = tempfile::tempdir().unwrap();
        let dir = temp.path().join("数据 ");
        let snapshot = call(
            &dir,
            "startup",
            json!({"scan_options": {
                "include_system_apps": false, "include_self": false
            }}),
        );
        assert_eq!(snapshot["ok"], true, "{snapshot}");
        let data = &snapshot["data"];
        assert_eq!(data["bootstrap"]["data_dir"], json!(dir));
        assert_eq!(data["apps"], json!([]));
        assert_eq!(data["platform"]["inventory_scan"]["stats"]["returned"], 0);
        let read = call(
            &dir,
            "readOperation",
            json!({"operation":"repository_list", "payload":{}}),
        );
        assert!(read["data"]["repositories"].is_array(), "{read}");
        let request = json!({
            "jsonrpc": "2.0", "id": 7, "method": "permissions.list", "params": {}
        });
        let rpc = call(&dir, "jsonRpc", json!({"request": request.to_string()}));
        assert_eq!(rpc["jsonrpc"], "2.0");
        assert_eq!(rpc["id"], 7);
        assert!(Path::new(rpc["result"]["path"].as_str().unwrap()).starts_with(&dir));
    }

    #[test]
    fn task_list_uses_process_runtime() {
        let temp = tempfile::tempdir().unwrap();
        let response = call(
            temp.path(),
            "runtimeOperation",
            json!({"operation":"task_list", "payload":{}}),
        );
        assert_eq!(
            response,
            json!({"ok":true,"command":"runtime operation","warnings":[],"data":{"tasks":[]}})
        );
        assert!(GETTER_RUNTIME.get().is_some());
    }

    #[test]
    fn github_autogen_accepts_dart_preview_json_and_package_ids() {
        let temp = tempfile::tempdir().unwrap();
        let dir = temp.path();
        crate::tests::cache_github_releases(dir);
        let preview = call(
            dir,
            "previewGithubAutogen",
            json!({
                "owner":"DUpdateSystem", "repo":"UpgradeAll", "android_package":"net.xzos.upgradeall"
            }),
        );
        assert_eq!(preview["data"]["source"], "cache", "{preview}");
        let applied = call(
            dir,
            "applyGithubAutogen",
            json!({
                "preview_json": preview["data"].to_string(),
                "acceptance": {"mode":"packages", "package_ids":[preview["data"]["candidates"][0]["package_id"]]}
            }),
        );
        assert_eq!(applied["data"]["applied_count"], 1, "{applied}");
    }

    #[test]
    fn null_and_invalid_utf8_are_rejected_at_the_boundary() {
        unsafe {
            upa_free(std::ptr::null_mut());
            for args in [std::ptr::null(), c"\xff".as_ptr()] {
                let ptr = upa_call(c"/".as_ptr(), c"readOperation".as_ptr(), args);
                assert!(!ptr.is_null());
                let response: Value =
                    serde_json::from_slice(CStr::from_ptr(ptr).to_bytes()).unwrap();
                upa_free(ptr);
                assert_eq!(response["error"]["code"], "bridge.invalid_request");
            }
        }
    }

    #[test]
    fn unavailable_and_invalid_calls_return_errors() {
        let temp = tempfile::tempdir().unwrap();
        let dir = temp.path();
        let missing = call(dir, "previewInstalledAutogen", json!({}));
        assert_eq!(missing["ok"], false);
        assert_eq!(missing["error"]["code"], "bridge.unavailable");
        let other = dir.join("other");
        for response in [
            call(dir, "startup", json!({"data_dir":other})),
            call(Path::new("relative"), "startup", json!({})),
            call(dir, "startup", json!([])),
            call(dir, "applyGithubAutogen", json!({"preview_json":"{"})),
        ] {
            assert_eq!(response["error"]["code"], "bridge.invalid_request");
        }
        assert!(!other.exists());
        assert_eq!(call(dir, "jsonRpc", json!({}))["error"]["code"], -32602);
    }
}
