# flake.nix - Nix Flake configuration for macOS
# macOS用のNix Flake設定ファイル
#
# このファイルは nix-darwin と home-manager を統合した
# macOS システム設定のエントリーポイントです。

{
  description = "macOS configuration for mac-book-pro";

  inputs = {
    # Nixpkgs - Nix パッケージコレクション (unstable チャンネル)
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

    # nix-darwin - macOS 向け Nix システム設定
    nix-darwin = {
      url = "github:LnL7/nix-darwin";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # home-manager - ユーザー環境設定管理
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = inputs@{ self, nixpkgs, nix-darwin, home-manager }:
  let
    system = "aarch64-darwin";
    hostname = "mac-book-pro";
    username = "mypc";
  in
  {
    # Darwin (macOS) システム設定
    darwinConfigurations.${hostname} = nix-darwin.lib.darwinSystem {
      inherit system;

      modules = [
        # メインのシステム設定
        ./darwin.nix

        # home-manager 統合
        home-manager.darwinModules.home-manager
        {
          home-manager = {
            useGlobalPkgs = true;
            useUserPackages = true;
            users.${username} = import ./home.nix;
          };
        }
      ];

      # 特別な引数をモジュールに渡す
      specialArgs = {
        inherit inputs hostname username;
      };
    };

    # デフォルトのdarwin設定を公開
    # `darwin-rebuild switch --flake .` で使用される
    darwinPackages = self.darwinConfigurations.${hostname}.pkgs;
  };
}
