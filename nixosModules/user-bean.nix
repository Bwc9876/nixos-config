{
  config,
  lib,
  pkgs,
  ...
}: let
  did = "did:plc:x7tlupbnqot7nu6udnffnv4h";
in {
  options.cow.bean = {
    enable = lib.mkEnableOption "Bean user";
    sudoer = lib.mkEnableOption "Bean being a sudoer";
    pubkey = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      description = "Public Key to Add for Bean";
      default = import ../pubkey.nix;
    };
    atproto.did = lib.mkOption {
      type = lib.types.str;
      description = "DID for the bean user";
      default = did;
    };
  };

  config = lib.mkIf config.cow.bean.enable {
    users.users.bean = {
      isNormalUser = true;
      description = "Ben C";
      extraGroups = lib.optionals config.cow.bean.sudoer ["wheel"];
      shell = pkgs.nushell;
      openssh.authorizedKeys.keys = lib.mkIf (config.cow.bean.pubkey != null) [config.cow.bean.pubkey];
    };

    home-manager.users.bean = lib.mkIf config.cow.hm.enable {
      cow.bean = {
        inherit (config.cow.bean) enable pubkey;
      };
      cow.games.enable = config.cow.gaming.enable;
      cow.gdi = {
        inherit (config.cow.gdi) enable doIdle;
      };
    };
  };
}
