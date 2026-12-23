_: {
  nixos =
    { pkgs, ... }:
    {
      programs.nix-ld.libraries = with pkgs; [
        icu
        libkrb5
      ];
    };

  home =
    { lib, pkgs, ... }:
    {
      programs.vscode = {
        enable = true;
        package = pkgs.unstable.vscode;
        mutableExtensionsDir = true;
        profiles.default.mutableUserSettings = true;
      };
    };
}
