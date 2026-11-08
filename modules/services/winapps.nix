{ inputs, ... }:
{
  flake-file.inputs.winapps = {
    url = "github:winapps-org/winapps";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  nixos =
    {
      config,
      lib,
      user,
      ...
    }:
    let
      cfg = config.services.winapps;
    in
    {
      options.services.winapps.storageDir = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/winapps";
        description = "Host directory holding the Windows VM disk.";
      };

      options.services.winapps.scale = lib.mkOption {
        type = lib.types.ints.between 100 500;
        default = 100;
        description = "RDP scale percentage passed to FreeRDP as RDP_SCALE.";
      };

      config = {
        sops.secrets.winapps-password = {
          sopsFile = ../secrets/winapps.yaml;
          format = "yaml";
          key = "password";
          restartUnits = [ "podman-WinApps.service" ];
        };

        sops.templates."winapps.env".content = ''
          PASSWORD=${config.sops.placeholder.winapps-password}
        '';

        sops.templates."winapps.conf" = {
          owner = user.username;
          mode = "0400";
          content = ''
            RDP_USER="${user.username}"
            RDP_PASS="${config.sops.placeholder.winapps-password}"
            RDP_IP="127.0.0.1"
            WAFLAVOR="manual"
            RDP_FLAGS="/cert:tofu /sound /microphone +home-drive"
            RDP_SCALE="${toString cfg.scale}"
            DEBUG="false"
          '';
        };

        nix.settings = {
          substituters = [ "https://winapps.cachix.org/" ];
          trusted-public-keys = [ "winapps.cachix.org-1:HI82jWrXZsQRar/PChgIx1unmuEsiQMQq+zt05CD36g=" ];
        };

        virtualisation.podman.enable = true;

        systemd.tmpfiles.rules = [ "d ${cfg.storageDir} 0700 root root -" ];

        systemd.services.podman-WinApps.unitConfig.RequiresMountsFor = [ cfg.storageDir ];

        virtualisation.oci-containers.containers.WinApps = {
          image = "ghcr.io/dockur/windows:latest";
          autoStart = true;
          environment = {
            VERSION = "11";
            RAM_SIZE = "16G";
            CPU_CORES = "8";
            DISK_SIZE = "128G";
            USERNAME = user.username;
          };
          environmentFiles = [ config.sops.templates."winapps.env".path ];
          ports = [
            "127.0.0.1:8006:8006"
            "127.0.0.1:3389:3389/tcp"
            "127.0.0.1:3389:3389/udp"
          ];
          volumes = [
            "${cfg.storageDir}:/storage"
            "${config.users.users.${user.username}.home}:/shared"
            "${inputs.winapps}/oem:/oem"
          ];
          devices = [
            "/dev/kvm"
            "/dev/net/tun"
          ];
          capabilities = {
            NET_ADMIN = true;
            NET_RAW = true;
          };
          extraOptions = [ "--stop-timeout=120" ];
        };
      };
    };

  home =
    {
      config,
      nixosConfig,
      pkgs,
      ...
    }:
    {
      home.packages = with inputs.winapps.packages.${pkgs.stdenv.hostPlatform.system}; [
        winapps
        winapps-launcher
      ];

      xdg.configFile."winapps/winapps.conf".source =
        config.lib.file.mkOutOfStoreSymlink
          nixosConfig.sops.templates."winapps.conf".path;
    };
}
