# nix-darwin Configuration for macOS

macOS (mac-book-pro) 用の nix-darwin + home-manager 設定リポジトリです。

## 管理対象

この設定ファイルで以下を管理します：

- **システム設定**: Dock, Finder, キーボード, スクリーンショット等
- **パッケージ管理**: Nix パッケージ + Homebrew Casks
- **シェル環境**: Zsh 設定、エイリアス、環境変数
- **開発ツール**: Git, Vim, SSH
- **ターミナル**: WezTerm 設定

## 初回セットアップ

### 1. Nix のインストール

```bash
# Nix インストーラーを実行
curl -L https://nixos.org/nix/install | sh

# シェルを再起動するか、以下を実行
. /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh
```

### 2. リポジトリのクローン

```bash
# 設定ディレクトリを作成
mkdir -p ~/.config

# リポジトリをクローン
git clone <your-repo-url> ~/.config/nix

# または、このディレクトリを ~/.config/nix に移動
# mv /path/to/this/directory ~/.config/nix
```

### 3. 個人情報の設定

`home.nix` を編集して、Git のユーザー情報を設定してください：

```nix
# home.nix の以下の部分を変更
userName = "Your Name";               # あなたの名前
userEmail = "your.email@example.com"; # あなたのメールアドレス
```

### 4. 初回の設定適用

```bash
cd ~/.config/nix

# 初回ビルド（nix-darwin のブートストラップ）
nix run nix-darwin -- switch --flake .
```

### 5. デフォルトシェルの変更（オプション）

```bash
# Zsh をデフォルトシェルに設定
chsh -s /bin/zsh
```

## 設定の更新

### 設定ファイル変更後の適用

設定ファイルを編集した後、以下のコマンドで変更を適用します：

```bash
# エイリアスを使用（推奨）
rebuild

# または、フルコマンド
darwin-rebuild switch --flake ~/.config/nix
```

## 依存関係の更新

Flake の依存関係（nixpkgs, nix-darwin, home-manager）を更新するには：

```bash
# エイリアスを使用（推奨）
update

# または、手動で実行
cd ~/.config/nix
nix flake update
darwin-rebuild switch --flake .
```

## ファイル構成

```
~/.config/nix/
├── flake.nix       # Flake 定義（エントリーポイント）
├── darwin.nix      # システム設定（Dock, Finder, Homebrew等）
├── home.nix        # ユーザー環境設定（Zsh, Git, WezTerm等）
├── .gitignore      # Git 除外パターン
└── README.md       # このファイル
```

### 各ファイルの役割

| ファイル | 説明 |
|----------|------|
| `flake.nix` | Nix Flake のエントリーポイント。依存関係とシステム構成を定義 |
| `darwin.nix` | macOS システム設定。Dock、Finder、Homebrew パッケージ等 |
| `home.nix` | ユーザー環境設定。シェル、Git、ターミナル設定等 |

## カスタマイズ

### パッケージの追加

**Nix パッケージ（CLI ツール等）**

`darwin.nix` の `environment.systemPackages` に追加：

```nix
environment.systemPackages = with pkgs; [
  git
  vim
  ripgrep    # 追加したいパッケージ
  fd         # 追加したいパッケージ
];
```

または、`home.nix` の `home.packages` に追加：

```nix
home.packages = with pkgs; [
  openssh
  jq         # 追加したいパッケージ
];
```

### エイリアスの追加

`home.nix` の `programs.zsh.shellAliases` に追加：

```nix
shellAliases = {
  # 既存のエイリアス...

  # 新しいエイリアス
  k = "kubectl";
  dc = "docker compose";
};
```

### Homebrew アプリケーションの追加

`darwin.nix` の `homebrew.casks` に追加：

```nix
homebrew.casks = [
  "screens"
  "wezterm"
  "google-chrome"    # 追加したいアプリ
  "visual-studio-code"
];
```

Homebrew Formulae（CLI ツール）を追加する場合：

```nix
homebrew = {
  enable = true;
  # ...
  brews = [
    "awscli"
    "terraform"
  ];
  casks = [
    # ...
  ];
};
```

### システム設定の変更

`darwin.nix` の `system.defaults` で macOS の設定を変更できます：

```nix
system.defaults = {
  dock = {
    autohide = false;     # Dock を常に表示
    tilesize = 64;        # アイコンサイズを変更
  };
  # ...
};
```

## トラブルシューティング

### Homebrew のパスが通らない

ターミナルを再起動するか、以下を実行：

```bash
eval "$(/opt/homebrew/bin/brew shellenv)"
```

### WezTerm が起動しない

1. Homebrew で WezTerm がインストールされているか確認：
   ```bash
   brew list --cask | grep wezterm
   ```

2. 設定ファイルの構文エラーをチェック：
   ```bash
   wezterm --config-file ~/.config/wezterm/wezterm.lua
   ```

### 設定が反映されない

1. 設定を再適用：
   ```bash
   darwin-rebuild switch --flake ~/.config/nix
   ```

2. アプリケーションを再起動（Finder, Dock 等）：
   ```bash
   killall Finder
   killall Dock
   ```

3. ログアウト/ログインまたは再起動が必要な場合もあります。

### Nix コマンドが見つからない

```bash
# Nix の環境をロード
. /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh
```

## 参考リンク

- [nix-darwin](https://github.com/LnL7/nix-darwin) - macOS 向け Nix システム設定
- [home-manager](https://github.com/nix-community/home-manager) - Nix によるユーザー環境管理
- [Nixpkgs Search](https://search.nixos.org/packages) - Nix パッケージ検索
- [Homebrew Formulae](https://formulae.brew.sh/) - Homebrew パッケージ検索

## Notes

### GitHub での管理

この設定は GitHub などで管理することを推奨します：

```bash
cd ~/.config/nix
git init
git add .
git commit -m "Initial nix-darwin configuration"
git remote add origin <your-repo-url>
git push -u origin main
```

### 機密情報について

- SSH キーや API トークンなどの機密情報はこのリポジトリに含めないでください
- `.gitignore` で機密ファイルが除外されていることを確認してください

### Safari などの一部アプリ設定

- Safari やシステム環境設定の一部は nix-darwin で管理できない場合があります
- それらは手動で設定するか、別のツール（mackup 等）を検討してください
