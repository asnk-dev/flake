_: {
  nixos = {
    stylix.targets.plymouth = {
      enable = true;
      logoAnimated = false;
    };
    boot = {
      plymouth = {
        enable = true;
      };
      consoleLogLevel = 3;
      kernelParams = [
        "quiet"
        "splash"
        "udev.log_level=3"
        "rd.udev.log_level=3"
        "rd.systemd.show_status=false"
      ];
    };
  };
}
