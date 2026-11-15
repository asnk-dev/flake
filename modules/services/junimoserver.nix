{ inputs, ... }:
let
  installPath = "/var/lib/junimoserver";
  network = "junimoserver";
  withEnvFile = sopsFile: {
    _class = "aspects";
    imports = [ inputs.self.modules.aspects.junimoserver ];
    nixosModule = {
      sops.secrets.junimoserver = {
        inherit sopsFile;
        format = "dotenv";
        key = "";
        restartUnits = [
          "podman-junimoserver.service"
          "podman-junimoserver-steam-auth.service"
        ];
      };
    };
  };
in
{
  aspectHelpers.junimoserver = { inherit withEnvFile; };

  nixos =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      virtualisation.oci-containers = {
        backend = "podman";
        containers = {
          junimoserver = {
            autoStart = true;
            image = "docker.io/sdvd/server:preview";
            pull = "always";
            ports = [
              "24642:24642/udp"
              "27015:27015/udp"
              "5800:5800"
              "8080:8080"
            ];
            environment = {
              SDVD_COMPOSE_REV = "4";
              STEAM_AUTH_URL = "http://junimoserver-steam-auth:3001";
              SETTINGS_PATH = "/data/settings/server-settings.json";
              USER_ID = "1000";
              GROUP_ID = "1000";
              API_PORT = "8080";
            };
            environmentFiles = [ config.sops.secrets.junimoserver.path ];
            volumes = [
              "/etc/localtime:/etc/localtime:ro"
              "${installPath}/game:/data/game"
              "${installPath}/saves:/config/xdg/config/StardewValley"
              "${installPath}/settings:/data/settings"
              "${installPath}/diagnostics:/data/diagnostics"
            ];
            networks = [ network ];
            dependsOn = [ "junimoserver-steam-auth" ];
            extraOptions = [
              "--tty"
              "--interactive"
            ];
          };

          junimoserver-steam-auth = {
            autoStart = true;
            image = "docker.io/sdvd/steam-service:preview";
            pull = "always";
            environment = {
              PORT = "3001";
              USER_ID = "1000";
              GROUP_ID = "1000";
            };
            environmentFiles = [ config.sops.secrets.junimoserver.path ];
            volumes = [
              "/etc/localtime:/etc/localtime:ro"
              "${installPath}/game:/data/game"
              "${installPath}/steam-session:/data/steam-session"
            ];
            networks = [ network ];
            extraOptions = [
              "--tty"
              "--interactive"
            ];
          };
        };
      };

      systemd.services = {
        podman-network-junimoserver = {
          description = "Create JunimoServer Podman network";
          wantedBy = [ "multi-user.target" ];
          serviceConfig = {
            Type = "oneshot";
            RemainAfterExit = true;
          };
          script = ''
            ${lib.getExe pkgs.podman} network exists ${network} ||
              ${lib.getExe pkgs.podman} network create ${network}
          '';
        };

        podman-junimoserver = {
          after = [ "podman-network-junimoserver.service" ];
          requires = [ "podman-network-junimoserver.service" ];
        };

        podman-junimoserver-steam-auth = {
          after = [ "podman-network-junimoserver.service" ];
          requires = [ "podman-network-junimoserver.service" ];
        };
      };

      environment.etc."timezone".text = "${config.time.timeZone}\n";

      systemd.tmpfiles.rules = [
        "d ${installPath} 0755 root root -"
        "d ${installPath}/game 0755 1000 1000 -"
        "d ${installPath}/saves 0755 1000 1000 -"
        "d ${installPath}/settings 0755 1000 1000 -"
        "d ${installPath}/diagnostics 0755 1000 1000 -"
        "d ${installPath}/steam-session 0755 1000 1000 -"
      ];
    };
}
