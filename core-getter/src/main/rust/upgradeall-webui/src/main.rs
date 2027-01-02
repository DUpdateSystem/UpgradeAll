//! UpgradeAll Web UI launcher.
//!
//! `webui` serves the bundled Web UI on 127.0.0.1 (default port 6262) with a
//! one-time token and forwards `/rpc` to the core over local IPC.

use serde_json::{json, Value};
use std::io::Write;
use std::net::{IpAddr, SocketAddr, TcpListener};
use std::path::{Path, PathBuf};

pub const DEFAULT_WEBUI_PORT: u16 = 6262;

/// Default getter data dir, identical to the native desktop app's resolution:
/// Windows `%LOCALAPPDATA%\net.xzos.upgradeall\getter`, otherwise
/// `$XDG_DATA_HOME/net.xzos.upgradeall/getter` (default `~/.local/share`).
/// On macOS the bundled app launcher uses `~/Library/Application Support`.
fn default_data_dir() -> PathBuf {
    const APP_ID: &str = "net.xzos.upgradeall";
    if cfg!(windows) {
        let base = std::env::var_os("LOCALAPPDATA")
            .or_else(|| std::env::var_os("APPDATA"))
            .map(PathBuf::from)
            .unwrap_or_else(|| PathBuf::from("."));
        return base.join(APP_ID).join("getter");
    }
    if cfg!(target_os = "macos") {
        if let Some(home) = std::env::var_os("HOME") {
            return PathBuf::from(home)
                .join("Library")
                .join("Application Support")
                .join(APP_ID)
                .join("getter");
        }
    }
    let base = std::env::var_os("XDG_DATA_HOME")
        .filter(|v| !v.is_empty())
        .map(PathBuf::from)
        .or_else(|| std::env::var_os("HOME").map(|h| PathBuf::from(h).join(".local").join("share")))
        .unwrap_or_else(|| PathBuf::from("."));
    base.join(APP_ID).join("getter")
}

#[derive(Debug, Default)]
struct WebuiOptions {
    pub port: Option<u16>,
    pub web_dir: Option<PathBuf>,
    pub no_open: bool,
    pub bind: Option<String>,
    pub expose: bool,
}

fn parse_port(raw: &str, what: &str) -> Result<u16, String> {
    match raw.parse::<u16>() {
        Ok(port) if port != 0 => Ok(port),
        _ => Err(format!(
            "{what} must be a port between 1 and 65535, got {raw:?}"
        )),
    }
}

fn parse_webui_options(args: &[String]) -> Result<WebuiOptions, String> {
    let mut options = WebuiOptions::default();
    let mut index = 0;
    while index < args.len() {
        let arg = args[index].as_str();
        let value = |name: &str| -> Result<String, String> {
            args.get(index + 1)
                .cloned()
                .ok_or_else(|| format!("{name} requires a value"))
        };
        match arg {
            "--port" => {
                options.port = Some(parse_port(&value("--port")?, "--port")?);
                index += 1;
            }
            "--web-dir" => {
                options.web_dir = Some(PathBuf::from(value("--web-dir")?));
                index += 1;
            }
            "--no-open" => options.no_open = true,
            "--bind" => {
                options.bind = Some(value("--bind")?);
                index += 1;
            }
            "--expose" => options.expose = true,
            other => {
                return Err(format!(
                    "unsupported webui option: {other}"
                ))
            }
        }
        index += 1;
    }
    Ok(options)
}

/// Port precedence: `--port`, `UPA_WEBUI_PORT`, persisted `webui_port`, 6262.
fn resolve_port(data_dir: &Path, options: &WebuiOptions) -> Result<u16, String> {
    if let Some(port) = options.port {
        return Ok(port);
    }
    if let Ok(raw) = std::env::var("UPA_WEBUI_PORT") {
        if !raw.trim().is_empty() {
            return parse_port(raw.trim(), "UPA_WEBUI_PORT");
        }
    }
    if let Some(port) = persisted_port(data_dir) {
        return Ok(port);
    }
    Ok(DEFAULT_WEBUI_PORT)
}

fn find_web_dir(explicit: Option<&PathBuf>) -> Result<PathBuf, String> {
    let mut candidates: Vec<PathBuf> = Vec::new();
    if let Some(dir) = explicit {
        candidates.push(dir.clone());
    } else if let Some(dir) = std::env::var_os("UPA_WEBUI_DIR") {
        candidates.push(PathBuf::from(dir));
    } else {
        if let Ok(exe) = std::env::current_exe() {
            if let Some(dir) = exe.parent() {
                candidates.push(dir.join("web"));
                candidates.push(dir.join("webui"));
                if let Some(parent) = dir.parent() {
                    candidates.push(parent.join("web"));
                    candidates.push(parent.join("Resources").join("webui"));
                }
            }
        }
        candidates.push(PathBuf::from("web"));
    }
    candidates
        .iter()
        .find(|dir| dir.join("index.html").is_file())
        .cloned()
        .ok_or_else(|| {
            format!(
                "Web UI files not found (looked for index.html in {}); pass --web-dir <dir>",
                candidates
                    .iter()
                    .map(|c| c.display().to_string())
                    .collect::<Vec<_>>()
                    .join(", ")
            )
        })
}

fn random_token() -> Result<String, String> {
    let mut bytes = [0u8; 32];
    getrandom::fill(&mut bytes).map_err(|e| format!("random token: {e}"))?;
    Ok(bytes.iter().map(|b| format!("{b:02x}")).collect())
}

/// Minimal HTTP GET on loopback returning (status, body).
fn http_get(addr: SocketAddr, path: &str) -> Option<(u16, String)> {
    use std::io::{Read, Write as _};
    let mut stream =
        std::net::TcpStream::connect_timeout(&addr, std::time::Duration::from_secs(2)).ok()?;
    let _ = stream.set_read_timeout(Some(std::time::Duration::from_secs(3)));
    write!(
        stream,
        "GET {path} HTTP/1.1\r\nHost: 127.0.0.1\r\nConnection: close\r\n\r\n"
    )
    .ok()?;
    let mut raw = Vec::new();
    stream.take(2 * 1024 * 1024).read_to_end(&mut raw).ok()?;
    let text = String::from_utf8_lossy(&raw).into_owned();
    let status = text.split_whitespace().nth(1)?.parse::<u16>().ok()?;
    let body = text
        .split_once("\r\n\r\n")
        .map(|(_, b)| b.to_owned())
        .unwrap_or_default();
    Some((status, body))
}

fn open_browser(url: &str) -> bool {
    let result = if cfg!(target_os = "macos") {
        std::process::Command::new("open").arg(url).status()
    } else if cfg!(windows) {
        std::process::Command::new("cmd")
            .args(["/C", "start", "", url])
            .status()
    } else {
        std::process::Command::new("xdg-open").arg(url).status()
    };
    matches!(result, Ok(status) if status.success())
}

fn state_path(data_dir: &Path, port: u16) -> PathBuf {
    data_dir.join(format!("webui-{port}.json"))
}

fn write_state(path: &Path, token: &str, port: u16) -> std::io::Result<()> {
    let body = json!({"pid": std::process::id(), "port": port, "token": token}).to_string();
    #[cfg(unix)]
    {
        use std::os::unix::fs::OpenOptionsExt;
        let mut file = std::fs::OpenOptions::new()
            .write(true)
            .create(true)
            .truncate(true)
            .mode(0o600)
            .open(path)?;
        file.write_all(body.as_bytes())
    }
    #[cfg(not(unix))]
    {
        std::fs::write(path, body)
    }
}

fn read_state_token(path: &Path) -> Option<String> {
    let text = std::fs::read_to_string(path).ok()?;
    let value: Value = serde_json::from_str(&text).ok()?;
    value
        .get("token")
        .and_then(Value::as_str)
        .map(str::to_owned)
}

/// Formats `host` for a URL authority: IPv6 literals must be bracketed.
fn url_host(host: &str) -> String {
    let bare = host.trim_start_matches('[').trim_end_matches(']');
    if bare.contains(':') {
        format!("[{bare}]")
    } else {
        bare.to_owned()
    }
}

fn url_for(host: &str, port: u16, token: Option<&str>) -> String {
    let host = &url_host(host);
    match token {
        Some(token) => format!("http://{host}:{port}/#token={token}"),
        None => format!("http://{host}:{port}/"),
    }
}

fn present(url: &str, no_open: bool, sink: &mut dyn Write) {
    let opened = !no_open && open_browser(url);
    if opened {
        let _ = writeln!(sink, "UpgradeAll Web UI: {url} (opened in your browser)");
    } else {
        let _ = writeln!(sink, "UpgradeAll Web UI: {url}");
    }
    let _ = sink.flush();
}

/// If `port` is served by an UpgradeAll Web UI, open it and return true.
fn reuse_existing(
    data_dir: &Path,
    host: IpAddr,
    port: u16,
    options: &WebuiOptions,
    sink: &mut dyn Write,
) -> bool {
    let probe_ip = if host.is_unspecified() {
        IpAddr::from([127, 0, 0, 1])
    } else {
        host
    };
    let addr = SocketAddr::new(probe_ip, port);
    let Some((status, body)) = http_get(addr, "/") else {
        return false;
    };
    if status != 200 || !body.contains("<title>UpgradeAll</title>") {
        return false;
    }
    let token = read_state_token(&state_path(data_dir, port));
    let url = url_for(&probe_ip.to_string(), port, token.as_deref());
    let _ = writeln!(sink, "UpgradeAll Web UI is already running on port {port}.");
    present(&url, options.no_open, sink);
    true
}

async fn wait_for_shutdown() {
    #[cfg(unix)]
    {
        use tokio::signal::unix::{signal, SignalKind};
        match signal(SignalKind::terminate()) {
            Ok(mut term) => {
                tokio::select! {
                    _ = tokio::signal::ctrl_c() => {}
                    _ = term.recv() => {}
                }
            }
            Err(_) => {
                let _ = tokio::signal::ctrl_c().await;
            }
        }
    }
    #[cfg(windows)]
    {
        use tokio::signal::windows::{ctrl_break, ctrl_c, ctrl_close, ctrl_shutdown};
        let mut brk = ctrl_break().ok();
        let mut close = ctrl_close().ok();
        let mut shutdown = ctrl_shutdown().ok();
        tokio::select! {
            _ = async { match ctrl_c().ok() { Some(mut s) => { s.recv().await; } None => std::future::pending().await } } => {}
            _ = async { match brk.as_mut() { Some(s) => { s.recv().await; } None => std::future::pending().await } } => {}
            _ = async { match close.as_mut() { Some(s) => { s.recv().await; } None => std::future::pending().await } } => {}
            _ = async { match shutdown.as_mut() { Some(s) => { s.recv().await; } None => std::future::pending().await } } => {}
        }
    }
    #[cfg(not(any(unix, windows)))]
    {
        let _ = tokio::signal::ctrl_c().await;
    }
}

fn run_webui(
    data_dir: &Path,
    args: &[String],
    sink: &mut dyn Write,
) -> Result<Value, String> {
    let options = parse_webui_options(args)?;
    std::fs::create_dir_all(data_dir)
        .map_err(|e| format!("failed to create data directory: {e}"))?;
    let port = resolve_port(data_dir, &options)?;
    let host: IpAddr = match (&options.bind, options.expose) {
        (Some(bind), _) => bind
            .parse::<IpAddr>()
            .map_err(|_| format!("--bind must be an IP address, got {bind:?}"))?,
        (None, true) => IpAddr::from([0, 0, 0, 0]),
        (None, false) => IpAddr::from([127, 0, 0, 1]),
    };
    let addr = SocketAddr::new(host, port);
    match TcpListener::bind(addr) {
        Ok(probe) => drop(probe),
        Err(error) if error.kind() == std::io::ErrorKind::AddrInUse => {
            if reuse_existing(data_dir, host, port, &options, sink) {
                return Ok(json!({"reused": true, "port": port}));
            }
            return Err(format!(
                "port {port} is already in use by another program; choose another port with --port <port> or UPA_WEBUI_PORT"
            ));
        }
        Err(error) => return Err(format!("failed to bind {addr}: {error}")),
    }
    let web_dir = find_web_dir(options.web_dir.as_ref())?;
    let token = random_token()?;

    let runtime = tokio::runtime::Builder::new_multi_thread()
        .worker_threads(2)
        .enable_all()
        .build()
        .map_err(|e| e.to_string())?;
    runtime.block_on(async {
        // Attach to the per-device core (spawning it when needed) and keep a
        // session open so the core lives as long as this Web UI server.
        getter_rpc::local_ipc::connect_or_spawn(data_dir, "webui")
            .await
            .map_err(|e| format!("cannot reach the getter daemon: {e}"))?;
        getter_rpc::local_ipc::hold_session(data_dir, "webui");

        let config = getter_rpc::RpcServerConfig {
            bind: addr.to_string(),
            token: Some(token.clone()),
            web_dir: Some(web_dir.clone()),
            forward_rpc_to_daemon: true,
            ..Default::default()
        };
        let handle = getter_rpc::RpcServerHandle::start(config, data_dir.to_path_buf())
            .await
            .map_err(|e| e.to_string())?;
        let bound = handle.local_addr();
        let state = state_path(data_dir, bound.port());
        let _ = write_state(&state, &token, bound.port());
        let url_host = if host.is_unspecified() { "127.0.0.1".to_owned() } else { host.to_string() };
        let url = url_for(&url_host, bound.port(), Some(&token));
        let _ = writeln!(
            sink,
            "UpgradeAll Web UI listening on {bound} (loopback only unless --bind/--expose was given)"
        );
        present(&url, options.no_open, sink);
        let _ = writeln!(sink, "Press Ctrl-C to stop.");
        let _ = sink.flush();
        wait_for_shutdown().await;
        handle.shutdown().await;
        let _ = std::fs::remove_file(&state);
        Ok(json!({"stopped": true, "local_addr": bound.to_string()}))
    })
}

fn persisted_port(data_dir: &Path) -> Option<u16> {
    let text = std::fs::read_to_string(data_dir.join("etc").join("upgradeall").join("webui.conf")).ok()?;
    for line in text.lines() {
        if let Some((key, value)) = line.split_once('=') {
            if key.trim() == "webui_port" {
                return value.trim().parse::<u16>().ok().filter(|port| *port != 0);
            }
        }
    }
    None
}

fn main() {
    let mut args: Vec<String> = std::env::args().skip(1).collect();
    let mut data_dir = None;
    if args.first().map(String::as_str) == Some("webui") {
        args.remove(0);
    }
    if let Some(index) = args.iter().position(|arg| arg == "--data-dir") {
        if index + 1 < args.len() {
            data_dir = Some(PathBuf::from(args.remove(index + 1)));
            args.remove(index);
        }
    }
    let data_dir = data_dir.unwrap_or_else(default_data_dir);
    let mut sink = std::io::stderr();
    match run_webui(&data_dir, &args, &mut sink) {
        Ok(_) => {}
        Err(error) => {
            eprintln!("{error}");
            std::process::exit(1);
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn url_for_brackets_ipv6_hosts() {
        assert_eq!(
            url_for("::1", 6262, Some("abc")),
            "http://[::1]:6262/#token=abc"
        );
        assert_eq!(url_for("[::1]", 6262, None), "http://[::1]:6262/");
        assert_eq!(
            url_for("fd00::5", 7000, Some("t")),
            "http://[fd00::5]:7000/#token=t"
        );
    }

    #[test]
    fn url_for_keeps_ipv4_hosts() {
        assert_eq!(
            url_for("127.0.0.1", 17420, Some("abc")),
            "http://127.0.0.1:17420/#token=abc"
        );
    }
}
