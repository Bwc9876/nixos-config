{
  pkgs,
  lib,
  config,
  ...
}: {
  options.cow.bean = {
    enable = lib.mkEnableOption "Bean user presets";
    username = lib.mkOption {
      type = lib.types.str;
      description = "username";
      default = "bean";
    };
    name = lib.mkOption {
      type = lib.types.str;
      description = "Friendly name of user";
      default = "Ben C";
    };
    pubkey = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      description = "Public key to accept for bean";
      default = import ../pubkey.nix;
    };
    signingPubkey = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      description = "Public key for signing";
      default = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIKsVzdJra+x5aEuwTjL1FBOiMh9bftvs8QwsM1xyEbdd";
    };
    social = lib.mkEnableOption "Social apps";
    email = lib.mkOption {
      type = lib.types.str;
      # TODO: Tangled supports DIDs instead...
      description = "Email to use for Git operations";
      default = lib.join "@bwc9876" [
        "ben"
        ".dev"
      ];
    };
  };

  config = let
    conf = config.cow.bean;
  in
    lib.mkIf conf.enable {
      # My Personal config using most of my HM modules

      home = {
        file.".ssh/authorized_keys".text = lib.mkIf (conf.pubkey != null) ''
          ${conf.pubkey} ${conf.username}
        '';
        username = lib.mkDefault conf.username;
        homeDirectory = lib.mkDefault "/home/${conf.username}";
        packages = lib.mkIf conf.social [
          (pkgs.symlinkJoin {
            name = "signal-desktop";
            paths = [pkgs.signal-desktop];
            nativeBuildInputs = [pkgs.makeWrapper];
            # Forcing it to use libsecret because Electron's checks for if it's available is just if we're on GNOME, because no one would eeeeeeever use it otherwise.
            postBuild = ''
              wrapProgram $out/bin/signal-desktop \
                --add-flags "--password-store=gnome-libsecret"
            '';
          })
        ];
      };

      programs.jujutsu.settings = {
        user = {
          inherit (conf) name email;
        };
        revsets.git-sign-on-push = "~signed() & mine()";
        signing = {
          behavior = "drop";
          backend = "ssh";
          key = lib.mkIf (conf.pubkey != null) conf.pubkey;
        };
      };

      programs.git = {
        signing = lib.mkIf (conf.pubkey != null) {
          format = "ssh";
          signByDefault = true;
        };
        settings = {
          user = {
            inherit (conf) name email;
            signingKey = lib.mkIf (conf.pubkey != null) (conf.signingPubkey or conf.pubkey);
          };
        };
      };

      cow = {
        libraries.enable = true;
        imperm = {
          keepLibraries = true;
          keep = lib.mkIf conf.social [".config/Signal"];
        };
        pictures = {
          enable = true;
          pfp = ../res/pictures/cow.png;
          bg = ../res/pictures/background.png;
        };
        nushell = {
          enable = true;
          commandNotFound = true;
        };
        neovim.enable = true;
        starship.enable = true;
        dev.enable = lib.mkDefault true;
        comma.enable = true;
        cat.enable = true;

        keepassxc = {
          enable = true;
          dbPath = lib.mkDefault "${config.xdg.userDirs.documents}/Keepass/DB/Database.kdbx";
        };
      };
    };
}
