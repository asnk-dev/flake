{ inputs, ... }:
{
  flake-file.inputs.paseo.url = "github:asaineko/paseo";

  home =
    { pkgs, ... }:
    let
      paseo = inputs.paseo.packages.${pkgs.stdenv.hostPlatform.system};
    in
    {
      home.packages = [
        paseo.paseo-desktop
        paseo.paseo-daemon
      ];
    };
}
