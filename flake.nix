# DO-NOT-EDIT. This file was auto-generated using github:denful/flake-file.
# Use `nix run .#write-flake` to regenerate it.
{
  outputs = inputs: inputs.flake-parts.lib.mkFlake { inherit inputs; } ./modules/aspects.nix;

  inputs = {
    acs-k8s.url = "git+https://forge.asnk.io/sugar/acs-k8s";
    aliyun-assist-client = {
      url = "github:aliyun/aliyun_assist_client/release";
      flake = false;
    };
    clawd-on-desk.url = "git+https://forge.asnk.io/sugar/clawd-on-desk";
    disko.url = "github:nix-community/disko";
    flake-file.url = "github:denful/flake-file";
    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };
    home-manager.url = "github:nix-community/home-manager/release-26.05";
    import-tree.url = "github:denful/import-tree";
    kernel-dev = {
      url = "git+https://forge.asnk.io/sugar/kernel-dev";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    llm-agents.url = "github:numtide/llm-agents.nix";
    magpie.url = "git+https://forge.asnk.io/sugar/magpie";
    niks3.url = "github:Mic92/niks3";
    nix-flatpak.url = "github:gmodena/nix-flatpak/?ref=latest";
    nix-index-database.url = "github:nix-community/nix-index-database";
    nixpkgs.url = "https://channels.nixos.org/nixos-26.05/nixexprs.tar.zst";
    nixpkgs-unstable.url = "https://channels.nixos.org/nixos-unstable/nixexprs.tar.zst";
    nixvim.url = "github:nix-community/nixvim/nixos-26.05";
    opendesign = {
      url = "git+https://forge.asnk.io/sugar/opendesign";
      inputs.home-manager.follows = "home-manager";
    };
    ops-agent = {
      url = "git+https://github.com/GoogleCloudPlatform/ops-agent?submodules=1&rev=2725a4195ef2925f631d5b9c4b458fa097bff925";
      flake = false;
    };
    paseo.url = "git+https://forge.asnk.io/sugar/paseo";
    plasma-manager = {
      url = "github:nix-community/plasma-manager";
      inputs = {
        home-manager.follows = "home-manager";
        nixpkgs.follows = "nixpkgs";
      };
    };
    sfd-nix.url = "git+https://forge.asnk.io/sugar/sfd-nix";
    sops-nix.url = "github:Mic92/sops-nix";
    stasis = {
      url = "github:saltnpepper97/stasis";
      inputs.flake-parts.follows = "flake-parts";
    };
    stylix.url = "github:nix-community/stylix/release-26.05";
  };
}
