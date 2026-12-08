_: {
  nixos =
    { config, pkgs, ... }:
    {
      services.openbao = {
        enable = true;
        plugins = [ pkgs.openbaoPlugins.kms-pkcs11 ];
        settings = {
          ui = true;
          cluster_addr = "https://127.0.0.1:8201";
          listener.local = {
            type = "tcp";
            address = "127.0.0.1:8200";
            cluster_address = "127.0.0.1:8201";
            tls_disable = true;
          };
          storage.raft = {
            path = "/var/lib/openbao";
            node_id = config.networking.hostName;
          };
          seal.pkcs11 = {
            lib = "${pkgs.yubihsm-shell}/lib/pkcs11/yubihsm_pkcs11.so";
            token_label = "YubiHSM";
            key_label = "bao-seal-aster";
            mechanism = "CKM_RSA_PKCS_OAEP";
            rsa_oaep_hash = "sha256";
            pin = "file:///run/credentials/openbao.service/seal-pin";
          };
        };
      };

      systemd.services.openbao = {
        after = [
          "sops-install-secrets.service"
          "yubihsm-connector.service"
        ];
        wants = [ "yubihsm-connector.service" ];
        environment = {
          YUBIHSM_PKCS11_CONF = pkgs.writeText "yubihsm_pkcs11.conf" ''
            connector=http://127.0.0.1:12345
          '';
          BAO_PKCS11_ALIASES = "yubihsm=${pkgs.yubihsm-shell}/lib/pkcs11/yubihsm_pkcs11.so";
        };
        serviceConfig.RestartSec = "15s";
      };
    };
}
