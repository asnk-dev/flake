{ inputs, ... }:
{
  imports = with inputs.self.aspects; [
    zed
    vscode
    podman
    yubico
    opendesign
    (flatpak.withPackages [
      "com.usebruno.Bruno"
      "com.termius.Termius"
      "com.redis.RedisInsight"
      "org.apache.directory.studio"
      "com.bambulab.BambuStudio"
    ])
  ];
  nixos = {
    programs.nix-ld.enable = true;
    nixpkgs.config = {
      android_sdk.accept_license = true;
      permittedInsecurePackages = [ "rider-2026.2.4" ];
    };
  };
  home =
    { pkgs, ... }:
    {
      home.packages = with pkgs; [
        b4
        lens
        winbox
        terraform
        unstable.podman-desktop
        unstable.android-tools
        (unstable.android-studio.withSdk
          (unstable.androidenv.composeAndroidPackages {
            includeEmulator = true;
            includeSystemImages = true;
            platformVersions = [ "36" ];
            systemImageTypes = [ "google_apis_playstore" ];
            abiVersions = [ "x86_64" ];
          }).androidsdk
        )
        unstable.jetbrains.idea
        unstable.jetbrains.datagrip
        unstable.jetbrains.gateway
        unstable.jetbrains.rider
        (import inputs.nixpkgs-unstable {
          inherit (pkgs.stdenv.hostPlatform) system;
          config = pkgs.config // {
            cudaSupport = true;
          };
        }).blender
        unstable.godot-mono
      ];
    };
}
