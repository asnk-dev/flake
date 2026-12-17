{ lib, ... }:
{
  options.identity = {
    sshKeys.sugar = lib.mkOption {
      type = lib.types.attrs;
      readOnly = true;
      description = "Ordered SSH login and Git signing credentials for sugar.";
    };

    gpgKeys = lib.mkOption {
      type = lib.types.attrsOf (
        lib.types.submodule {
          options = {
            fingerprint = lib.mkOption {
              type = lib.types.str;
              description = "GPG fingerprint or long key ID.";
            };
          };
        }
      );
      default = { };
      description = "Globally named GPG identities.";
    };
  };
}
