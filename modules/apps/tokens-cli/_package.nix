{
  lib,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  versionCheckHook,
  openssl,
  sqlite,
  zstd,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "tokens";
  version = "27.2.1";

  src = fetchFromGitHub {
    owner = "missuo";
    repo = "tokens";
    tag = "v${finalAttrs.version}";
    hash = "sha256-XnhtKfrthsnT9fZWsU+eYxMyaTUl3gBfetXmTj3D8/Y=";
  };

  sourceRoot = "${finalAttrs.src.name}/cli";

  cargoHash = "sha256-upFKCDSTP7kG+3DzZO2GzCFPwVBJ9jAZ5fpwtkWRSRk=";

  cargoBuildFlags = [
    "-p"
    "tokens-cli"
    "--bin"
    "tokens"
  ];

  checkFlags = [ "--skip=i18n::tests::a_missing_key_is_loud_in_development" ];

  nativeBuildInputs = [ pkg-config ];

  buildInputs = [
    openssl
    sqlite
    zstd
  ];

  env = {
    OPENSSL_NO_VENDOR = 1;
    LIBSQLITE3_SYS_USE_PKG_CONFIG = 1;
    ZSTD_SYS_USE_PKG_CONFIG = 1;
  };

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  meta = {
    description = "Track and compare AI coding assistant token usage";
    homepage = "https://tokens.ci";
    changelog = "https://github.com/missuo/tokens/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    mainProgram = "tokens";
    platforms = lib.platforms.unix;
  };
})
