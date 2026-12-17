{ config, lib, ... }:
let
  credentials = [
    {
      name = "sugar";
      role = "login";
      publicKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIFn+9chajy5m/jz1WjdBuiKQ9rDX9C+FeC5SKwu2mBpb";
    }
    {
      name = "id_bio_login";
      role = "login";
      agent = true;
      publicKey = "sk-ssh-ed25519@openssh.com AAAAGnNrLXNzaC1lZDI1NTE5QG9wZW5zc2guY29tAAAAIDJL2sYSpyMZOdpfmRzOPK4lSHttaZ+CDsV1xGTmx7keAAAACXNzaDpsb2dpbg==";
    }
    {
      name = "id_5cnfc_login";
      role = "login";
      agent = true;
      publicKey = "sk-ssh-ed25519@openssh.com AAAAGnNrLXNzaC1lZDI1NTE5QG9wZW5zc2guY29tAAAAIEmlhpvHGyVnL9WoqVy9vV/c8qT/EZbD2dO7KXzCsTV+AAAACXNzaDpsb2dpbg==";
    }
    {
      name = "id_bio_termius";
      role = "login";
      publicKey = "sk-ecdsa-sha2-nistp256@openssh.com AAAAInNrLWVjZHNhLXNoYTItbmlzdHAyNTZAb3BlbnNzaC5jb20AAAAIbmlzdHAyNTYAAABBBLBzQmXsAC67Gb8eO8+0c93qH5c5mBNTiDtpqz4hqZz2sUFVuNGC3ahRbDH8WsjObdFVQk9rWlYSdxDVS/u4jEQAAAALdGVybWl1cy5jb20=";
    }
    {
      name = "id_5cnfc_termius";
      role = "login";
      publicKey = "sk-ecdsa-sha2-nistp256@openssh.com AAAAInNrLWVjZHNhLXNoYTItbmlzdHAyNTZAb3BlbnNzaC5jb20AAAAIbmlzdHAyNTYAAABBBFmykmFDp35+SvNiaZxS5A6MbIvK9db9A6ZRTlw/kqefEWTMKmLPgnuTz6ILgrj5nKo6e0/smNfZwGXNplT6WCEAAAALdGVybWl1cy5jb20=";
    }
    {
      name = "id_bio_sign";
      role = "sign";
      primary = true;
      publicKey = "sk-ssh-ed25519@openssh.com AAAAGnNrLXNzaC1lZDI1NTE5QG9wZW5zc2guY29tAAAAIHdptSVm64T8cY9LB8jLSDN32CkmCasKZpuLwUbmFSXNAAAADHNzaDpnaXQtc2lnbg==";
    }
    {
      name = "id_5cnfc_sign";
      role = "sign";
      publicKey = "sk-ssh-ed25519@openssh.com AAAAGnNrLXNzaC1lZDI1NTE5QG9wZW5zc2guY29tAAAAIBIFieYyfrUChKJe95DgLDmTgRXvaX/mHtJL/vPByw8SAAAADHNzaDpnaXQtc2lnbg==";
    }
  ];
  login = builtins.filter (key: key.role == "login") credentials;
  agentLogin = builtins.filter (key: key.agent or false) login;
  primary =
    lib.findSingle (key: key.primary or false)
      (throw "Missing primary SSH signing credential for sugar")
      (throw "Multiple primary SSH signing credentials for sugar")
      credentials;
in
{
  flake.lib.sugarLoginKeys = config.identity.sshKeys.sugar.loginKeys;

  identity.sshKeys.sugar =
    assert lib.assertMsg (lib.allUnique (
      map (key: key.publicKey) credentials
    )) "SSH login and signing credentials must be distinct";
    assert lib.assertMsg (
      primary.role == "sign"
    ) "The primary SSH credential for sugar must have role sign";
    {
      inherit agentLogin primary;
      agentNames = map (key: key.name) (agentLogin ++ [ primary ]);
      loginKeys = map (
        key: lib.optionalString (lib.hasPrefix "sk-" key.publicKey) "verify-required " + key.publicKey
      ) login;
    };
}
