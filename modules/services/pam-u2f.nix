_: {
  nixos =
    {
      config,
      lib,
      pkgs,
      user,
      ...
    }:
    let
      inherit (config.services) displayManager;
      logins =
        lib.optional displayManager.plasma-login-manager.enable "plasmalogin"
        ++ lib.optional displayManager.gdm.enable "gdm-password";
      locks =
        lib.optional config.services.desktopManager.plasma6.enable "kde"
        ++ lib.optional config.programs.sway.enable "swaylock";
      withKey =
        name:
        let
          auth = config.security.pam.services.${name}.rules.auth;
          login = lib.elem name logins;
          order = if login then auth.login.order else auth.unix-early.order or auth.unix.order;
        in
        {
          allowNullPassword = lib.mkForce false;
          rules.auth = {
            key-user = {
              order = order - 3;
              control = "[success=ignore default=1]";
              modulePath = "${config.security.pam.package}/lib/security/pam_succeed_if.so";
              args = [
                "quiet"
                "user"
                "="
                user.username
              ];
            };
            security-key = {
              order = order - 2;
              control = "sufficient";
              modulePath = "${pkgs.pam_u2f}/lib/security/pam_u2f.so";
              settings = {
                origin = "pam://${config.networking.hostName}";
                authfile = "/var/lib/pam-u2f/keys";
                authpending_file = "";
                userpresence = 1;
                cue = true;
              };
            };
            check-password = lib.mkIf login {
              order = order - 1;
              control = "requisite";
              modulePath = config.security.pam.pam_unixModulePath;
            };
          };
        };
    in
    {
      security.pam.services = lib.genAttrs (logins ++ locks) withKey;
      environment.systemPackages = [ pkgs.pam_u2f ];
      users.groups.pam-u2f.members = [ user.username ];
      systemd.tmpfiles.rules = [
        "d /var/lib/pam-u2f 0710 root pam-u2f -"
        "z /var/lib/pam-u2f/keys 0640 root pam-u2f -"
      ];
    };
}
