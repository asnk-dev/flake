let
  installPath = "/var/lib/valleyserver";
in
{
  nixos = _: {
    virtualisation.oci-containers = {
      backend = "podman";
      containers.valleyserver = {
        autoStart = true;
        image = "docker.io/lixeer/valley-server:v26.5";
        pull = "missing";
        ports = [
          "24642:24642/udp"
          "5800:5800"
          "5900:5900"
          "29103:29103"
        ];
        volumes = [
          "/etc/localtime:/etc/localtime:ro"
          "${installPath}/mods:/content/Stardew Valley/Mods"
          "${installPath}/saves:/root/.config/StardewValley/Saves"
        ];
        extraOptions = [
          "--tty"
          "--interactive"
        ];
      };
    };

    systemd.tmpfiles.rules = [
      "d ${installPath} 0755 root root -"
      "d ${installPath}/mods 0755 root root -"
      "d ${installPath}/saves 0755 root root -"
    ];
  };
}
