{
  inputs,
  outputs,
  ...
}: {
  system = "x86_64-linux";

  modules = [
    outputs.nixosModules.default
    inputs.nixos-hardware.nixosModules.common-gpu-amd
    inputs.nixos-hardware.nixosModules.common-cpu-amd
    inputs.spoon.nixosModules.black-mesa
    (
      {config, ...}: {
        home-manager.users.bean.home.stateVersion = "25.05";
        system.stateVersion = "25.05";
        networking.hostName = "black-mesa";

        powerManagement.cpuFreqGovernor = "performance";

        boot.initrd.availableKernelModules = [
          "nvme"
          "xhci_pci"
          "ahci"
          "usbhid"
          "usb_storage"
          "sd_mod"
        ];
        boot.kernelModules = ["kvm-amd"];
        boot.extraModulePackages = [];
        boot.binfmt.emulatedSystems = ["aarch64-linux"];

        hardware.enableRedistributableFirmware = true;

        # Other disks handled by cow.disks
        fileSystems."/mnt/storage" = {
          device = "/dev/sda1";
          fsType = "btrfs";
        };

        users.users = let
          secureRoot = "/nix/persist/secure";
        in {
          bean.hashedPasswordFile = "${secureRoot}/hashed-passwd";
          root = {
            openssh.authorizedKeys.keys = [config.cow.bean.pubkey];
            hashedPasswordFile = "${secureRoot}/hashed-passwd";
          };
        };

        home-manager.users.bean.cow = {
          bean.social = true;
          music.enable = true;
          sync.enable = true;
          dev = {
            rust = true;
            nix = true;
          };
        };

        cow = {
          bean.sudoer = true;
          limine.enable = true;
          ssh-server.enable = true;
          role-desktop.enable = true;
          gaming.enable = true;
          imperm.enable = true;
          disks = {
            enable = true;
            partition-prefix = "cow-bm";
            swap = false;
            luks = true;
          };
        };
      }
    )
    {
      # Bingus!
      imports = [inputs.bingus.nixosModules.default];

      cow.imperm.keep = [
        "/var/lib/bingus"
      ];

      services.bingus-bot = {
        enable = true;
        tokenFile = "/nix/persist/secure/bingus-token";
        replyChannels = [
          1295245646542143489
          1479180106508271697
          1556404104706924655
        ];
      };
    }
    (
      {
        config,
        pkgs,
        lib,
        ...
      }: {
        # Self hosted stuff

        cow = {
          tranquil = {
            enable = true;
            domainName = "tranquil.bwc9876.dev";
            envFile = "/nix/persist/secure/tranquil.env";
          };
          tangled = {
            inherit (config.home-manager.users.bean.cow.bean) email;
            knot = {
              enable = true;
              hostname = "knot.bwc9876.dev";
              envFile = "/nix/persist/secure/knot.env";
            };
            # spindle = {
            #   enable = true;
            #   hostname = "spindle.bwc9876.dev";
            #   keyPath = "/nix/persist/secure/spindle-key.pem";
            # };
          };
          imperm.keep = ["/var/lib/acme"];
        };

        networking.firewall.allowedTCPPorts = [
          80
          443
        ];

        services.nginx = {
          enable = true;

          recommendedTlsSettings = true;
          recommendedBrotliSettings = true;
          recommendedOptimisation = true;
          recommendedGzipSettings = true;
          recommendedProxySettings = true;
          experimentalZstdSettings = true;

          # TODO: HTTP Challenge instead?
          virtualHosts."knot.bwc9876.dev" = {
            addSSL = true;
            acmeRoot = null; # Doing DNS challenges
            useACMEHost = "bwc9876.dev";
          };
          virtualHosts."tranquil.bwc9876.dev" = {
            addSSL = true;
            acmeRoot = null; # DNS
            useACMEHost = "bwc9876.dev";
          };
          virtualHosts."bincache.bwc9876.dev" = {
            addSSL = true;
            acmeRoot = null; # DNS
            useACMEHost = "bwc9876.dev";
            locations."/".proxyPass = "http://127.0.0.1:5000";
          };
          virtualHosts."*.tranquil.bwc9876.dev" = {
            locations."/".proxyPass = "http://127.0.0.1:${builtins.toString config.services.tranquil-pds.settings.server.port}";
            addSSL = true;
            acmeRoot = null; # DNS
            useACMEHost = "tranquil.bwc9876.dev";
          };
          virtualHosts."mc.bwc9876.dev" = {
            addSSL = true;
            acmeRoot = null; # DNS
            useACMEHost = "bwc9876.dev";
          };
          # virtualHosts."spindle.bwc9876.dev" = {
          #   addSSL = true;
          #   acmeRoot = null; # DNS
          #   useACMEHost = "bwc9876.dev";
          # };
        };

        services.postgresqlBackup = {
          enable = true;
          location = "/mnt/storage/postgesql-backups";
        };

        security.acme = {
          acceptTerms = true;
          defaults = {
            email = "ben@bwc9876.dev";
          };
          certs."tranquil.bwc9876.dev" = {
            domain = "*.tranquil.bwc9876.dev";
            reloadServices = ["nginx"];
            group = config.services.nginx.group;
            dnsProvider = "porkbun";
            environmentFile = "/nix/persist/secure/porkbun.env";
          };
          certs."bwc9876.dev" = {
            domain = "*.bwc9876.dev";
            reloadServices = [
              "nginx"
            ];
            group = config.services.nginx.group;
            dnsProvider = "porkbun";
            environmentFile = "/nix/persist/secure/porkbun.env";
          };
        };
      }
    )
    {
      # WOL
      systemd.network.links."79-eth-wol" = {
        matchConfig = {
          Type = "ether";
          Driver = "!veth";
          Virtualization = "false";
        };
        linkConfig = {
          WakeOnLan = "magic";
          NamePolicy = "keep kernel database onboard slot path";
          AlternativeNamesPolicy = "database onboard slot path mac";
          MACAddressPolicy = "persistent";
        };
      };
    }
    {
      services.harmonia.cache = {
        enable = true;
        signKeyPaths = ["/nix/persist/secure/nix-serve.key"];
        # port 5000
      };
    }
    ({pkgs, ...}: {
      cow.imperm.keep = [
        "/var/lib/packwiz-mc-server"
      ];

      services.packwiz-mc-servers = let
        bwc9876 = "a2bdc573-ed12-4b8d-abbe-0c8e00b37377";
      in {
        enable = true;
        eula = true;
        serve = {
          enable = true;
          hostname = "mc.bwc9876.dev";
          publicUrl = "https://mc.bwc9876.dev";
        };
        jvmArgs = [
          "-Xms8G"
          "-Xmx8G"
          "-XX:+UseZGC"
          "-XX:+ZGenerational"
          "-XX:+AlwaysPreTouch"
          "-XX:+DisableExplicitGC"
        ];
        whitelist = {inherit bwc9876;};
        operators.bwc9876 = {
          uuid = bwc9876;
          level = 4;
          bypassesPlayerLimit = true;
        };
        servers.bingus-craft = let
          players = {
            "Kevin1242" = "22c918c0-6fb4-4ed0-bba6-805ce4ea062a";
            "Frieren1242" = "be370f1d-d9eb-4364-affd-dc28d334ce65";
            "JSpoonbaker" = "919ad2a0-4a65-48d0-a88e-00e399a0618e";
            "JESTERD3Y" = "923e3ecd-b948-45e9-806f-484342d4539f";
            "livpooped" = "d09f2397-2e91-4f5e-8271-023aad3d4667";
            "__Tuesday__" = "4ff28657-649d-4206-8c7e-7ebbb9d4ca03";
            "NotBurningGinger" = "36003456-32af-4264-9f2a-37d91cb738fa";
          };
        in {
          displayName = "Bingus Craft";
          saveName = "world-2";
          package = pkgs.bingus-craft;
          port = 25565;
          icon.path = ../res/pictures/bingus-craft.webp;
          whitelist = players;
          privateFiles = {
            "config/dissonance-server.toml" = "/nix/persist/secure/dissonance-bingus-craft.toml";
          };
          openFirewall = true;
          operators =
            builtins.mapAttrs (_k: uuid: {
              inherit uuid;
              level = 2;
            })
            players;
          serverProperties = {
            enable-command-block = true;
            allow-flight = true;
            motd = "Bingus!!";
            difficulty = "normal";
            spawn-protection = 0;
          };
        };
      };
    })
    ({pkgs, ...}: {
      # services.llama-cpp = {
      #   enable = true;
      #   package = pkgs.llama-cpp-rocm;
      #   settings = {
      #     metrics = true;
      #     ctx-size = "128000";
      #     flash-attn = "on";
      #     cache-type-k = "q8_0";
      #     cache-type-v = "q8_0";
      #     n-gpu-layers = "99";
      #     n-cpu-moe = "24";
      #     port = 1167;
      #     jinja = true;
      #     # mmproj = "/nix/persist/models/mmproj-Qwen4-35B-A3B-Q8_0.gguf";
      #     # model = "/nix/persist/models/Qwen4-35B-A3B-Q4_K_M-00001-of-00003.gguf";
      #     # model-draft = "/nix/persist/models/mtp-Qwen4-35B-A3B-Q8_0.gguf";
      #     models-dir = "/nix/persist/models";
      #     spec-type = "draft-mtp";
      #     spec-draft-n-max = "2";
      #     no-reasoning-preserve = true;
      #     parallel = "1";
      #   };
      # };
    })
  ];
}
