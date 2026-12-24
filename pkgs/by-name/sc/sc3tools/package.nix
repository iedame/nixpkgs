{
  lib,
  rustPlatform,
  fetchFromGitHub,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "sc3tools";
  version = "2.5.0";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "CommitteeOfZero";
    repo = "sc3tools";
    tag = finalAttrs.version;
    hash = "sha256-JSm8x8aA+ObQ7x7Vc6XtAQ32l5a1qAFwBQPtlbjT7Xg=";
  };

  # Upstream does not ship a Cargo.lock
  cargoLock.lockFile = ./Cargo.lock;

  postPatch = ''
    ln -s ${finalAttrs.cargoDeps.lockFile} Cargo.lock

    # Fix wrongly escaped characters in the test data
    substituteInPlace src/text.rs \
      --replace-fail '\\u{E12F}' '\uE12F' \
      --replace-fail '\\u{E2AF}' '\uE2AF'
  '';

  checkFlags = [
    # Outdated, they expect an error for values that are now supported
    "--skip=sc3::tests::unrecognized_instr"
    "--skip=text::tests::decode_invalid"
  ];

  passthru.updateScript = nix-update-script { extraArgs = [ "--generate-lockfile" ]; };

  meta = {
    description = "Tool for extracting and modifying text in MAGES. engine scripts";
    homepage = "https://github.com/CommitteeOfZero/sc3tools";
    changelog = "https://github.com/CommitteeOfZero/sc3tools/releases/tag/${finalAttrs.version}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ iedame ];
    mainProgram = "sc3tools";
  };
})
