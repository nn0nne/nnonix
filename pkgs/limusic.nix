{
  lib,
  stdenv,
  fetchurl,
  dpkg,
  autoPatchelfHook,
  wrapGAppsHook3,
  webkitgtk_4_1,
  libsoup_3,
  gtk3,
  glib,
  cairo,
  gdk-pixbuf,
  dbus,
  openssl,
  mpv-unwrapped,
  gst_all_1,
  librsvg,
  glib-networking,
}:
# Mengikuti PKGBUILD limusic-bin (AUR): ekstrak .deb rilis resmi ke $out.
stdenv.mkDerivation rec {
  pname = "limusic";
  version = "1.5.0";

  src = fetchurl {
    url = "https://github.com/SimoHypers/limusic/releases/download/v${version}/limusic_${version}_amd64.deb";
    sha256 = "a4627e5b3eafcdcea89349590d28bc61a65fb3215f3a782cfab4d8997b31d4ed";
  };

  nativeBuildInputs = [dpkg autoPatchelfHook wrapGAppsHook3];

  buildInputs = [
    webkitgtk_4_1
    libsoup_3
    gtk3
    glib
    cairo
    gdk-pixbuf
    dbus
    openssl
    mpv-unwrapped
    librsvg
    glib-networking
    gst_all_1.gstreamer
    gst_all_1.gst-plugins-base
    gst_all_1.gst-plugins-good
  ];

  unpackPhase = "dpkg-deb -x $src .";
  dontBuild = true;

  installPhase = ''
    runHook preInstall
    mkdir -p $out
    cp -r usr/* $out/
    runHook postInstall
  '';

  meta = {
    description = "Native desktop YouTube Music client (Tauri, libmpv)";
    homepage = "https://github.com/SimoHypers/limusic";
    license = lib.licenses.gpl3Plus;
    platforms = ["x86_64-linux"];
    mainProgram = "limusic-app";
  };
}
