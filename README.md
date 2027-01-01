English | [简体中文](./source/RDME_zh.md)
<p align="center">
<img src="./source/icon.svg" height="80"/>
</p>

<div align="center">

# UpgradeAll

[![GitHub release (latest by date)](https://img.shields.io/github/v/release/DUpdateSystem/UpgradeAll)](https://github.com/DUpdateSystem/UpgradeAll/releases) ![GitHub Release Date](https://img.shields.io/github/release-date/DUpdateSystem/UpgradeAll) ![GitHub All Releases](https://img.shields.io/github/downloads/DUpdateSystem/UpgradeAll/total) ![Android Version](https://img.shields.io/badge/Android-5.0%2B-brightgreen) ![License](https://img.shields.io/github/license/DUpdateSystem/UpgradeAll)
<br><br>
Check updates for Android apps, Magisk modules and more!
<br><br>
[![Android and Linux Release](https://github.com/DUpdateSystem/UpgradeAll/actions/workflows/release.yml/badge.svg)](https://github.com/DUpdateSystem/UpgradeAll/actions/workflows/release.yml)
[![Weblate](https://hosted.weblate.org/widgets/upgradeall/-/upgradeall/svg-badge.svg)](https://hosted.weblate.org/projects/upgradeall/)

</div>

---

`UpgradeAll` is a free and open source software which simplifies the process of finding updates for Android apps (even if you didn't install them), Magisk modules and more. The main focus is on speed and ease of use, which is widely appreciated by users.


## 📚 Table of Contents
- [🙌 Let's get started](#-lets-get-started)
- [🎈 Features](#-features)
- [❓ FAQ](#-faq)
- [💬 Communication Groups](#-communication-groups)
- [📃 Developer Documentation](#-developer-documentation)
- [😊 Acknowledgements](#-acknowledgements)
- [♾️ App sources](#%EF%B8%8F-app-sources)
- [🌐 Language Support](#-language-support)
  - [ℹ️ How to translate](#ℹ%EF%B8%8F-how-to-translate-upgradeall-to-your-language)
- [📖 License](#-license)
- [⚖️ Legal Notices](#%EF%B8%8F-legal-notices)
- [🧩 Screenshot](#-screenshot)


## 🙌 Let's get started
[<img src="https://img.shields.io/badge/Get-Github-black?style=for-the-badge&logo=github" alt="Get it on Github" height="30">](https://github.com/DUpdateSystem/UpgradeAll/releases)
[<img src="https://img.shields.io/badge/Get-FDroid-blue?style=for-the-badge&logo=fdroid" alt="Get it on F-Droid" height="30">](https://f-droid.org/packages/net.xzos.upgradeall)
[<img src="https://img.shields.io/badge/Get-Telegram-2CA5E0?style=for-the-badge&logo=telegram" alt="Get it on Coolapk" height="30">](https://t.me/upallci)

1. If you want to install `UpgradeAll`, first select a channel from above, find the latest version, download and install it.

2. Then open it, find app sources u need on `App Hub` page and switch them on.

3. After selecting the sources you want to use, return to Home page, go to `Discover` page and wait a moment, then find / search for the apps / modules you need.

4. Now, return to Home page and go to `Apps` page, you can see all the updates of your installed / added apps / modules.

- **The App market mode will automatically check upon open for updates of your installed apps**

- You can also visit [here](https://github.com/DUpdateSystem/UpgradeAll/wiki) for a more detailed graphic tutorial.


## 🎈 Features
- Get updates from multiple sources.
- Download files with external downloader.
- Highly customizable rules.
- Modern and clean design.
- Support Android 5.0 to 12L (Android 12L not tested).


## 🖥️ Desktop self-install and package managers

The Linux AppImage and Windows builds track UpgradeAll itself with one unified cross-platform rule and can install or update that copy.

If UpgradeAll was installed by an external package manager (for example a distribution or user package manager), set the environment variable `UPGRADEALL_DISABLE_SELF_INSTALL` to `1`, `true` or `yes` (case-insensitive) before starting it:

```sh
UPGRADEALL_DISABLE_SELF_INSTALL=1 ./UpgradeAll-x86_64.AppImage
```

With this variable set:

- UpgradeAll still checks for updates to itself and shows available updates as usual.
- The startup prompt that offers to install UpgradeAll is not shown.
- Self-install and self-update (overwrite) buttons are shown disabled, with a tooltip explaining that an external package manager manages this copy. A tracked item counts as UpgradeAll itself when its target path resolves to the running executable or AppImage (symbolic links resolved, case-insensitive on Windows), whatever the entry is named.
- The install and overwrite code paths refuse to replace the running copy.


## 🖥️ Desktop and Web UI

On Linux and Windows, the desktop app does not open the getter data directory itself. It connects to the per-device **getter daemon**, which owns the data and handles every client (the desktop app, the Web UI and the `getter` CLI). The desktop packages ship `getter-cli` next to the app so the daemon can be started.

- **Automatically start getter** (Settings, on by default) is getter's own `daemon.auto_start` setting, stored in `etc/getter/daemon.conf` in the getter data directory. The same value can be read and changed with `getter config get daemon.auto_start` and `getter config set daemon.auto_start false`.
- When automatic start is off and no daemon is running, the app shows **getter background service is not running** with a **Start once** button. You can also run `getter daemon` yourself, or keep it running with a service manager such as systemd or launchd. A daemon started this way stays in the foreground and stops on SIGTERM or Ctrl-C.
- **Web UI port** (Settings, default 6262) is saved as `webui_port` in `etc/upgradeall/webui.conf` and used by the Web UI launcher.

### Web UI packages

Release builds include standalone Web UI packages: `UpgradeAll-webui-linux-x86_64.tar.xz`, `UpgradeAll-webui-linux-aarch64.tar.xz`, `UpgradeAll-webui-windows-x86_64.zip`, `UpgradeAll-webui-windows-arm64.zip`, `UpgradeAll-webui-macos-arm64.tar.xz`, `UpgradeAll-webui-macos-x86_64.tar.xz`, `UpgradeAll-webui-freebsd-x86_64.tar.xz` and `UpgradeAll-webui-freebsd-aarch64.tar.xz`. Each archive contains `upgradeall-webui`, `getter-cli` and the `web/` files.

```sh
tar -xJf UpgradeAll-webui-linux-x86_64.tar.xz   # Windows: unzip the .zip
cd UpgradeAll-webui-linux-x86_64
./upgradeall-webui
```

`upgradeall-webui` serves the Web UI on `http://127.0.0.1:6262` with a one-time token and opens it in your browser. It connects to the getter daemon, starting one with the bundled `getter-cli` when needed and allowed. The port is chosen in this order: `--port <port>`, the `UPA_WEBUI_PORT` environment variable, the saved `webui_port`, then 6262. Other options: `--web-dir <dir>`, `--data-dir <dir>`, `--no-open`, `--bind <ip>` and `--expose`.

### Web UI container

Multi-architecture images (`linux/amd64`, `linux/arm64`, `linux/riscv64`) are published to GitHub Container Registry on every push to `master` and for every version tag.

```sh
docker run -d --name upgradeall-webui \
  -p 127.0.0.1:6262:6262 \
  -v upgradeall-data:/data \
  ghcr.io/dupdatesystem/upgradeall-webui:latest
docker logs upgradeall-webui
```

Open the login URL printed in the logs, replacing its host with the address of the Docker host when accessing it remotely. The container runs as UID/GID 10001 without extra privileges; a bind-mounted data directory must be writable by that user. For LAN access, publish the port on the desired interface (for example `-p 6262:6262`) or put an HTTPS reverse proxy in front.

| Variable | Default | Purpose |
| --- | --- | --- |
| `UPA_WEBUI_PORT` | saved port or `6262` | Listening port inside the container |
| `UPA_WEBUI_DATA_DIR` | `/data` | getter data directory |
| `UPA_WEBUI_BIND` | `0.0.0.0` | Listening address inside the container |

To build the image locally, run `node tools/package_web_ui.mjs`, build each architecture with `tools/build-webui-container-binaries.sh <amd64|arm64|riscv64> <context>`, copy `app_flutter/build/web` to `<context>/web` and `deploy/webui/entrypoint.sh` to `<context>/upgradeall-webui-entrypoint`, then build with `deploy/webui/Dockerfile`.

To build a package locally, run `tools/package-webui.sh <linux|windows|macos|freebsd> <x86_64|aarch64>`. macOS and FreeBSD can be cross-built on Linux with `cargo-zigbuild` and Zig.

## ❓ FAQ
During use of the application, you may encounter some problems, and this document may help you to solve them: [FAQ](https://github.com/DUpdateSystem/UpgradeAll/wiki/FAQ).


## 💬 Communication Groups
You can join our communication groups by clicking cards below:   
[<img src="https://img.shields.io/badge/QQ-000000?style=for-the-badge" alt="Join us on QQ" height="30">](https://jq.qq.com/?_wv=1027&k=ZAOtKhuH)
[<img src="https://img.shields.io/badge/Telegram-2CA5E0?style=for-the-badge&logo=telegram" alt="Join us on Telegram" height="30">](https://t.me/DUpdateSystem)
[<img src="https://img.shields.io/badge/Matrix-0DBD8B?style=for-the-badge&logo=matrix" alt="Join us on Matrix" height="30">](https://matrix.to/#/#upgradeall:matrix.org)


## 📃 Developer Documentation
All developer documentation for `UpgradeAll`, including the cloud directory structure, tracking entries, creating software source configurations, etc., is located [Here](https://up-a.org/dev). If you find any documentation missing or incorrect, please raise an [Issue](https://github.com/DUpdateSystem/UpgradeAll/issues).


## 😊 Acknowledgements  
Many thanks to the developers of these libraries:

- [android-shell](https://github.com/jaredrummler/AndroidShell)
- [jsoup](https://jsoup.org/)
- [JsoupXpath](https://github.com/zhegexiaohuozi/JsoupXpath)
- [rhino](https://github.com/mozilla/rhino)
- [OkHttp](https://github.com/square/okhttp)
- [litepal](https://github.com/LitePalFramework/LitePal)
- [gson](https://github.com/google/gson)
- [maven-artifact](http://maven.apache.org/maven-artifact/)
- [commons-text](https://commons.apache.org/text/)


## ♾️ App sources
Currently, the following sources are officially supported:
- [Github](https://github.com)
- [Gitlab](https://gitlab.com)
- [F-Droid](https://f-droid.org)
- [Play Store](https://play.google.com)
- [Coolapk](https://www.coolapk.com)
- [Source List](https://github.com/DUpdateSystem/UpgradeAll-rules/tree/master/rules/hubs)


## 🌐 Language Support
The Flutter app is available in English, Simplified Chinese, Traditional Chinese, Czech, German, Spanish, French, Indonesian, Italian, Portuguese, Brazilian Portuguese, Russian, Tamil, Thai, Turkish and Ukrainian. You can pick a language in Settings.

If you are familier with multiple languages, please help us introduce the App to the whole world!
### ℹ️ How to translate UpgradeAll into your language?
You can help us translate this project on [Weblate](https://hosted.weblate.org/projects/upgradeall/).


## 📖 License
Use of this software code is **subject to the following license agreement**:  
[GNU General Public License v3.0](https://github.com/DUpdateSystem/UpgradeAll/blob/master/LICENSE)


## ⚖️ Legal Notices
UpgradeAll（以下简称“本产品”）是一个集软件下载、更新于一体的工具。本软件提供的所有软件和资料均为软件作者提供及网友推荐发布，不得用于任何商业用途。本产品中提供的软件之著作权归软件作者所有。用户可以自由选择是否使用本产品提供的软件。如果用户下载、安装、使用本产品中所提供的软件，即表明用户信任该软件作者，本人对任何原因在使用本产品中提供的软件时可能对用户自己或他人造成的任何形式的损失和伤害不承担责任。任何单位或个人认为通过本产品提供的软件可能涉嫌侵犯其合法权益，应该及时向本人（邮箱：xiangzhedev@gmail.com）书面反馈，并提供身份证明、权属证明及详细侵权情况证明，本人在收到上述法律文件后，将会尽快移除被控侵权软件。本产品中的部分免费软件来源于互联网，由于某些原因我们没能联系上免费软件作者，如果软件作者对使用本产品提供下载、更新有任何异议，都欢迎与我们联系沟通。本人将在规定时间内给予删除等相关处理。因本产品引起的或与本产品有关的任何争议，各方应友好协商解决；协商不成的，任何一方均可将有关争议提交至南京仲裁委员会并按照其届时有效的仲裁规则仲裁；仲裁裁决是终局的，对各方均有约束力。


## 🧩 Screenshot
<img src="./source/screenshot/1_en.png" alt="ScreenShot" height="520"><img src="./source/screenshot/2_en.png" alt="ScreenShot" height="520"><img src="./source/screenshot/3_en.png" alt="ScreenShot" height="520"><img src="./source/screenshot/4_en.png" alt="ScreenShot" height="520"><img src="./source/screenshot/5_en.png" alt="ScreenShot" height="520">
