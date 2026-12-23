{ inputs, ... }:
{
  flake-file.inputs.vscode-server = {
    url = "github:nix-community/nixos-vscode-server";
    inputs.flake-parts.follows = "flake-parts";
  };

  home = {
    imports = [ inputs.vscode-server.homeModules.default ];

    services.vscode-server = {
      enable = true;
      enableFHS = false;
    };
  };
}
