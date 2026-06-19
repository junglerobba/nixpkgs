{
  lib,
  stdenv,
  yarnConfigHook,
  yarnBuildHook,
  yarnInstallHook,
  fetchFromGitHub,
  fetchYarnDeps,
  jq,
  nodejs,
  nix-update-script,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "prettier-plugin-java";
  version = "2.12.0";

  src = fetchFromGitHub {
    owner = "jhipster";
    repo = "prettier-java";
    rev = "${finalAttrs.pname}@${finalAttrs.version}";
    hash = "sha256-PmUWpbbDpba5NM21mWntS1Rd/THjAGFSTR2jNmupIaU=";
  };

  yarnOfflineCache = fetchYarnDeps {
    yarnLock = finalAttrs.src + "/yarn.lock";
    hash = "sha256-UZbodVgf2+j7Xm5AppZOzqy5GDmBWDsAGyrFJyV0gAo=";
  };

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    yarnConfigHook
    yarnBuildHook
    yarnInstallHook
    nodejs
  ];

  # Move prettier from devDependencies to dependencies
  # Fixes error: Cannot find module 'prettier'
  preInstall = ''
     ${lib.getExe jq} '
      .dependencies.prettier = .peerDependencies.prettier
    ' package.json > package.json.tmp
    mv package.json.tmp package.json
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Prettier Java Plugin";
    homepage = "https://github.com/jhipster/prettier-java";
    changelog = "https://github.com/jhipster/prettier-java/blob/${finalAttrs.pname}@${finalAttrs.version}/CHANGELOG.md";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ junglerobba ];
  };
})
