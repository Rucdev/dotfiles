{ pkgs, config, ... }:
{
  # 設定本体ではなく「バイナリ」を Nix に寄せる方針の共通 CLI 群。
  home.packages = with pkgs; [
    hackgen-nf-font

    git
    gh
    glab      # GitLab CLI
    ghq       # リポジトリを ~/ghq 配下に整理して clone
    lazygit   # git の TUI
    nh        # nicer home-manager UX: `nh home switch ~/dotfiles`
    herdr     # ターミナル内エージェントマルチプレクサ

    # シェル統合は config/bash/bashrc 内の init で有効化済み
    zoxide    # `z` で賢い cd
    starship  # プロンプト

    # 言語ツールチェイン
    bun       # JS/TSランタイム & パッケージマネージャ
    uv        # Pythonパッケージマネージャ
    go        # Goコンパイラ
    cargo     # Rustパッケージマネージャ
    rustc     # Rustコンパイラ (cargo とは別パッケージ。rust-analyzer が sysroot 解決に使う)
    dotnet-sdk  # .NET Core SDK

    # クリエイティブ系 GUI（GPU ドライバは targets.genericLinux の gpu モジュール経由）
    godot  # Godot 4 (GDScript 版)。コマンド名は `godot`
    blender

    # 日常の便利系（不要なら削る）
    eza
    bat
    fd
    ripgrep
    fzf
    jq
    curl
    wget
  ];

  # nh をパス指定なしで使いたい場合は flake の場所を教えておく。
  home.sessionVariables = {
    NH_FLAKE = "${config.home.homeDirectory}/dotfiles";
  };
}