{ inputs, ... }:
{
  flake-file.inputs.opendesign = {
    url = "github:asnk-dev/opendesign";
    inputs.home-manager.follows = "home-manager";
  };

  home = {
    imports = [ inputs.opendesign.homeModules.default ];
    programs.open-design = {
      enable = true;
      allowedInternalHosts = [ "pica" ];
    };
  };
}
