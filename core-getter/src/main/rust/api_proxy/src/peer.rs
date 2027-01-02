//! Trusted Android launcher only. No JNI command, Dart method or RPC starts a host.
use getter::{
    operations::local_settings::{Error, KeyProtector},
    rpc::pairing::{transport::Socket, Incoming, LocalHost},
};
use std::{future::Future, io, num::NonZeroUsize, path::Path, sync::Arc, time::Duration};
use upgradeall_platform_adapter::android::transform_peer_key;

struct Keystore(String);

impl KeyProtector for Keystore {
    fn seal_new(&self, pkcs8: &[u8]) -> io::Result<Vec<u8>> {
        transform_peer_key(&self.0, true, pkcs8).map_err(io::Error::other)
    }

    fn open(&self, sealed: &[u8]) -> io::Result<Vec<u8>> {
        transform_peer_key(&self.0, false, sealed).map_err(io::Error::other)
    }
}

/// Install one protected owner after JVM initialization. Outbound contacts, the
/// background 30s saved-peer retry queue, and `Incoming::accept_session` streams
/// are all served by `PeerSessions` (heartbeat + `PermissionSync`). The launcher
/// supplies the transport and calls `stop_peer_host` at shutdown. Activity and
/// worker startup do not call this.
pub fn start<S, D>(
    dir: &Path,
    runtime: tokio::runtime::Runtime,
    limit: NonZeroUsize,
    dial_timeout: Duration,
    dial: impl Fn(String) -> D + Send + Sync + 'static,
) -> Option<Incoming>
where
    S: Socket + 'static,
    D: Future<Output = Result<S, Error>> + Send + 'static,
{
    let vault = Arc::new(Keystore(dir.to_str()?.to_owned()));
    let host =
        LocalHost::protected_sessions(dir, runtime, limit, dial_timeout, vault, dial).ok()?;
    let incoming = host.incoming();
    super::install_host(Some(host)).then_some(incoming)
}
