{ config, inputs, ... }:
{
  user = config.userProfiles.sugar;
  system = "x86_64-linux";
  imports = with inputs.self.aspects; [
    sugar

    # system
    efi
    i18n

    # services
    podman
    networkmanager
    astrbot
    valleyserver
    vscode-server
    (sing-box.withProfile {
      sopsFile = ../secrets/sing-box/home.json;
    })
    (stylix.withWallpaper {
      url = "https://assets.sne.moe/Backgrounds/StarNightGirl.jpg";
      hash = "sha256-M4gQnXnNA7tJzSpf0tFWOyHCjablUXQWWAhdDdApHAA=";
    })
    (netbird.withSetupKey {
      sopsFile = ../secrets/netbird/atme.yaml;
      managementUrl = "https://connect.techinteaching.cn:443";
      name = "atme";
      port = 51820;
    })

    # roles
    base
    agents

    # apps
    git
    fish
    kitty
    gnupg
    neovim
    starship
    unix-tools
  ];
  diskoConfig = inputs.self.diskoConfigurations.xfs-with-quota;
  nixos =
    {
      identity,
      user,
      ...
    }:
    {
      users.users.${user.username} = {
        openssh.authorizedKeys.keys = identity.sshKeys.sugar.loginKeys;
        linger = true;
      };
      networking.firewall.enable = false;
      sops.secrets.mikan-ssh-key = {
        sopsFile = ../secrets/mikan-ssh-key.yaml;
        key = "private-key";
        owner = user.username;
        mode = "0400";
      };
    };
  home =
    {
      lib,
      nixosConfig,
      pkgs,
      ...
    }:
    {
      home.packages = [ pkgs.llm-agents.orca ];
      systemd.user.services.orca-serve = {
        Unit = {
          Description = "Orca headless server";
          StartLimitIntervalSec = 900;
          StartLimitBurst = 5;
        };
        Service = {
          ExecStart = "${lib.getExe' pkgs.llm-agents.orca "orca"} serve --supervise --no-pairing --bind 0.0.0.0";
          Restart = "on-failure";
          RestartSec = 10;
          TimeoutStopSec = 90;
          KillMode = "process";
        };
        Install.WantedBy = [ "default.target" ];
      };
      services.gpg-agent = {
        defaultCacheTtl = lib.mkForce 86400;
        maxCacheTtl = lib.mkForce 2592000;
      };
      programs.git.signing.key = nixosConfig.sops.secrets.mikan-ssh-key.path;
      programs.ssh = {
        enable = true;
        enableDefaultConfig = false;
        settings."*" = {
          IdentityFile = nixosConfig.sops.secrets.mikan-ssh-key.path;
          IdentitiesOnly = true;
          IdentityAgent = "none";
          AddKeysToAgent = "no";
        };
      };
    };
  hardware =
    {
      config,
      lib,
      modulesPath,
      ...
    }:
    {
      imports = [
        (modulesPath + "/installer/scan/not-detected.nix")
      ];

      boot.initrd.availableKernelModules = [ "nvme" ];
      boot.initrd.kernelModules = [ "dm-snapshot" ];
      boot.kernelModules = [ "kvm-amd" ];
      boot.extraModulePackages = [ ];

      disko.devices.disk.system.device = "/dev/nvme0n1";

      nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
      hardware.cpu.amd.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;
    };
}
