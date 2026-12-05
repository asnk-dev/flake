{ lib, ... }:
{
  nixos = {
    stylix.targets.kmscon.enable = true;
    services.kmscon = {
      enable = true;
      config = {
        hwaccel = true;
        font-size = lib.mkForce 24;
      };
    };
  };
}
