use super::*;
use std::ffi::{c_char, CStr, CString};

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

/// Desktop UI calls are executed by the per-device getter daemon. This process
/// never opens the data directory itself.
fn dispatch(data_dir: &str, method: &str, args_json: &str) -> String {
    let Ok(Value::Object(args)) = serde_json::from_str(args_json) else {
        return invalid(method, "arguments must be a JSON object");
    };
    if args.contains_key("data_dir") {
        return invalid(method, "data_dir is host-owned");
    }
    let dir = Path::new(data_dir);
    getter_rpc::local_ipc::hold_session(dir, "native");
    let request = json!({
        "jsonrpc": "2.0",
        "id": 1,
        "method": "core.bridge",
        "params": {"method": method, "args": Value::Object(args)},
    })
    .to_string();
    match getter_rpc::local_ipc::request_blocking(dir, &request, "native") {
        Ok(response) => {
            let parsed: Value = serde_json::from_str(&response).unwrap_or(Value::Null);
            match parsed.get("result").and_then(Value::as_str) {
                Some(envelope) => envelope.to_owned(),
                None => daemon_unavailable(method, &response),
            }
        }
        Err(error) => daemon_unavailable(method, &error),
    }
}

fn daemon_unavailable(method: &str, detail: &str) -> String {
    let code = if detail.contains("daemon.auto_start is false") {
        "daemon.not_running"
    } else {
        "daemon.unavailable"
    };
    if method == "jsonRpc" {
        json_rpc_error_envelope(-32000, detail)
    } else {
        error_envelope(
            method,
            code,
            "getter daemon is not available",
            Some(detail.to_owned()),
        )
    }
}

#[cfg(test)]
pub(super) mod tests {
    use super::*;

    // The Android release build runs these host tests without building the
    // desktop CLI. Reuse this test executable as an isolated daemon process
    // unless the caller explicitly supplies a getter core executable.
    const TEST_DAEMON_DIR: &str = "UPA_TEST_DAEMON_DIR";

    #[test]
    #[ignore = "subprocess used by the desktop bridge tests"]
    fn desktop_daemon_process() {
        let Some(dir) = std::env::var_os(TEST_DAEMON_DIR) else {
            return;
        };
        std::thread::spawn(|| {
            let mut input = std::io::stdin().lock();
            let _ = std::io::copy(&mut input, &mut std::io::sink());
            std::process::exit(0);
        });
        let runtime = tokio::runtime::Builder::new_multi_thread()
            .worker_threads(2)
            .enable_all()
            .build()
            .unwrap();
        runtime
            .block_on(getter_rpc::local_ipc::run_core(
                PathBuf::from(dir),
                "native",
                false,
            ))
            .expect("test getter daemon failed");
    }

    fn ensure_test_daemon(dir: &Path) {
        static DAEMONS: OnceLock<Mutex<BTreeMap<PathBuf, std::process::Child>>> = OnceLock::new();
        if !dir.is_absolute() {
            return;
        }
        if std::env::var_os("GETTER_CORE_BIN")
            .map(PathBuf::from)
            .is_some_and(|path| path.is_file())
        {
            return;
        }
        let mut daemons = DAEMONS
            .get_or_init(|| Mutex::new(BTreeMap::new()))
            .lock()
            .unwrap_or_else(|e| e.into_inner());
        if daemons.contains_key(dir) {
            return;
        }
        let child = std::process::Command::new(std::env::current_exe().unwrap())
            .args([
                "--exact",
                "desktop::tests::desktop_daemon_process",
                "--ignored",
                "--nocapture",
            ])
            .env(TEST_DAEMON_DIR, dir)
            .stdin(std::process::Stdio::piped())
            .stdout(std::process::Stdio::null())
            .stderr(std::process::Stdio::inherit())
            .spawn()
            .expect("start test getter daemon");
        let child = daemons.entry(dir.to_path_buf()).or_insert(child);
        let runtime = tokio::runtime::Builder::new_current_thread()
            .enable_all()
            .build()
            .unwrap();
        let deadline = std::time::Instant::now() + std::time::Duration::from_secs(30);
        loop {
            if runtime
                .block_on(getter_rpc::local_ipc::connect(dir))
                .is_ok()
            {
                break;
            }
            if let Some(status) = child.try_wait().unwrap() {
                panic!("test getter daemon exited before startup: {status}");
            }
            assert!(
                std::time::Instant::now() < deadline,
                "timed out starting test getter daemon"
            );
            std::thread::sleep(std::time::Duration::from_millis(10));
        }
    }

    pub(crate) fn call(dir: &Path, method: &str, args: Value) -> Value {
        ensure_test_daemon(dir);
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
        // The runtime lives in the getter daemon, not in this process.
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
