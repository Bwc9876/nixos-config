{
  lib,
  inputs,
  outputs,
  ...
}: {
  system = "x86_64-linux";

  modules = [
    outputs.nixosModules.default
    inputs.nixos-hardware.nixosModules.framework-13th-gen-intel
    (
      {pkgs, ...}: {
        home-manager.users.bean.home.stateVersion = "25.05";
        system.stateVersion = "25.05";
        networking.hostName = "aperture";

        users.users = let
          secureRoot = "/nix/persist/secure";
        in {
          bean = {
            hashedPasswordFile = "${secureRoot}/hashed-passwd";
            extraGroups = [
              "adbusers"
              "kvm"
            ];
          };
          root.hashedPasswordFile = "${secureRoot}/hashed-passwd";
        };

        home-manager.users.bean.cow = {
          bean.social = true;
          # kde-connect = {
          #   enable = true;
          #   dev-name = "APERTURE";
          # };
          dev = {
            rust = true;
            nix = true;
            python = true;
            typst = true;
            web = true;
            mc = true;
            incus = true;
            android = true;
          };
        };

        services.keyd = {
          enable = true;
          keyboards.default.settings.main = {
            "capslock" = "7";
            "media" = "delete";
          };
        };

        home-manager.users.bean.wayland.windowManager.niri.settings = {
          output = {
            _args = ["eDP-1"];
            scale = 1.25;
          };
        };

        environment.systemPackages = with pkgs; [
          android-tools
        ];

        cow = {
          base.sysrqs = true;
          bean.sudoer = true;
          limine.enable = true;
          hypervisor.enable = true;
          role-laptop = {
            enable = true;
            fingerPrintSensor = true;
          };
          gaming.enable = true;
          imperm.enable = true;
          disks = {
            enable = true;
            swap = true;
            luks = true;
          };
        };

        virtualisation.podman.enable = true;

        boot.initrd.availableKernelModules = [
          "xhci_pci"
          "thunderbolt"
          "nvme"
          "usb_storage"
          "sd_mod"
        ];
        boot.initrd.kernelModules = [];
        boot.kernelModules = ["kvm-intel"];
        boot.extraModulePackages = [];
        boot.binfmt.emulatedSystems = ["aarch64-linux"];

        # programs.wireshark = {
        #   enable = true;
        #   dumpcap.enable = true;
        # };

        hardware.framework = {
          enableKmod = false;
          laptop13.audioEnhancement.enable = true;
        };

        services.fwupd = {
          enable = true;
        };

        powerManagement.cpuFreqGovernor = lib.mkDefault "powersave";
        hardware.enableRedistributableFirmware = lib.mkDefault true;
        hardware.cpu.intel.updateMicrocode = true;
      }
    )
  ];
}
