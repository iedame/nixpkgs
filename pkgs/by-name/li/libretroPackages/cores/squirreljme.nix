{
  lib,
  cmake,
  fetchFromGitHub,
  mkLibretroCore,
}:
mkLibretroCore {
  core = "squirreljme";
  version = "0-unstable-2026-12-27";

  src = fetchFromGitHub {
    owner = "SquirrelJME";
    repo = "SquirrelJME";
    rev = "f297124c2bd48d59aeaf79802dc713c927561752";
    hash = "sha256-XYA0YqUngucYPkIYnavOWWHuHqi8CTQNvVehShn0h9U=";
  };

  sourceRoot = "source/nanocoat";

  extraNativeBuildInputs = [ cmake ];
  makefile = "Makefile";
  cmakeFlags = [ (lib.cmakeBool "SQUIRRELJME_SPECIAL_BUILD_LIBRETRO" true) ];
  postBuild = "cd bin";

  meta = {
    description = "Port of SquirrelJME to libretro";
    homepage = "https://github.com/SquirrelJME/SquirrelJME";
    license = lib.licenses.mpl20;
  };
}
