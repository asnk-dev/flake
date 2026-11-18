{
  flake-file.inputs.magpie.url = "git+https://forge.asnk.io/sugar/magpie";

  nixos =
    {
      inputs,
      pkgs,
      config,
      ...
    }:
    {
      imports = [ inputs.magpie.nixosModules.default ];

      sops.secrets.magpie-web-key = {
        sopsFile = ../secrets/magpie.yaml;
        format = "yaml";
        key = "web-key";
        restartUnits = [ "magpie.service" ];
      };

      services.magpie = {
        enable = true;
        package = inputs.magpie.packages.${pkgs.stdenv.hostPlatform.system}.magpie-cli;
        listenAddress = "0.0.0.0:3430";
        keyFile = config.sops.secrets.magpie-web-key.path;
      };
    };
}
