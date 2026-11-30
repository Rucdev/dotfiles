{ config, ... }:
let
  dotfiles = "${config.home.homeDirectory}/dotfiles";
  target = "${config.xdg.configHome}/mozc";
in
{
  # ibus-mozc の設定 (config1.db / ibus_config.textproto) を管理する。
  # Mozc は一時ファイル→rename で保存するため、ファイル単位の symlink だと保存時に
  # リンクが実ファイルで置き換わってしまう。ディレクトリごと symlink する。
  # 学習履歴などは config/mozc/.gitignore で除外している。
  # 既存の実ディレクトリがあれば消さずに mozc.bak へ退避する。
  home.activation.linkMozcConfig = config.lib.dag.entryAfter [ "writeBoundary" ] ''
    if [ -d "${target}" ] && [ ! -L "${target}" ]; then
      run mv "${target}" "${target}.bak.$(date +%Y%m%d%H%M%S)"
    fi
    run ln -sfn "${dotfiles}/config/mozc" "${target}"
  '';
}
