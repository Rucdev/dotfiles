{ lib, ... }:
{
  dconf.settings = {
    # 入力ソースは mozc-jp だけにする。
    # xkb の jp と mozc-jp を両方登録していると Shift が効かなくなることがあったため。
    # mozc-jp 自体が JP 配列を持っているので、xkb の jp は不要。
    "org/gnome/desktop/input-sources" = {
      sources = [ (lib.hm.gvariant.mkTuple [ "ibus" "mozc-jp" ]) ];
    };
  };

  # ibus-daemon は有効なら /var/cache/ibus のシステムキャッシュを優先して読む。
  # そこは root で生成されるので ~/.config/mozc/ibus_config.textproto が反映されず、
  # mozc-jp の layout が "default" になって GNOME が us 配列にフォールバックする。
  # --cache=refresh で起動のたびにユーザー権限でエンジン情報を作り直させる。
  xdg.configFile."systemd/user/org.freedesktop.IBus.session.GNOME.service.d/cache-refresh.conf".text = ''
    [Service]
    ExecStart=
    ExecStart=sh -c 'exec /usr/bin/ibus-daemon --panel disable --cache=refresh $([ "$XDG_SESSION_TYPE" = "x11" ] && echo "--xim")'
  '';
}
