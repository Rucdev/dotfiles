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
}
