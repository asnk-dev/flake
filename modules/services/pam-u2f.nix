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
      keySettings = {
        origin = "pam://${config.networking.hostName}";
        authfile = "/var/lib/pam-u2f/keys";
        authpending_file = "";
        userpresence = 1;
        cue = true;
      };
      keyUser = order: {
        inherit order;
        control = "[success=ignore default=1]";
        modulePath = "${config.security.pam.package}/lib/security/pam_succeed_if.so";
        args = [
          "quiet"
          "user"
          "="
          user.username
        ];
      };
      withNativeKey = name: {
        u2f = {
          enable = true;
          control = "sufficient";
        };
        rules.auth = {
          key-user = keyUser (config.security.pam.services.${name}.rules.auth.u2f.order - 1);
          u2f.settings = lib.mkForce keySettings;
        };
      };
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
            key-user = keyUser (order - 3);
            security-key = {
              order = order - 2;
              control = "sufficient";
              modulePath = "${pkgs.pam_u2f}/lib/security/pam_u2f.so";
              settings = keySettings;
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
      security.pam.services =
        lib.genAttrs (logins ++ locks) withKey // lib.genAttrs [ "sudo" "polkit-1" ] withNativeKey;
      systemd.services."polkit-agent-helper@" = lib.mkIf config.security.polkit.enable {
        serviceConfig.ProtectHome = lib.mkForce "yes";
      };
      environment.systemPackages = [ pkgs.pam_u2f ];
      users.groups.pam-u2f.members = [ user.username ];
      systemd.tmpfiles.rules = [
        "d /var/lib/pam-u2f 0710 root pam-u2f -"
        "z /var/lib/pam-u2f/keys 0640 root pam-u2f -"
      ];
    };
}
