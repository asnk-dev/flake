{ inputs, ... }:
{
  imports = with inputs.self.aspects; [
    _1password
    avahi
    fcitx5
    fido-ssh
    fish
    fonts
    git
    gnupg
    kitty
    netbird-app
    neovim
    printing
    starship
    unix-tools
    (flatpak.withPackages [
      "com.github.tchx84.Flatseal"
      "io.github.flattool.Warehouse"
      "net.davidotek.pupgui2"
      "net.agalwood.Motrix"
      "org.jellyfin.JellyfinDesktop"
      "org.localsend.localsend_app"
      "io.gitlab.adhami3310.Impression"
      "org.gnome.Brasero"
      "org.gnome.NetworkDisplays"
      "hu.irl.cameractrls"
      "org.videolan.VLC"
      "com.github.wwmm.easyeffects"
      "com.usebottles.bottles"
    ])
  ];

  nixos = { pkgs, ... }: {
    services.udev.packages = with pkgs; [
      wooting-udev-rules
    ];
  };

  home =
    { pkgs, ... }:
    {
      stylix.targets = {
        gtk.enable = true;
        qt.enable = true;
      };

      gtk.colorScheme = "dark";

      stylix.targets.mpv.enable = true;

      home.packages = with pkgs; [
        mpv
        ffmpeg
        obs-studio
        tor-browser
        google-chrome
        (parsec-bin.overrideAttrs (_: {
          src = fetchurl {
            name = "parsec-linux.deb";
            url = "https://builds.parsec.app/package/parsec-linux.deb?versionId=8u4kruV4T47eBaYN3q.YOJ.QjJnGfr_0";
            hash = "sha256-8Wkbo6l1NGBPX2QMJszq+u9nLM96tu7WYRTQq6/CzM8=";
          };
        }))
        veracrypt
        unstable.splayer-next
      ];
    };
}
