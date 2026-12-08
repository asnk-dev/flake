{ inputs, ... }:
{
  system = "x86_64-linux";
  imports = with inputs.self.aspects; [
    # system
    efi
    i18n

    # roles
    base
    server

    # services
    yubihsm
    openbao
    podman
    (tailscale.withAuthKey ../secrets/tailscale/sne-moe.yaml)
  ];
  diskoConfig = inputs.self.diskoConfigurations.xfs-with-quota;
  nixos =
    {
      config,
      identity,
      pkgs,
      lib,
      ...
    }:
    {
      sops.secrets."openbao/seal-pin" = {
        sopsFile = ../secrets/aster.yaml;
        key = "seal-pin";
        restartUnits = [ "openbao.service" ];
      };

      systemd.services.openbao = {
        serviceConfig.LoadCredential = [ "seal-pin:${config.sops.secrets."openbao/seal-pin".path}" ];
      };

      nix.settings.substituters = [ "https://mirrors.tuna.tsinghua.edu.cn/nix-channels/store" ];

      users.users.root.openssh.authorizedKeys.keys = [ identity.sshKeys.sugar ];

      networking.firewall = {
        allowPing = true;
        allowedTCPPorts = [
          22
        ];
        trustedInterfaces = [ "tailscale0" ];
        extraReversePathFilterRules = ''iifname "tailscale0" accept'';
      };

      environment.etc."containers/registries.conf".source = lib.mkForce (
        pkgs.writeText "registries.conf" ''
          unqualified-search-registries = ["docker.io"]

          [[registry]]
          prefix = "docker.io"
          location = "docker.io"

          [[registry.mirror]]
          location = "docker.1ms.run"

          [[registry.mirror]]
          location = "docker.m.daocloud.io"

          [[registry.mirror]]
          location = "dockerproxy.net"
        ''
      );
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

      boot.initrd.availableKernelModules = [
        "xhci_pci"
        "ahci"
        "ehci_pci"
      ];
      boot.initrd.kernelModules = [ ];
      boot.kernelModules = [ "kvm-amd" ];
      boot.extraModulePackages = [ ];

      disko.devices.disk.system.device = "/dev/sda";

      nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
      hardware.cpu.amd.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;
    };
}
