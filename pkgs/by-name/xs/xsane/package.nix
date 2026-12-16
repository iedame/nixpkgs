{
  lib,
  stdenv,
  fetchFromGitLab,
  autoreconfHook,
  gettext,
  pkg-config,
  wrapGAppsHook3,
  gtk3,
  lcms2,
  libjpeg,
  libpng,
  libtiff,
  sane-backends,
  xdg-utils,
  zlib,
  gimpSupport ? false,
  gimp,
  nix-update-script,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "xsane";
  version = "0.999-unstable-2026-08-18";

  src = fetchFromGitLab {
    owner = "frontend";
    group = "sane-project";
    repo = "xsane";
    rev = "24a6b79964233aa89d003386cbe008648a74e05a";
    hash = "sha256-0xRmfZmvlubUFAGbwdilj8x0WTmd94/M4tsJh6yQRJw=";
  };

  patches = [
    # Fixes GTK 3 regressions, and installs the images xsane loads at runtime
    # and sets the paths it loads them from
    # https://gitlab.com/sane-project/frontend/xsane/-/merge_requests/44
    ./fix-gtk3-regressions.patch
  ];

  strictDeps = true;
  __structuredAttrs = true;

  postPatch = ''
    # Open the online help with the desktop's browser when BROWSER is unset
    substituteInPlace src/xsane.h \
      --replace-fail 'define DEFAULT_BROWSER "netscape"' 'define DEFAULT_BROWSER "${lib.getExe' xdg-utils "xdg-open"}"'
  '';

  nativeBuildInputs = [
    autoreconfHook
    gettext
    pkg-config
    wrapGAppsHook3
  ];

  buildInputs = [
    gtk3
    lcms2
    libjpeg
    libpng
    libtiff
    sane-backends
    zlib
  ]
  ++ lib.optional gimpSupport gimp;

  configureFlags = [ (lib.enableFeature gimpSupport "gimp") ];

  # The rest of what 0.999 installed: the license text, the online help, the
  # desktop entry and its icons
  postInstall = ''
    install -Dm644 src/xsane-gpl.txt -t $out/share/sane/xsane
    install -Dm644 doc/*.html doc/*.jpg -t $out/share/doc/xsane
    install -Dm644 src/xsane.desktop -t $out/share/applications
    for size in 16 32 48; do
      install -Dm644 src/xsane-''${size}x''${size}.png \
        $out/share/icons/hicolor/''${size}x''${size}/apps/xsane.png
    done
  '';

  passthru.updateScript = nix-update-script { extraArgs = [ "--version=branch" ]; };

  meta = {
    homepage = "http://www.sane-project.org/";
    description = "Graphical scanning frontend for sane";
    mainProgram = "xsane";
    license = lib.licenses.gpl2Plus;
    platforms = lib.platforms.linux;
  };
})
