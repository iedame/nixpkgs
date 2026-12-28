{
  lib,
  stdenv,
  fetchFromGitHub,
  ffmpeg_7,
  freetype,
  makeBinaryWrapper,
  mbedtls,
  moltenvk,
  pkg-config,
  unstableGitUpdater,
  meta,
  passthru,
}:

# The latest release only builds with Xcode on darwin. Use package.nix again
# once there is a release with `make bundle`.
stdenv.mkDerivation (finalAttrs: {
  pname = "retroarch-bare";
  version = "1.22.2-unstable-2026-12-28";

  src = fetchFromGitHub {
    owner = "libretro";
    repo = "RetroArch";
    rev = "a72a6593f26797a26a8e8c157d4a72d845364719";
    hash = "sha256-z3TQMLK0q+SAMMSV5nrFlf1yv8INOoq6+LINoksNpwk=";
  };

  postPatch = ''
    # Prebuilt, installPhase adds the one from nixpkgs instead
    rm -r pkg/apple/Frameworks/MoltenVK.xcframework

    # Upstream's app defaults to Vulkan too, but only when Metal is enabled
    substituteInPlace configuration.c \
      --replace-fail '#if defined(HAVE_METAL)' '#if defined(HAVE_METAL) || defined(HAVE_VULKAN)'

    substituteInPlace pkg/apple/OSX/Info_Metal.plist \
      --replace-fail '<key>CFBundleIdentifier</key>' \
        '<key>CFBundleIconFile</key><string>retroarch</string><key>CFBundleIdentifier</key>'
  '';

  nativeBuildInputs = [
    makeBinaryWrapper
    pkg-config
  ];

  buildInputs = [
    ffmpeg_7
    freetype
    mbedtls
  ];

  enableParallelBuilding = true;

  configureFlags = [
    "--disable-update_assets"
    "--disable-update_core_info"
    "--disable-update_cores"
    "--enable-mbedtls"
    # Needs the Metal compiler of Xcode
    "--disable-metal"
    "--disable-qt"
    "--disable-sdl"
    "--disable-sdl2"
  ];

  # The linker already signs the binary, sigtool can't sign bundles
  makeFlags = [
    "MACOS_LEGACY=1"
    "MINVERFLAGS=-mmacosx-version-min=${stdenv.hostPlatform.darwinMinVersion}"
  ];

  buildFlags = [ "bundle" ];

  installPhase = ''
    runHook preInstall

    mkdir -p $out/Applications
    cp -r RetroArch.app $out/Applications
    install -Dm644 media/retroarch.icns -t $out/Applications/RetroArch.app/Contents/Resources
    # Some cores load it by name too, from the rpath of RetroArch
    mkdir $out/Applications/RetroArch.app/Contents/Frameworks
    ln -s ${lib.getLib moltenvk}/lib/libMoltenVK.dylib \
      $out/Applications/RetroArch.app/Contents/Frameworks/MoltenVK
    makeWrapper $out/Applications/RetroArch.app/Contents/MacOS/RetroArch $out/bin/retroarch

    runHook postInstall
  '';

  passthru = passthru // {
    updateScript = unstableGitUpdater {
      # The last release is too many commits ago for a shallow clone
      shallowClone = false;
      tagPrefix = "v";
    };
  };

  meta = meta // {
    # Makes meta.position, and so the updateScript, point to this file
    inherit (meta) description;
    changelog = "https://github.com/libretro/RetroArch/blob/${finalAttrs.src.rev}/CHANGES.md";
  };
})
