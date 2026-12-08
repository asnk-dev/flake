_: {
  nixos =
    { pkgs, ... }:
    {
      services.udev.packages = with pkgs; [
        yubikey-personalization
        libfido2
      ];

      services.pcscd.enable = true;

      environment.systemPackages = with pkgs; [
        openssl
        opensc
        libp11
        yubico-piv-tool
        yubikey-manager
        yubihsm-shell
      ];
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
