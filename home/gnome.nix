{ lib, pkgs, ... }:
let
  # ログイン直後は gnome-shell が入力ソースを読む時点で IBus がまだ準備できておらず、
  # mozc-jp が見つからないため既定の us 配列にフォールバックしてしまう。
  # IBus の起動を待ってから ibus restart し、gnome-shell に入力ソースを読み直させる。
  ibusReloadForJpLayout = pkgs.writeShellScript "ibus-reload-for-jp-layout" ''
    for _ in $(seq 30); do
      /usr/bin/ibus engine >/dev/null 2>&1 && break
      sleep 1
    done
    sleep 2
    /usr/bin/ibus restart
  '';
in
{
  dconf.settings = {
    # 入力ソースは mozc-jp だけにする。
    # xkb の jp と mozc-jp を両方登録していると Shift が効かなくなることがあったため。
    # mozc-jp 自体が JP 配列を持っているので、xkb の jp は不要。
    "org/gnome/desktop/input-sources" = {
      sources = [ (lib.hm.gvariant.mkTuple [ "ibus" "mozc-jp" ]) ];
    };
  };

  xdg.configFile."autostart/ibus-reload-for-jp-layout.desktop".text = ''
    [Desktop Entry]
    Type=Application
    Name=Reload IBus for JP layout
    Exec=${ibusReloadForJpLayout}
    OnlyShowIn=GNOME;
    NoDisplay=true
    X-GNOME-Autostart-Phase=Applications
  '';
}
