# Finder New File

[中文](#中文) · [English](#english) · [日本語](#日本語) · [한국어](#한국어) · [Português](#português) · [Español](#español)

[下载 / Download](https://github.com/kaluli123123/new-file-macos/releases/latest) · [签名故障排查 / Signing troubleshooting](#signing-troubleshooting)

![Running Finder New File dialog on macOS](docs/images/new-file.png)

## 中文

在 Finder 中右键，选择原生菜单里的 **New File…**。默认文件名为 `New File`，可选 `.txt`、`.md`、`.json`、`.html`、`.css`、`.js`，默认 `.txt`。选择「更多…」可输入自定义扩展名，例如 `py`、`.py` 或 `tar.gz`。点击「创建」会补上所选扩展名，不重复追加。点击「取消」或按 Esc 不会创建文件。菜单具体位置由 Finder 决定。

- 右键文件：在文件所在目录新建。App 包和符号链接也按文件处理。
- 右键文件夹：在该文件夹内新建。
- 右键空白处：在当前目录新建。

多选时不显示此菜单。对话框打开时检查目标目录：若已有 `New File` 或 `New File.txt`，默认名会显示为第一个可用的 `New File1`、`New File2` 等。创建时不会覆盖现有文件；手动填写的名字撞名时留在原窗口提示修改。创建成功后 Finder 选中新文件，按 Return 可以改名。

## English

Create an empty file from Finder’s **New File…** context menu. Right-click empty space, a file, or a folder. Choose `.txt`, `.md`, `.json`, `.html`, `.css`, `.js`, or use **More…** for a custom extension. Rust creates the file without overwriting existing data. The native dialog’s helper exits after creating or cancelling.

## 日本語

Finder の右クリックメニュー **New File…** から空のファイルを作成できます。空白部分、ファイル、フォルダに対応します。`.txt`、`.md`、`.json`、`.html`、`.css`、`.js` のほか、**More…** で任意の拡張子を入力できます。Rust でファイルを作成し、既存のファイルは上書きしません。作成またはキャンセル後、補助アプリは終了します。

## 한국어

Finder에서 빈 공간, 파일 또는 폴더를 우클릭한 뒤 **New File…**을 선택해 빈 파일을 만듭니다. `.txt`, `.md`, `.json`, `.html`, `.css`, `.js`를 선택하거나 **More…**에서 확장자를 직접 입력할 수 있습니다. Rust로 파일을 만들며 기존 파일은 덮어쓰지 않습니다. 파일을 만들거나 취소하면 보조 앱이 종료됩니다.

## Português

Crie um arquivo vazio pelo menu de contexto **New File…** do Finder. Clique com o botão direito em um espaço vazio, arquivo ou pasta. Escolha `.txt`, `.md`, `.json`, `.html`, `.css` ou `.js`, ou digite outra extensão em **More…**. O Rust cria o arquivo sem sobrescrever arquivos existentes. O aplicativo auxiliar é encerrado ao criar ou cancelar.

## Español

Crea un archivo vacío desde el menú contextual **New File…** del Finder. Haz clic derecho en un espacio vacío, un archivo o una carpeta. Elige `.txt`, `.md`, `.json`, `.html`, `.css`, `.js` o escribe otra extensión en **More…**. Rust crea el archivo sin sobrescribir archivos existentes. La aplicación auxiliar se cierra al crear o cancelar.

## 内存实测 / Measured memory

在 Apple Silicon、macOS 27.0.1 上用 `footprint` 采样。下表只统计插件进程，不含 Finder；数字是观测值，不是峰值或保证上限。

| 场景 / State | 内存 / Footprint |
| --- | ---: |
| 空闲，仅一个 Finder 扩展实例 / Idle, one extension process | 约 / ~7.4 MiB |
| 对话框打开，主 App 本身 / Dialog open, helper only | 约 / ~12–25 MiB |
| 关闭对话框 / Dialog closed | 主 App 已退出 / Helper exits |

升级后曾短暂观察到两个扩展实例，空闲合计约 15 MiB。 / Two extension processes were briefly observed after an upgrade (~15 MiB idle in total).

## 安装 / Build and install

需要 macOS 14 或更新版本；从源码构建需 Xcode 或 Command Line Tools，以及 Rust 1.77 或更新版本。构建的是当前 Mac 架构，不需要管理员权限。

Requires macOS 14+, Xcode or Command Line Tools, and Rust 1.77+. The build targets the current Mac architecture.

```sh
bash scripts/install.sh
open "$HOME/Applications/Finder New File.app"
```

在**系统设置 → 通用 → 登录项与扩展 → Finder**中启用「Finder 新建文件」。macOS 14 的入口是**系统设置 → 隐私与安全性 → 扩展 → Finder 扩展**。启用后重新打开目标文件夹的 Finder 窗口。

Enable the extension in **System Settings → General → Login Items & Extensions → Finder**. On macOS 14, use **Privacy & Security → Extensions → Finder Extensions**.

更新已安装的版本：先关闭扩展并运行 `bash scripts/uninstall.sh`，再按上面的步骤安装并启用。

插件不会弹出逐目录授权面板，也不申请完全磁盘访问。Finder 扩展保持沙盒；主 App 按需启动，核验发送方，并仅在确认创建时写入。macOS 的隐私保护、文件权限及只读卷限制仍然有效。

<a id="signing-troubleshooting"></a>

### Mac 提示「无法验证开发者」怎么办？

**方式一：在系统设置点「仍要打开」**

如果 App 是你刚从[本项目的下载页](https://github.com/kaluli123123/new-file-macos/releases/latest)下载的，并且你信任它，不用打开终端：

1. 双击 **Finder New File**。看到「无法验证开发者」提示时，关掉提示窗口。
2. 点击屏幕左上角的 **苹果菜单  → 系统设置 → 隐私与安全性**。
3. 向下滚动，点击 **仍要打开**，再确认。如果 Mac 要求验证身份，按屏幕提示操作。

**如果 Mac 说 App「已损坏」或「会损坏你的电脑」，不要点「仍要打开」。** 先删掉这次下载的副本，从本项目的下载页重新下载。如果仍有同样的提示，先不要使用。

找不到「仍要打开」？先确认刚刚双击过 App，再回到「隐私与安全性」。[Apple 官方说明](https://support.apple.com/guide/mac-help/open-a-mac-app-from-an-unidentified-developer-mh40616/mac)

**English:** If you trust the copy from this project’s release page and macOS says it cannot verify the developer, dismiss the warning. Open **Apple menu  → System Settings → Privacy & Security**, scroll down, and click **Open Anyway**. If macOS says the app is damaged or will damage your computer, don’t open it.

**方式二：复制命令到终端**

仅用于从本项目官网下载、且你信任的副本。先把解压出的 App 拖进「应用程序」，打开「终端」，粘贴下面整段，按回车：

```sh
app="/Applications/Finder New File.app"
codesign --verify --deep --strict "$app" &&
  xattr -dr com.apple.quarantine "$app" &&
  open "$app"
```

如果你把 App 放在自己的「应用程序」文件夹，第一行改成 `app="$HOME/Applications/Finder New File.app"`。

这只移除这个 App 的下载隔离标记，不关闭系统安全检查，也不修复坏签名。签名校验失败时，命令会停住，不会打开 App。若 Mac 提示「已损坏」或「会损坏你的电脑」，不要使用这条命令。

**English:** For a trusted copy from this project’s release page, paste the commands above into Terminal. They check the signature before removing quarantine for this app only. Do not use them for a damaged app or a malware warning.

<details>
<summary>会用终端？查看校验和本机安装命令 / Terminal instructions</summary>

下载版只有本地签名，没有经过 Apple 公证。 / The download is ad-hoc signed, not notarized.

从 [v0.1.0 Release](https://github.com/kaluli123123/new-file-macos/releases/tag/v0.1.0) 下载 ZIP 和 `.sha256` 文件到同一个目录（这里以「下载」为例），校验并解压：

Download both assets to the same directory (`Downloads` in this example), then verify and extract:

```sh
zip=Finder-New-File-v0.1.0-macos-arm64.zip
cd "$HOME/Downloads" &&
shasum -a 256 -c "$zip.sha256" &&
  unpack=$(mktemp -d) &&
  ditto -x -k "$zip" "$unpack" &&
  codesign --verify --deep --strict --verbose=2 "$unpack/Finder New File.app"
```

- **校验失败 / Verification fails:** 不要打开或自行重签下载件。从 Release 重新下载；仍失败就从源码构建。 Do not open or re-sign the downloaded copy. Download it again or build from source.
- **签名校验通过，但 Mac 仍不认可开发者 / Verification passes, but macOS cannot verify the developer:** 可按下方命令在自己的 Mac 上构建。 / You can build it locally with the commands below.

在本机从对应版本的源码构建并签名（需 Rust 和 Xcode Command Line Tools）：

Build and ad-hoc sign the released source on your Mac (requires Rust and Xcode Command Line Tools):

```sh
git clone --branch v0.1.0 --depth 1 https://github.com/kaluli123123/new-file-macos.git &&
cd new-file-macos &&
bash scripts/install.sh && open "$HOME/Applications/Finder New File.app"
```

如果安装脚本提示 App 已存在，先按上面的更新说明卸载旧版；装完再启用 Finder 扩展。无需关闭 Gatekeeper 或运行 `sudo`。 If the app is already installed, follow the update instructions above before installing again. Leave Gatekeeper enabled; no `sudo` is needed.

</details>

## 卸载

在系统设置中关闭扩展，然后运行：

```sh
bash scripts/uninstall.sh
```

脚本只移除本工具安装的 App，不删除任何已创建的文件或手动安装的副本。系统可能保留扩展的旧版沙盒偏好；新版不再使用其中的目录授权。

## 构建与检查

```sh
cargo test --offline
cargo clippy --offline --all-targets -- -D warnings
bash scripts/build.sh
bash scripts/test-target.sh
```

`dist/Finder New File.app` 是本机临时签名的产物，不是公证发行包。Rust 静态链接到主 App，主 App 在创建或取消后退出；没有登录项、常驻代理、轮询、扫描或网络请求。扩展转交给按需主 App 的设计参考了 [Finder Menu](https://github.com/nikgrbn/finder-menu/tree/3276924ec50b7e97908bf30992576352386fa75e)（MIT）。

## 许可 / License

[MIT](LICENSE)
