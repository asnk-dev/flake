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
              version = "0.177.3";
              hash = "sha256-+F6+o65JDjYEDPFZ0GNbDdnQuarpK1mVULhpjVS+3P0=";
              cargoVendor.cargoHash = "sha256-4XOkig02TrRv/AKcyG9YHr28cKuBEi1SM35sNDNWlzA=";
            };
          };
        }
      )
    ];
  };
}
