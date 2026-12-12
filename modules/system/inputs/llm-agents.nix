{ inputs, ... }:
{
  flake-file.inputs.llm-agents = {
    url = "github:numtide/llm-agents.nix";
  };

  nixos = {
    nixpkgs.overlays = [
      (
        _final: stable:
        let
          agents = inputs.llm-agents.packages.${stable.stdenv.hostPlatform.system};
        in
        {
          llm-agents = agents // {
            codex = agents.codex.override {
              version = "0.177.0";
              hash = "sha256-BcqN0mrdm6uI1cOA4E0oHh6pIIMkBprWISr+r2UbDCA=";
              cargoVendor.cargoHash = "sha256-4XOkig02TrRv/AKcyG9YHr28cKuBEi1SM35sNDNWlzA=";
            };
          };
        }
      )
    ];
  };
}
