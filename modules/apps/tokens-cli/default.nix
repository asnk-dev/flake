{ inputs, ... }:
{
  perSystem =
    { pkgs, ... }:
    {
      packages.tokens = pkgs.callPackage ./_package.nix { };
    };

  home =
    { pkgs, ... }:
    {
      home.packages = [ inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.tokens ];
    };
}
