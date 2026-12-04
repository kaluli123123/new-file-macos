# Finder New File · First launch

[中文](#zh-guide) · [English](#en-guide) · [日本語](#ja-guide) · [한국어](#ko-guide) · [Português](#pt-guide) · [Español](#es-guide)

<a id="zh-guide"></a>
## 中文

如果 Mac 提示「无法验证开发者」，而且你确认 App 是从[本项目的下载页](https://github.com/kaluli123123/new-file-macos/releases/latest)下载的，可以任选一种方式。**如果提示「已损坏」或「会损坏你的电脑」，不要打开，也不要用下面的命令。** 请重新下载；同样的提示还在就先不要使用。

### 方式一：在系统设置里打开（推荐）

![步骤示意图：关闭提示 → 打开系统设置 → 点击「仍要打开」](images/first-launch-settings.svg)

1. 双击 **Finder New File**，关掉弹出的提示。
2. 点击屏幕左上角的 ** → 系统设置 → 隐私与安全性**。
3. 往下滚动，点击 **仍要打开**，再按屏幕提示确认。没看到按钮？再双击一次 App，然后回到这里。

[Apple 官方说明](https://support.apple.com/zh-cn/guide/mac-help/mh40616/mac)

### 方式二：复制命令到「终端」

![步骤示意图：把 App 放进「应用程序」→ 打开终端 → 粘贴命令并按回车](images/first-launch-terminal.svg)

1. 解压下载的 ZIP，把 **Finder New File** 拖进 Finder 左侧的 **应用程序**。
2. 按 **⌘ + 空格**，输入「终端」，按回车。
3. 复制下面整段，粘贴到终端，再按回车：

```sh
app="/Applications/Finder New File.app"
codesign --verify --deep --strict "$app" &&
  xattr -dr com.apple.quarantine "$app" &&
  open "$app"
```

如果 App 在你自己的「应用程序」文件夹，把第一行改成 `app="$HOME/Applications/Finder New File.app"`。命令只处理这个 App；签名检查失败就停住，不会打开。终端报错时，先检查 App 是否放在正确的文件夹；不要用管理员权限重试。

<a id="en-guide"></a>
## English

If your Mac says it cannot verify the developer and you downloaded the app from [this project’s release page](https://github.com/kaluli123123/new-file-macos/releases/latest), choose either option. **If your Mac says the app is damaged or will damage your computer, do not open it or run the commands below.** Download it again; if you see the same warning, stop.

### Option 1: Open it in System Settings (recommended)

![Illustration: dismiss the warning, open System Settings, then click Open Anyway](images/first-launch-settings.svg)

1. Double-click **Finder New File** and close the warning.
2. Click ** → System Settings → Privacy & Security**.
3. Scroll down, click **Open Anyway**, then follow the prompts. Don’t see the button? Try opening the app again and return to this screen.

[Apple’s instructions](https://support.apple.com/en-us/guide/mac-help/mh40616/mac)

### Option 2: Paste commands into Terminal

![Illustration: move the app to Applications, open Terminal, then paste the commands and press Return](images/first-launch-terminal.svg)

1. Unzip the download and drag **Finder New File** to **Applications** in Finder’s sidebar.
2. Press **⌘ + Space**, type **Terminal**, and press Return.
3. Copy the whole block below, paste it into Terminal, and press Return:

```sh
app="/Applications/Finder New File.app"
codesign --verify --deep --strict "$app" &&
  xattr -dr com.apple.quarantine "$app" &&
  open "$app"
```

If you put the app in your personal Applications folder, change the first line to `app="$HOME/Applications/Finder New File.app"`. The commands apply only to this app. If the signature check fails, the app won’t open. If Terminal shows an error, check the app’s location; don’t retry as an administrator.

<a id="ja-guide"></a>
## 日本語

Mac に「開発元を確認できない」と表示され、アプリを[このプロジェクトのダウンロードページ](https://github.com/kaluli123123/new-file-macos/releases/latest)から入手した場合は、次のいずれかの方法を選んでください。**「壊れている」または「コンピュータに損害を与える」と表示された場合は、開かず、下のコマンドも実行しないでください。** 再ダウンロードしても同じ警告が出る場合は、使用を中止してください。

### 方法1：システム設定から開く（推奨）

![手順のイラスト：警告を閉じ、システム設定で「このまま開く」をクリックする](images/first-launch-settings.svg)

1. **Finder New File** をダブルクリックし、警告を閉じます。
2. ** → システム設定 → プライバシーとセキュリティ**を開きます。
3. 下にスクロールし、「セキュリティ」の **開く**、続けて **このまま開く**をクリックします。ボタンが見つからない場合は、アプリをもう一度開こうとしてから、この画面に戻ります。

[Apple の手順](https://support.apple.com/ja-jp/guide/mac-help/mh40616/mac)

### 方法2：「ターミナル」にコマンドを貼り付ける

![手順のイラスト：アプリを「アプリケーション」に移し、ターミナルでコマンドを実行する](images/first-launch-terminal.svg)

1. ZIP を展開し、**Finder New File** を Finder のサイドバーにある **アプリケーション**へドラッグします。
2. **⌘ + スペース**を押し、「ターミナル」と入力して Return キーを押します。
3. 下のブロック全体をコピーし、ターミナルに貼り付けて Return キーを押します。

```sh
app="/Applications/Finder New File.app"
codesign --verify --deep --strict "$app" &&
  xattr -dr com.apple.quarantine "$app" &&
  open "$app"
```

自分のホームフォルダ内の「アプリケーション」に入れた場合は、1 行目を `app="$HOME/Applications/Finder New File.app"` に変更します。この操作はこのアプリだけに適用され、署名の確認に失敗した場合は開きません。エラーが出たら保存場所を確認し、管理者権限でやり直さないでください。

<a id="ko-guide"></a>
## 한국어

Mac에서 개발자를 확인할 수 없다는 메시지가 표시되고 앱을 [이 프로젝트의 다운로드 페이지](https://github.com/kaluli123123/new-file-macos/releases/latest)에서 받았다면 아래 방법 중 하나를 사용하세요. **앱이 손상됐거나 컴퓨터에 피해를 줄 수 있다는 경고가 나오면 열지 말고 아래 명령도 실행하지 마세요.** 다시 다운로드해도 같은 경고가 나오면 사용하지 마세요.

### 방법 1: 시스템 설정에서 열기(권장)

![단계 그림: 경고를 닫고 시스템 설정에서 ‘그래도 열기’를 누르기](images/first-launch-settings.svg)

1. **Finder New File**을 이중 클릭하고 경고 창을 닫습니다.
2. ** → 시스템 설정 → 개인정보 보호 및 보안**으로 이동합니다.
3. 아래로 스크롤하여 ‘보안’에서 **열기**, 이어서 **그래도 열기**를 누릅니다. 버튼이 안 보이면 앱을 한 번 더 열어 본 뒤 이 화면으로 돌아오세요.

[Apple 공식 안내](https://support.apple.com/ko-kr/guide/mac-help/mh40616/mac)

### 방법 2: 터미널에 명령 붙여 넣기

![단계 그림: 앱을 응용 프로그램 폴더로 옮기고 터미널에서 명령을 실행하기](images/first-launch-terminal.svg)

1. ZIP 압축을 풀고 **Finder New File**을 Finder 사이드바의 **응용 프로그램**으로 드래그합니다.
2. **⌘ + 스페이스바**를 누르고 ‘터미널’을 입력한 뒤 Return 키를 누릅니다.
3. 아래 명령을 모두 복사해 터미널에 붙여 넣고 Return 키를 누릅니다.

```sh
app="/Applications/Finder New File.app"
codesign --verify --deep --strict "$app" &&
  xattr -dr com.apple.quarantine "$app" &&
  open "$app"
```

홈 폴더 안의 응용 프로그램 폴더에 넣었다면 첫 줄을 `app="$HOME/Applications/Finder New File.app"`으로 바꾸세요. 이 앱에만 적용되며 서명 확인에 실패하면 앱은 열리지 않습니다. 오류가 나면 앱 위치를 확인하고 관리자 권한으로 다시 시도하지 마세요.

<a id="pt-guide"></a>
## Português

Se o Mac disser que não consegue verificar o programador e a aplicação veio da [página de download deste projeto](https://github.com/kaluli123123/new-file-macos/releases/latest), escolha uma das opções. **Se o Mac disser que a aplicação está danificada ou que irá danificar o computador, não a abra nem execute os comandos abaixo.** Descarregue-a novamente; se o aviso continuar, não a utilize.

### Opção 1: abrir nas Definições do Sistema (recomendada)

![Ilustração: fechar o aviso, abrir as Definições do Sistema e confirmar a abertura](images/first-launch-settings.svg)

1. Faça duplo clique em **Finder New File** e feche o aviso.
2. Abra ** → Definições do Sistema → Privacidade e Segurança**.
3. Desça até **Segurança**, clique em **Abrir** e confirme. Se não vir o botão, volte a tentar abrir a aplicação e regresse a este ecrã.

[Instruções da Apple](https://support.apple.com/pt-pt/guide/mac-help/mh40616/mac)

### Opção 2: colar comandos no Terminal

![Ilustração: mover a aplicação para Aplicações, abrir o Terminal e executar os comandos](images/first-launch-terminal.svg)

1. Descomprima o ZIP e arraste **Finder New File** para **Aplicações** na barra lateral do Finder.
2. Prima **⌘ + Espaço**, escreva **Terminal** e prima Enter.
3. Copie todo o bloco abaixo, cole-o no Terminal e prima Enter:

```sh
app="/Applications/Finder New File.app"
codesign --verify --deep --strict "$app" &&
  xattr -dr com.apple.quarantine "$app" &&
  open "$app"
```

Se guardou a aplicação na pasta Aplicações da sua pasta pessoal, altere a primeira linha para `app="$HOME/Applications/Finder New File.app"`. Os comandos aplicam-se apenas a esta aplicação. Se a verificação da assinatura falhar, a aplicação não abre. Em caso de erro, verifique a localização da aplicação; não repita como administrador.

<a id="es-guide"></a>
## Español

Si el Mac indica que no puede verificar al desarrollador y descargaste la app desde [la página de este proyecto](https://github.com/kaluli123123/new-file-macos/releases/latest), elige una de estas opciones. **Si el Mac indica que la app está dañada o que dañará el ordenador, no la abras ni ejecutes los comandos de abajo.** Vuelve a descargarla; si aparece el mismo aviso, no la uses.

### Opción 1: abrir desde Ajustes del Sistema (recomendada)

![Ilustración: cerrar el aviso, abrir Ajustes del Sistema y pulsar Abrir igualmente](images/first-launch-settings.svg)

1. Haz doble clic en **Finder New File** y cierra el aviso.
2. Abre ** → Ajustes del Sistema → Privacidad y seguridad**.
3. Baja a **Seguridad**, pulsa **Abrir** y después **Abrir igualmente**. Si no ves el botón, intenta abrir la app otra vez y vuelve a esta pantalla.

[Instrucciones de Apple](https://support.apple.com/es-es/guide/mac-help/mh40616/mac)

### Opción 2: pegar comandos en Terminal

![Ilustración: mover la app a Aplicaciones, abrir Terminal y ejecutar los comandos](images/first-launch-terminal.svg)

1. Descomprime el ZIP y arrastra **Finder New File** a **Aplicaciones** en la barra lateral del Finder.
2. Pulsa **⌘ + Espacio**, escribe **Terminal** y pulsa Retorno.
3. Copia todo el bloque de abajo, pégalo en Terminal y pulsa Retorno:

```sh
app="/Applications/Finder New File.app"
codesign --verify --deep --strict "$app" &&
  xattr -dr com.apple.quarantine "$app" &&
  open "$app"
```

Si guardaste la app en la carpeta Aplicaciones de tu carpeta personal, cambia la primera línea por `app="$HOME/Applications/Finder New File.app"`. Los comandos solo afectan a esta app. Si falla la comprobación de la firma, no se abre. Si Terminal muestra un error, comprueba dónde está la app; no repitas el comando como administrador.
