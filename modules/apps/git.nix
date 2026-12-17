_: {
  nixos =
    { config, user, ... }:
    {
      programs.git.enable = true;

      sops.secrets.gmail-app-password = {
        sopsFile = ../secrets/gmail-app.yaml;
        format = "yaml";
        key = "password";
      };

      sops.templates."git-smtp.ini" = {
        owner = user.username;
        mode = "0400";
        content = ''
          [sendemail "gmail"]
              smtpPass = ${config.sops.placeholder.gmail-app-password}
        '';
      };
    };
  home =
    {
      identity,
      nixosConfig,
      user,
      ...
    }:
    {
      programs.git = {
        enable = true;
        lfs.enable = true;
        includes = [
          { path = nixosConfig.sops.templates."git-smtp.ini".path; }
        ];
        signing = {
          format = "ssh";
          signByDefault = true;
          allowedSigners = ''
            ${user.email} namespaces="git" ${identity.sshKeys.sugar.primary.publicKey}
          '';
        };
        settings = {
          core = {
            editor = "nvim";
            autocrlf = "input";
            preloadindex = true;
            fscache = true;
          };
          user = {
            name = user.fullName;
            inherit (user) email;
          };
          sendemail.gmail = {
            smtpServer = "smtp.gmail.com";
            smtpServerPort = 465;
            smtpEncryption = "ssl";
            smtpUser = user.email;
          };
          b4 = {
            sendemail-identity = "gmail";
            send-no-patatt-sign = false;
            send-endpoint-web = "https://lkml.kernel.org/_b4_submit";
          };
          init.defaultBranch = "main";
          color.ui = "auto";
          credential.helper = "store";
        };
      };
    };
}
