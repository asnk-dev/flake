_: {
  nixos.programs.gnupg.dirmngr.enable = true;

  home =
    { pkgs, ... }:
    {
      programs.gpg.enable = true;

      services.gpg-agent = {
        enable = true;
        defaultCacheTtl = 1800;
        maxCacheTtl = 7200;
        pinentry.package = pkgs.pinentry-gnome3;
      };
    };
}
