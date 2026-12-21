{
  inputs,
  pkgs,
}:
inputs.packwiz-mc-nix.lib.mkTestVm {
  services.packwiz-mc-servers = {
    servers.test = {
      jvmArgs = [
        "-XX:+UseZGC"
        "-XX:+ZGenerational"
        "-XX:+AlwaysPreTouch"
        "-XX:+DisableExplicitGC"
      ];
      package = pkgs.bingus-craft;
      icon.path = ../res/pictures/bingus-craft.webp;
    };
  };
}
