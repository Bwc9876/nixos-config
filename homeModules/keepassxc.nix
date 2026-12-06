{
  config,
  lib,
  pkgs,
  ...
}: {
  options.cow.keepassxc = {
    enable = lib.mkEnableOption "KeePassXC + autolaunch";
    dbPath = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      description = "KeePassXC DB to open on DE launch if cow.gdi is on";
      default = null;
    };
  };

  config = lib.mkIf config.cow.keepassxc.enable {
    cow.imperm.keepCache = [".local/state/keepassxc"];

    services.ssh-agent = {
      enable = true;
      askpassword = {
        enable = true;
        program = lib.getExe pkgs.lxqt.lxqt-openssh-askpass;
      };
    };

    wayland.windowManager.niri.settings.spawn-at-startup =
      lib.optionals (config.cow.gdi.enable && config.cow.keepassxc.dbPath != null)
      [
        "keepassxc"
        config.cow.keepassxc.dbPath
      ];
    home.packages = let
      keepassxc = pkgs.keepassxc.overrideAttrs (oldAttrs: {
        patches =
          (oldAttrs.patches or [])
          ++ [
            (pkgs.fetchpatch {
              url = "https://github.com/keepassxreboot/keepassxc/commit/aa503ea3a7710c1948b9a2bbad557a59c0cfa854.patch?full_index=1";
              hash = "sha256-6yYtEoWTlzTBywXwwEDtuak52pa8yTBuuDFaSi6ChZg=";
            })
          ];
      });
    in [keepassxc];
  };
}
