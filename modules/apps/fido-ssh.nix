_: {
  nixos =
    {
      identity,
      lib,
      pkgs,
      user,
      ...
    }:
    {
      sops.secrets = lib.genAttrs identity.sshKeys.sugar.agentNames (name: {
        sopsFile = ../secrets/fido + "/${name}.enc";
        format = "binary";
        owner = user.username;
        mode = "0400";
      });

      programs.ssh = {
        startAgent = true;
        enableAskPassword = true;
        askPassword = "${pkgs.openssh-askpass}/libexec/gtk-ssh-askpass";
      };

      environment.variables.SSH_ASKPASS_REQUIRE = "prefer";
    };

  home =
    {
      identity,
      lib,
      nixosConfig,
      pkgs,
      ...
    }:
    let
      inherit (identity.sshKeys.sugar) agentLogin agentNames primary;
      publicKeyFile = key: toString (pkgs.writeText "${key.name}.pub" "${key.publicKey}\n");
      sshAdd = lib.getExe' nixosConfig.programs.ssh.package "ssh-add";
      handles = map (name: nixosConfig.sops.secrets.${name}.path) agentNames;
      session = [
        "graphical-session.target"
        "ssh-agent.service"
      ];
    in
    {
      systemd.user.sessionVariables = {
        SSH_AUTH_SOCK = "$XDG_RUNTIME_DIR/ssh-agent";
        inherit (nixosConfig.environment.variables) SSH_ASKPASS SSH_ASKPASS_REQUIRE;
      };

      systemd.user.services.fido-ssh = {
        Unit = {
          Description = "Add FIDO SSH keys to the OpenSSH agent";
          After = session;
          PartOf = session;
          Requires = [ "ssh-agent.service" ];
        };
        Service = {
          Type = "oneshot";
          RemainAfterExit = true;
          Environment = "SSH_AUTH_SOCK=%t/ssh-agent";
          ExecStart = "${sshAdd} -q -k ${lib.escapeShellArgs handles}";
        };
        Install.WantedBy = [ "graphical-session.target" ];
      };

      programs.ssh.settings."*" = {
        IdentityFile = map publicKeyFile agentLogin;
        IdentitiesOnly = true;
        IdentityAgent = "SSH_AUTH_SOCK";
        AddKeysToAgent = "no";
      };
      programs.git.signing.key = "key::${primary.publicKey}";
    };
}
