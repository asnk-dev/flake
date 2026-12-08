_: {
  nixos =
    { lib, pkgs, ... }:
    {
      users.groups.yubihsm-connector = { };
      users.users.yubihsm-connector = {
        isSystemUser = true;
        group = "yubihsm-connector";
      };

      services.udev.extraRules = ''
        SUBSYSTEM=="usb", ENV{DEVTYPE}=="usb_device", ATTR{idVendor}=="1050", ATTR{idProduct}=="0030", GROUP="yubihsm-connector", MODE="0660"
      '';

      environment.systemPackages = [ pkgs.yubihsm-shell ];

      systemd.services.yubihsm-connector = {
        description = "YubiHSM 2 USB connector";
        wantedBy = [ "multi-user.target" ];
        serviceConfig = {
          ExecStart = "${lib.getExe pkgs.yubihsm-connector} --listen 127.0.0.1:12345 --enable-host-header-allowlist";
          User = "yubihsm-connector";
          Group = "yubihsm-connector";
          Restart = "on-failure";
          RestartSec = "5s";
          NoNewPrivileges = true;
          PrivateTmp = true;
          ProtectSystem = "strict";
          ProtectHome = true;
        };
      };
    };
}
