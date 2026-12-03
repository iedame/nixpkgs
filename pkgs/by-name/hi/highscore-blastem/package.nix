{
  lib,
  stdenv,
  fetchFromGitHub,
  meson,
  ninja,
  pkg-config,
  python3,
  libhighscore,
  zlib,
  zstd,
  unstableGitUpdater,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "highscore-blastem";
  version = "0-unstable-2026-11-17";

  src = fetchFromGitHub {
    owner = "highscore-emu";
    repo = "blastem-highscore";
    rev = "8212fd041844b8b65ca7a968773513efad4e11bf";
    hash = "sha256-ZxYkgPIbjJTg+YU4lFebD4pzoutzrVBlsZjUl4mgM0g=";
  };

  sourceRoot = "${finalAttrs.src.name}/highscore";

  postPatch = ''
    chmod u+w ../cpu_dsl.py
    patchShebangs gen-cpu.sh gen-db.sh ../cpu_dsl.py

    substituteInPlace meson.build \
      --replace-fail "run_command('git', 'describe', '--always', '--dirty').stdout().strip()" \
        "'${finalAttrs.src.rev}'"
  '';

  nativeBuildInputs = [
    meson
    ninja
    pkg-config
    python3
  ];

  buildInputs = [
    libhighscore
    zlib
    zstd
  ];

  passthru.updateScript = unstableGitUpdater {
    hardcodeZeroVersion = true;
  };

  meta = {
    description = "Port of BlastEm to Highscore";
    homepage = "https://github.com/highscore-emu/blastem-highscore";
    license = lib.licenses.gpl3Plus;
    inherit (libhighscore.meta) maintainers platforms;
  };
})
