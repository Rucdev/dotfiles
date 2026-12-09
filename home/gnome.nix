{ config, lib, ... }:
let
  # システムの /usr/share/ibus/component に加えて読ませるユーザー用コンポーネントディレクトリ。
  ibusUserComponentDir = "${config.xdg.dataHome}/ibus/component";
in
{
  dconf.settings = {
    # 入力ソースは mozc-jp と meltype の 2 つ（この順）。
    # xkb の jp を一緒に登録すると Shift が効かなくなることがあったので入れない。
    # どちらの IBus エンジンも自分で JP 配列（<layout>jp</layout>）を持つので xkb の jp は不要。
    "org/gnome/desktop/input-sources" = {
      sources = [
        (lib.hm.gvariant.mkTuple [ "ibus" "mozc-jp" ])
        (lib.hm.gvariant.mkTuple [ "ibus" "meltype" ])
      ];
    };
  };

  # Meltype (rpm, /usr/share/ibus/component/meltype.xml) は <layout>default</layout> なので、
  # Meltype が有効な間 GNOME が us 配列にフォールバックする。
  # layout だけ jp に変えたコピーをユーザー側に置き、ibus-daemon に読ませる。
  # システム側の meltype.xml も読まれるが、同名エンジンは先に登録した方が使われる
  # （後のものは "Engine meltype is already registered by other component" で捨てられる）ので、
  # IBUS_COMPONENT_PATH でユーザー側を先に置く。Meltype を更新したらこのコピーも追従させること。
  xdg.dataFile."ibus/component/meltype.xml".source = ./ibus/meltype.xml;

  # ibus-daemon は有効なら /var/cache/ibus のシステムキャッシュを優先して読む。
  # そこは root で生成されるので ~/.config/mozc/ibus_config.textproto が反映されず、
  # mozc-jp の layout が "default" になって GNOME が us 配列にフォールバックする。
  # --cache=refresh で起動のたびにユーザー権限でエンジン情報を作り直させる。
  # IBUS_COMPONENT_PATH はユーザー側（上の meltype.xml）→ システムの順。
  # この変数を設定するとデフォルトの /usr/share/ibus/component は読まれなくなるので、明示的に並べる。
  xdg.configFile."systemd/user/org.freedesktop.IBus.session.GNOME.service.d/cache-refresh.conf".text = ''
    [Service]
    Environment=IBUS_COMPONENT_PATH=${ibusUserComponentDir}:/usr/share/ibus/component
    ExecStart=
    ExecStart=sh -c 'exec /usr/bin/ibus-daemon --panel disable --cache=refresh $([ "$XDG_SESSION_TYPE" = "x11" ] && echo "--xim")'
  '';
}
