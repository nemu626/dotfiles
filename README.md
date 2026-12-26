# 🏠 Dotfiles

Arch Linux（Hyprland）・Fedora（CLI/TUI）・macOS の設定ファイル群

![Hyprland](https://img.shields.io/badge/Hyprland-58E1FF?style=flat-square&logo=wayland&logoColor=white)
![Arch Linux](https://img.shields.io/badge/Arch%20Linux-1793D1?style=flat-square&logo=arch-linux&logoColor=white)
![Catppuccin](https://img.shields.io/badge/Catppuccin-Mocha-cba6f7?style=flat-square)

## 📦 含まれる設定

| アプリケーション | 説明 |
|---|---|
| **Hyprland** | Waylandコンポジター |
| **Waybar** | ステータスバー |
| **Ghostty** | ターミナルエミュレータ |
| **Zsh** | シェル + エイリアス |
| **Starship** | プロンプト |
| **Rofi** | アプリケーションランチャー |
| **Dunst** | 通知デーモン |

## 🎨 テーマ

**Catppuccin Mocha** を全体で統一使用

## ⚡ クイックスタート

### 1. リポジトリのクローン

```bash
git clone https://github.com/YOUR_USERNAME/dotfiles.git ~/dotfiles
cd ~/dotfiles
```

### 2. 必要なものをインストール

`./setup.sh` がOSを判定します。複数指定した場合は表の上から順に各区分を1回ずつ実行します。
引数なしの `./setup.sh` で4区分のチェックリストを順番に開きます。パッケージは全項目が選択された状態で始まります。

| キー | 操作 |
|---|---|
| ↑ / ↓ または `k` / `j` | カーソル移動 |
| Space | 項目の選択・解除 |
| `a` | この区分を全解除・全選択 |
| Enter | 次の区分へ進む |
| `q` | インストールせずに中止 |

最後に全区分の選択内容が表示されます。Enterで導入を開始し、`n` で中止します。
パッケージを全解除した区分はスキップします。パッケージ選択は今回の実行だけに適用され、既存のツールやmiseの設定は削除しません。
パッケージ管理ツールが依存関係として追加するものは選択対象外です。

| 区分 | コマンド | 導入対象 | 管理するファイル |
|---|---|---|---|
| OS固有環境 | `./setup.sh os` | ArchはHyprland一式、FedoraはCLI用の基盤、MacはHomebrewとGhosttyなど | `install/packages-*.sh` と `install/os-*.sh` |
| 共通CLI | `./setup.sh cli` | bat、eza、Neovimなど。OS別の追加分も含む | `install/cli.sh` と `install/cli-*.sh` |
| 開発環境 | `./setup.sh dev` | mise管理のNode、Go、Rust、uv、glow、keifuなど | `install/dev.sh` と `mise/config.toml` |
| AIツール | `./setup.sh ai` | Fireworks Nexus、DeepSeek Harness（dsh）、Codex CLI（codex）、Claude Code（claude）、Google Antigravity CLI（agy） | `install/ai.sh` |

初回は `os` から始めてください。MacのパッケージにはHomebrew、ArchのAURパッケージにはparu、
開発環境にはmise、dshにはmiseとNodeが必要です。未導入の場合は必要な項目のチェックを残してください。
`--extras` を付けると追加のチェックリストが開きます。OSのCLIとmiseで同じツールを選ぶと両方から導入されます。
Nexusとdshを両方選択し、Nexusにログイン済みの場合は `nexus deepseek` も実行します。

```bash
# 4区分すべての選択画面を開く
./setup.sh

# 選択画面と最終確認を省略する（非対話実行時は --yes が必要）
./setup.sh all --yes

# またはAIツールを除く3区分
./setup.sh os cli dev

# 開発環境と任意のmiseツールを追加
./setup.sh dev --extras
```

### Zshの基本コマンドの置き換え

`./setup.sh aliases` でエイリアスだけを選択できます。対話形式で `cli` を含めた場合も最後に同じ画面が開きます。
初回は全項目にチェックが入り、次回は `~/.config/dotfiles/zsh-replacements` に保存した選択を復元します。
`a` で全解除して確定すると、以下の置き換えをすべて無効にできます。新しいZshで反映されます。

| コマンド | 選択した場合 |
|---|---|
| `cat`、`less` | bat |
| `ls`、`tree` | eza |
| `grep`、`find`、`du`、`top` | 順にrg、fd、dust、btm |
| `cd` | zoxideのz |
| `vi`、`vim` | nvim |
| `mkdir` | `-pv` を追加 |
| `cp`、`mv`、`rm` | `-iv` を追加。解除するとエイリアスによる確認もなくなります |

置き換え先が未導入の場合や、非対話実行、`zsh -ic` では上記の置き換えを使いません。
AIが対話端末を開く場合は `DOTFILES_NO_ALIASES=1 codex` のように起動すると、子のZshでも置き換えを無効にできます。
`ll`、`gs` などの短縮名やLinuxの `--preserve-root` 設定は選択対象外です。
`./setup.sh all --yes` は保存内容を維持します。`./setup.sh aliases --yes` は全項目を有効にします。

### 3. 設定を適用

設定ファイルのリンクはOSに合うコマンドを1つ選んで適用します。
リンク作成は区分共通のため、一部だけ導入した場合はZsh起動時に未導入のコマンドでエラーが出ることがあります。

| OS | 設定の適用 | ログインシェル |
|---|---|---|
| Arch Linux | `./create_link.sh` | Zshに変更 |
| Fedora | `./fedora/create_link.sh` | Zshに変更。不要なら `--no-chsh` |
| macOS | `./mac/create_link.sh` | 変更なし |

従来の各OSの `install_cli_tools.sh` は `cli dev ai` をまとめて実行します。
Fedoraの `./fedora/setup.sh` は引き続き4区分と設定の適用をまとめて実行します（`--extras`、`--no-chsh`、`--yes` に対応）。

#### miseの設定

共通設定は `mise/config.toml` にまとめ、各OSのリンク作成スクリプトから
`~/.config/mise/config.toml` にリンクします。既存のファイルはバックアップされます。
別のマシンで適用するときは、そのマシン固有のツール指定を共通設定と比較してからリンクしてください。

Nodeは `24.24.0`、pnpmは `10.33.0` を共通の既定値にしています。
DeepSeek Harness (`dsh`) は Node `^24.22.3 || >=26.13.1` を要求するため、24.24.0に固定しています。
プロジェクトごとに別のバージョンが必要な場合は、そのプロジェクトの `mise.toml` で指定します。
たとえばYarn 1が必要なプロジェクトでは `mise use yarn@v1` を実行します。

追加ツールの一覧は `mise/config.extras.toml` に保存しています。通常のシェルでは読み込まれません。
Homebrewやpacmanで導入済みのCLIも含むため、miseでも管理したい場合に読み込んでください。

```bash
# dotfilesディレクトリで、追加ツールもインストール
mise -E extras install

# 追加ツールをmise経由で実行する例
mise -E extras exec -- lazygit
```

### 4. 再ログイン

設定を反映させるため、ログアウトして再ログインしてください。

## 📁 ディレクトリ構造

```
dotfiles/
├── hypr/               # Hyprland設定
│   ├── hyprland.conf   # メイン設定
│   ├── keybinds.conf   # キーバインド
│   ├── autostart.conf  # 自動起動
│   ├── theme.conf      # テーマカラー
│   └── scripts/        # ユーティリティ
├── waybar/             # ステータスバー
├── ghostty/            # ターミナル
├── zsh/                # シェル設定
├── starship/           # プロンプト
├── rofi/               # ランチャー
├── dunst/              # 通知
└── nvim/               # エディタ
```

## ⌨️ Hyprlandの主なキーバインド

| キー | アクション |
|---|---|
| `Super + Enter` | ターミナル起動 |
| `Super + D` | Rofi (アプリランチャー) |
| `Super + Q` | ウィンドウを閉じる |
| `Super + F` | フルスクリーン |
| `Super + V` | フローティング切り替え |
| `Super + 1-9` | ワークスペース移動 |
| `Super + Shift + 1-9` | ウィンドウを移動 |
| `Super + H/J/K/L` | フォーカス移動 |

## 🛠️ Arch Linuxの主な依存パッケージ

<details>
<summary>クリックで展開</summary>

### Hyprland エコシステム
- `hyprland` `waybar` `dunst` `rofi-wayland` `swww`
- `xdg-desktop-portal-hyprland`

### ターミナル & シェル
- `ghostty` `zsh` `starship`

### ユーティリティ
- `grim` `slurp` `wl-clipboard` `cliphist`
- `pamixer` `playerctl` `brightnessctl`

### CLI ツール
- `bat` `eza` `fd` `ripgrep` `zoxide` `bottom`
- `git-delta` `gitui` `dust`

### フォント
- `ttf-jetbrains-mono-nerd`
- `noto-fonts-cjk`

</details>

## 📝 ライセンス

MIT
