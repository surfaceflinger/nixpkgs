{
  curl,
  fetchurl,
  genericUpdater,
  installShellFiles,
  lib,
  libmpdclient,
  pkg-config,
  qt6,
  stdenv,
  writeShellScript,
  xmlstarlet,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "quimup";
  version = "2.1.2";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchurl {
    url = "https://downloads.sourceforge.net/project/quimup/Quimup%20${finalAttrs.version}/quimup_${finalAttrs.version}_source.tar.gz";
    hash = "sha256-ZD/dvQ06z78IVhnMK+BajBSYMU3nlseJQmQSDUesb1Y=";
  };

  nativeBuildInputs = [
    installShellFiles
    pkg-config
    qt6.qmake
    qt6.wrapQtAppsHook
  ];

  buildInputs = [
    libmpdclient
    qt6.qtbase
    qt6.qtsvg
  ];

  # The tarball ships binaries built on the maintainer's machine.
  postPatch = ''
    rm -rf build Makefile .qmake.stash
    substituteInPlace RPM_DEB_build/share/applications/Quimup.desktop \
      --replace-fail "Exec=/usr/bin/quimup" "Exec=quimup"
  '';

  installPhase = ''
    runHook preInstall

    install -Dm755 quimup $out/bin/quimup
    install -Dm644 RPM_DEB_build/share/applications/Quimup.desktop $out/share/applications/quimup.desktop
    installManPage RPM_DEB_build/share/man/man1/quimup.1

    for size in 32x32 64x64 128x128; do
      install -Dm644 RPM_DEB_build/share/icons/hicolor/$size/apps/quimup.png \
        $out/share/icons/hicolor/$size/apps/quimup.png
    done
    install -Dm644 RPM_DEB_build/share/icons/hicolor/scalable/apps/quimup.svg \
      $out/share/icons/hicolor/scalable/apps/quimup.svg

    install -Dm644 COPYING $out/share/licenses/quimup/COPYING
    install -Dm644 RPM_DEB_build/share/doc/quimup/{readme,faq,changelog} -t $out/share/doc/quimup

    runHook postInstall
  '';

  # SourceForge hosts no git repository, so versions come from the release RSS feed.
  passthru.updateScript = genericUpdater {
    versionLister = writeShellScript "list-quimup-versions" ''
      ${lib.getExe curl} --fail --silent --show-error --location 'https://sourceforge.net/projects/quimup/rss?path=/' \
        | ${lib.getExe xmlstarlet} sel -t \
          -m '//item[contains(title, "_source.tar.gz")]' \
          -v 'substring-before(substring-after(title, "quimup_"), "_source.tar.gz")' -n
    '';
  };

  meta = {
    description = "Qt6 client for the Music Player Daemon (MPD)";
    homepage = "https://sourceforge.net/projects/quimup/";
    license = lib.licenses.gpl3Plus;
    platforms = lib.platforms.linux;
    mainProgram = "quimup";
    maintainers = with lib.maintainers; [ surfaceflinger ];
  };
})
