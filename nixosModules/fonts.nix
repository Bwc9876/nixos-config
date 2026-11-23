{
  pkgs,
  config,
  lib,
  ...
}: {
  options.cow.fonts.enable =
    (lib.mkEnableOption "font management")
    // {
      default = config.cow.gdi.enable;
    };

  config = lib.mkIf config.cow.fonts.enable {
    fonts = {
      enableDefaultPackages = true;
      packages = with pkgs; [
        charis
        maple-mono.NF-CN
        noto-fonts
        allo-font
      ];
      fontconfig = {
        enable = true;
        defaultFonts = {
          serif = [
            "Chairs SIL"
          ];
          sansSerif = [
            "Allo"
          ];
          monospace = [
            "Maple Mono NF CN"
          ];
          emoji = [
            "Noto Color Emoji"
          ];
        };
      };
    };
  };
}
