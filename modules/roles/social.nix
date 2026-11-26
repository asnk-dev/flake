{ inputs, ... }:
{
  imports = with inputs.self.aspects; [
    halloy
    wechat
    (flatpak.withPackages [
      "com.teamspeak.TeamSpeak3"
      "com.discordapp.Discord"
      "org.telegram.desktop"
      "com.rtosta.zapzap"
      "org.gnome.Fractal"
    ])
  ];

  home =
    { lib, pkgs, ... }:
    {
      home.packages = with pkgs.unstable; [
        (qq.overrideAttrs (
          old:
          lib.optionalAttrs
            (stdenv.hostPlatform.system == "x86_64-linux" && old.version == "3.2.34-2026-09-24")
            {
              version = "3.2.35-2026-11-03";
              src = fetchurl {
                url = "https://qqdl.gtimg.cn/qqfile/QQNT/9.9.37/beta/816b3c79/linuxqq_3.2.35-54395_amd64.deb";
                hash = "sha256-feA4YjJ6u9FtonEwQTaYyVF3grJxlK/Fk7w6v5tV+aw=";
              };
            }
        ))
      ];
    };
}
