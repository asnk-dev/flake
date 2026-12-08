_: {
  nixos =
    { pkgs, ... }:
    {
      programs.yubikey-manager.enable = true;

      services.udev.packages = with pkgs; [
        yubikey-personalization
        libfido2
      ];

      services.pcscd.enable = true;
    };

  home =
    { pkgs, ... }:
    {
      home.packages = with pkgs; [
        unstable.yubioath-flutter
      ];

      programs.gpg.scdaemonSettings.disable-ccid = true;
    };
}
