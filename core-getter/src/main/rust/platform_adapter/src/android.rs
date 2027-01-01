//! Android runtime plumbing for Rust-active platform calls.
//!
//! This follows the same shape as rustls-platform-verifier: the Rust native
//! entrypoint initializes JVM/context/classloader handles once, then Rust code
//! can attach a thread and call app classes through the app classloader.

use crate::{
    InstalledInventoryScanOptions, InstalledInventoryScanResult, PlatformAdapter,
    PlatformAdapterError, RootDetectResult, RootModuleInstallResult, RootModuleListResult,
    SecretBridgeError, SECRET_BRIDGE_RESULT_FALSE, SECRET_BRIDGE_RESULT_INVALID_REF,
    SECRET_BRIDGE_RESULT_OK, SECRET_BRIDGE_RESULT_TRUE, SECRET_BRIDGE_RESULT_UNAVAILABLE,
};
use jni::objects::{GlobalRef, JClass, JObject, JString, JValue};
use jni::{JNIEnv, JavaVM};
use once_cell::sync::OnceCell;
use serde_json::json;

static RUNTIME: OnceCell<AndroidRuntime> = OnceCell::new();
const INSTALLED_INVENTORY_PROVIDER_CLASS: &str =
    "net.xzos.upgradeall.getter.platform.InstalledInventoryProvider";
const SECRET_STORE_BRIDGE_CLASS: &str = "net.xzos.upgradeall.getter.platform.SecretStoreBridge";
const GOOGLE_PLAY_BRIDGE_CLASS: &str = "net.xzos.upgradeall.getter.platform.GooglePlayBridge";
const ROOT_MODULES_BRIDGE_CLASS: &str = "net.xzos.upgradeall.getter.platform.RootModulesBridge";

struct AndroidRuntime {
    java_vm: JavaVM,
    application_context: GlobalRef,
    class_loader: GlobalRef,
}

/// Initialize Android platform access from a JNI entrypoint.
///
/// `context` should be an Android `Context`. The function stores
/// `context.getApplicationContext()` and its class loader as global refs. It is
/// idempotent for the lifetime of the process.
pub fn init_with_env(
    env: &mut JNIEnv<'_>,
    context: JObject<'_>,
) -> Result<(), PlatformAdapterError> {
    RUNTIME
        .get_or_try_init(|| runtime_from_env(env, context))
        .map(|_| ())
}

fn runtime_from_env(
    env: &mut JNIEnv<'_>,
    context: JObject<'_>,
) -> Result<AndroidRuntime, PlatformAdapterError> {
    let java_vm = env
        .get_java_vm()
        .map_err(|error| PlatformAdapterError::Jni(error.to_string()))?;

    let application_context = env
        .call_method(
            &context,
            "getApplicationContext",
            "()Landroid/content/Context;",
            &[],
        )
        .and_then(|value| value.l())
        .map_err(|error| PlatformAdapterError::Jni(error.to_string()))?;
    let application_context = if application_context.is_null() {
        env.new_global_ref(&context)
    } else {
        env.new_global_ref(&application_context)
    }
    .map_err(|error| PlatformAdapterError::Jni(error.to_string()))?;

    let class_loader = env
        .call_method(
            application_context.as_obj(),
            "getClassLoader",
            "()Ljava/lang/ClassLoader;",
            &[],
        )
        .and_then(|value| value.l())
        .map_err(|error| PlatformAdapterError::Jni(error.to_string()))?;
    let class_loader = env
        .new_global_ref(&class_loader)
        .map_err(|error| PlatformAdapterError::Jni(error.to_string()))?;

    Ok(AndroidRuntime {
        java_vm,
        application_context,
        class_loader,
    })
}

/// Android implementation of platform capabilities.
#[derive(Debug, Default)]
pub struct AndroidPlatformAdapter;

impl PlatformAdapter for AndroidPlatformAdapter {
    fn scan_installed_inventory(
        &self,
        options: InstalledInventoryScanOptions,
    ) -> Result<InstalledInventoryScanResult, PlatformAdapterError> {
        let options_json = serde_json::to_string(&options).map_err(|error| {
            PlatformAdapterError::MalformedResponse(format!(
                "failed to encode scan options for Android provider: {error}"
            ))
        })?;

        with_attached_env(|env, runtime| {
            let provider_class = JClass::from(load_class(
                env,
                runtime,
                INSTALLED_INVENTORY_PROVIDER_CLASS,
            )?);
            let context = env
                .new_local_ref(runtime.application_context.as_obj())
                .map_err(|error| PlatformAdapterError::Jni(error.to_string()))?;
            let options_json = env
                .new_string(options_json)
                .map_err(|error| PlatformAdapterError::Jni(error.to_string()))?;
            let options_json = JObject::from(options_json);

            let result = env
                .call_static_method(
                    provider_class,
                    "scanInstalledInventory",
                    "(Landroid/content/Context;Ljava/lang/String;)Ljava/lang/String;",
                    &[JValue::Object(&context), JValue::Object(&options_json)],
                )
                .and_then(|value| value.l())
                .map_err(|error| {
                    clear_pending_exception(env);
                    PlatformAdapterError::Jni(error.to_string())
                })?;
            let result_json = java_string(env, result)?;

            serde_json::from_str(&result_json).map_err(|error| {
                PlatformAdapterError::MalformedResponse(format!(
                    "Android installed inventory provider returned invalid JSON: {error}"
                ))
            })
        })
    }
}

/// Called only by the embedded peer host. Keep key bytes out of strings and JSON.
pub fn transform_peer_key(
    directory: &str,
    create: bool,
    input: &[u8],
) -> Result<Vec<u8>, PlatformAdapterError> {
    use jni::objects::JByteArray;
    with_attached_env(|env, runtime| {
        env.with_local_frame(8, |env| -> jni::errors::Result<_> {
            let class = load_class(
                env,
                runtime,
                "net.xzos.upgradeall.getter.platform.PeerKeyStore",
            )
            .map_err(|_| jni::errors::Error::JavaException)?;
            let dir = env.new_string(directory)?;
            let bytes = env.byte_array_from_slice(input)?;
            let output = env
                .call_static_method(
                    JClass::from(class),
                    "transform",
                    "(Landroid/content/Context;Ljava/lang/String;Z[B)[B",
                    &[
                        JValue::Object(runtime.application_context.as_obj()),
                        JValue::Object(&dir),
                        JValue::Bool(create.into()),
                        JValue::Object(&bytes),
                    ],
                )?
                .l()?;
            let output = JByteArray::from(output);
            let result = env.convert_byte_array(&output)?;
            if !create {
                env.set_byte_array_region(&output, 0, &vec![0; result.len()])?;
            }
            Ok(result)
        })
        .map_err(|_| {
            clear_pending_exception(env);
            PlatformAdapterError::Jni("peer identity unavailable".into())
        })
    })
}

pub fn secret_store_is_registered() -> bool {
    with_attached_env(|env, runtime| {
        let bridge_class = JClass::from(load_class(env, runtime, SECRET_STORE_BRIDGE_CLASS)?);
        let registered = env
            .call_static_method(bridge_class, "isRegistered", "()Z", &[])
            .and_then(|value| value.z())
            .map_err(|error| {
                clear_pending_exception(env);
                PlatformAdapterError::Jni(error.to_string())
            })?;
        Ok(registered)
    })
    .unwrap_or(false)
}

pub fn secret_store_has(secret_ref: &str) -> Result<bool, SecretBridgeError> {
    let code = with_attached_env(|env, runtime| {
        let bridge_class = JClass::from(load_class(env, runtime, SECRET_STORE_BRIDGE_CLASS)?);
        let ref_obj = JObject::from(
            env.new_string(secret_ref)
                .map_err(|error| PlatformAdapterError::Jni(error.to_string()))?,
        );
        env.call_static_method(
            bridge_class,
            "has",
            "(Ljava/lang/String;)I",
            &[JValue::Object(&ref_obj)],
        )
        .and_then(|value| value.i())
        .map_err(|error| {
            clear_pending_exception(env);
            PlatformAdapterError::Jni(error.to_string())
        })
    })
    .map_err(|error| SecretBridgeError::Unavailable(error.to_string()))?;

    match code {
        SECRET_BRIDGE_RESULT_TRUE => Ok(true),
        SECRET_BRIDGE_RESULT_FALSE => Ok(false),
        SECRET_BRIDGE_RESULT_INVALID_REF => Err(SecretBridgeError::InvalidRef),
        SECRET_BRIDGE_RESULT_UNAVAILABLE => {
            Err(SecretBridgeError::Unavailable("not registered".to_owned()))
        }
        _ => Err(SecretBridgeError::Unavailable(
            "store read failed".to_owned(),
        )),
    }
}

pub fn secret_store_put(secret_ref: &str, value: &str) -> Result<(), SecretBridgeError> {
    let code = with_attached_env(|env, runtime| {
        let bridge_class = JClass::from(load_class(env, runtime, SECRET_STORE_BRIDGE_CLASS)?);
        let ref_obj = JObject::from(
            env.new_string(secret_ref)
                .map_err(|error| PlatformAdapterError::Jni(error.to_string()))?,
        );
        let val_obj = JObject::from(
            env.new_string(value)
                .map_err(|error| PlatformAdapterError::Jni(error.to_string()))?,
        );
        env.call_static_method(
            bridge_class,
            "put",
            "(Ljava/lang/String;Ljava/lang/String;)I",
            &[JValue::Object(&ref_obj), JValue::Object(&val_obj)],
        )
        .and_then(|res| res.i())
        .map_err(|error| {
            clear_pending_exception(env);
            PlatformAdapterError::Jni(error.to_string())
        })
    })
    .map_err(|_| SecretBridgeError::Unavailable("JNI call failed".to_owned()))?;

    match code {
        SECRET_BRIDGE_RESULT_OK => Ok(()),
        SECRET_BRIDGE_RESULT_INVALID_REF => Err(SecretBridgeError::InvalidRef),
        SECRET_BRIDGE_RESULT_UNAVAILABLE => {
            Err(SecretBridgeError::Unavailable("not registered".to_owned()))
        }
        _ => Err(SecretBridgeError::Unavailable(
            "store write failed".to_owned(),
        )),
    }
}

pub fn secret_store_delete(secret_ref: &str) -> Result<bool, SecretBridgeError> {
    let code = with_attached_env(|env, runtime| {
        let bridge_class = JClass::from(load_class(env, runtime, SECRET_STORE_BRIDGE_CLASS)?);
        let ref_obj = JObject::from(
            env.new_string(secret_ref)
                .map_err(|error| PlatformAdapterError::Jni(error.to_string()))?,
        );
        env.call_static_method(
            bridge_class,
            "delete",
            "(Ljava/lang/String;)I",
            &[JValue::Object(&ref_obj)],
        )
        .and_then(|value| value.i())
        .map_err(|error| {
            clear_pending_exception(env);
            PlatformAdapterError::Jni(error.to_string())
        })
    })
    .map_err(|error| SecretBridgeError::Unavailable(error.to_string()))?;

    match code {
        SECRET_BRIDGE_RESULT_TRUE => Ok(true),
        SECRET_BRIDGE_RESULT_FALSE => Ok(false),
        SECRET_BRIDGE_RESULT_INVALID_REF => Err(SecretBridgeError::InvalidRef),
        SECRET_BRIDGE_RESULT_UNAVAILABLE => {
            Err(SecretBridgeError::Unavailable("not registered".to_owned()))
        }
        _ => Err(SecretBridgeError::Unavailable(
            "store delete failed".to_owned(),
        )),
    }
}

/// Host-only secret read across JNI. Returned value must never be logged or
/// passed to Lua or RPC responses.
pub fn secret_store_get_for_host(secret_ref: &str) -> Result<Option<String>, SecretBridgeError> {
    with_attached_env(|env, runtime| {
        let bridge_class = JClass::from(load_class(env, runtime, SECRET_STORE_BRIDGE_CLASS)?);
        let ref_obj = JObject::from(
            env.new_string(secret_ref)
                .map_err(|error| PlatformAdapterError::Jni(error.to_string()))?,
        );
        let result = env
            .call_static_method(
                bridge_class,
                "getForHost",
                "(Ljava/lang/String;)Ljava/lang/String;",
                &[JValue::Object(&ref_obj)],
            )
            .and_then(|value| value.l())
            .map_err(|error| {
                clear_pending_exception(env);
                PlatformAdapterError::Jni(error.to_string())
            })?;
        if result.is_null() {
            return Ok(None);
        }
        java_string(env, result).map(Some)
    })
    .map_err(|_| SecretBridgeError::Unavailable("JNI call failed".to_owned()))
}

pub fn google_play_is_available() -> bool {
    with_attached_env(|env, runtime| {
        let bridge_class = JClass::from(load_class(env, runtime, GOOGLE_PLAY_BRIDGE_CLASS)?);
        let available = env
            .call_static_method(bridge_class, "isAvailable", "()Z", &[])
            .and_then(|value| value.z())
            .map_err(|error| {
                clear_pending_exception(env);
                PlatformAdapterError::Jni(error.to_string())
            })?;
        Ok(available)
    })
    .unwrap_or(false)
}

pub fn google_play_probe_anonymous() -> Result<String, PlatformAdapterError> {
    call_static_string_no_arg(GOOGLE_PLAY_BRIDGE_CLASS, "probeAnonymous")
}

pub fn google_play_fetch_release(request_json: &str) -> Result<String, PlatformAdapterError> {
    call_static_string_one_arg(GOOGLE_PLAY_BRIDGE_CLASS, "fetchRelease", request_json)
}

pub fn root_modules_detect(force_refresh: bool) -> Result<RootDetectResult, PlatformAdapterError> {
    let method = if force_refresh {
        "detectForce"
    } else {
        "detect"
    };
    let raw = call_static_string_no_arg(ROOT_MODULES_BRIDGE_CLASS, method)?;
    serde_json::from_str(&raw).map_err(|error| {
        PlatformAdapterError::MalformedResponse(format!(
            "Android root modules bridge returned invalid detect JSON: {error}"
        ))
    })
}

pub fn root_modules_list() -> Result<RootModuleListResult, PlatformAdapterError> {
    let raw = call_static_string_no_arg(ROOT_MODULES_BRIDGE_CLASS, "listModules")?;
    serde_json::from_str(&raw).map_err(|error| {
        PlatformAdapterError::MalformedResponse(format!(
            "Android root modules bridge returned invalid module list JSON: {error}"
        ))
    })
}

pub fn root_modules_install(
    zip_path: &str,
    manager: Option<&str>,
) -> Result<RootModuleInstallResult, PlatformAdapterError> {
    let payload = json!({
        "zip_path": zip_path,
        "manager": manager,
    })
    .to_string();
    let raw = call_static_string_one_arg(ROOT_MODULES_BRIDGE_CLASS, "installModule", &payload)?;
    serde_json::from_str(&raw).map_err(|error| {
        PlatformAdapterError::MalformedResponse(format!(
            "Android root modules bridge returned invalid install JSON: {error}"
        ))
    })
}

fn call_static_string_no_arg(
    class_name: &str,
    method_name: &str,
) -> Result<String, PlatformAdapterError> {
    with_attached_env(|env, runtime| {
        let class = JClass::from(load_class(env, runtime, class_name)?);
        let result = env
            .call_static_method(class, method_name, "()Ljava/lang/String;", &[])
            .and_then(|value| value.l())
            .map_err(|error| {
                clear_pending_exception(env);
                PlatformAdapterError::Jni(error.to_string())
            })?;
        java_string(env, result)
    })
}

fn call_static_string_one_arg(
    class_name: &str,
    method_name: &str,
    arg: &str,
) -> Result<String, PlatformAdapterError> {
    with_attached_env(|env, runtime| {
        let class = JClass::from(load_class(env, runtime, class_name)?);
        let arg_obj = JObject::from(
            env.new_string(arg)
                .map_err(|error| PlatformAdapterError::Jni(error.to_string()))?,
        );
        let result = env
            .call_static_method(
                class,
                method_name,
                "(Ljava/lang/String;)Ljava/lang/String;",
                &[JValue::Object(&arg_obj)],
            )
            .and_then(|value| value.l())
            .map_err(|error| {
                clear_pending_exception(env);
                PlatformAdapterError::Jni(error.to_string())
            })?;
        java_string(env, result)
    })
}

fn clear_pending_exception(env: &mut JNIEnv<'_>) {
    if matches!(env.exception_check(), Ok(true)) {
        let _ = env.exception_clear();
    }
}

fn with_attached_env<T>(
    f: impl FnOnce(&mut JNIEnv<'_>, &AndroidRuntime) -> Result<T, PlatformAdapterError>,
) -> Result<T, PlatformAdapterError> {
    let runtime = RUNTIME.get().ok_or(PlatformAdapterError::NotInitialized)?;
    let mut env = runtime
        .java_vm
        .attach_current_thread()
        .map_err(|error| PlatformAdapterError::Jni(error.to_string()))?;

    f(&mut env, runtime)
}

/// Load an application class with the app classloader instead of `FindClass`.
fn load_class<'local>(
    env: &mut JNIEnv<'local>,
    runtime: &AndroidRuntime,
    binary_name: &str,
) -> Result<JObject<'local>, PlatformAdapterError> {
    let name = env
        .new_string(binary_name)
        .map_err(|error| PlatformAdapterError::Jni(error.to_string()))?;
    let class = env
        .call_method(
            runtime.class_loader.as_obj(),
            "loadClass",
            "(Ljava/lang/String;)Ljava/lang/Class;",
            &[jni::objects::JValue::Object(&JObject::from(name))],
        )
        .and_then(|value| value.l())
        .map_err(|error| {
            clear_pending_exception(env);
            PlatformAdapterError::Jni(error.to_string())
        })?;
    Ok(class)
}

/// Convert a Java string into a Rust string.
fn java_string(env: &mut JNIEnv<'_>, value: JObject<'_>) -> Result<String, PlatformAdapterError> {
    if value.is_null() {
        return Ok(String::new());
    }
    let value = JString::from(value);
    env.get_string(&value)
        .map(|value| value.into())
        .map_err(|error| PlatformAdapterError::Jni(error.to_string()))
}
