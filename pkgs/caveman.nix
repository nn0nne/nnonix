{
  stdenvNoCC,
  fetchurl,
  makeWrapper,
  nodejs,
}:
# @caveman-ai/cli tidak punya dependensi dan tarball npm-nya sudah berisi hasil
# build (dist/), jadi tidak perlu buildNpmPackage: cukup unpack + wrap dengan node.
stdenvNoCC.mkDerivation rec {
  pname = "caveman";
  version = "5.1.0";

  src = fetchurl {
    url = "https://registry.npmjs.org/@caveman-ai/cli/-/cli-${version}.tgz";
    hash = "sha512-yLKXjT3N4tqO+2APLJSdqg/hXd3Cuwp8Wi1sZv7TaxTO9jENdyKSDTOmY++CDxTlfwX/OjBK9pdUPn1/c7gkHQ==";
  };

  sourceRoot = "package";
  nativeBuildInputs = [makeWrapper];
  dontBuild = true;

  installPhase = ''
    runHook preInstall
    mkdir -p $out/lib/caveman $out/bin
    cp -r . $out/lib/caveman
    makeWrapper ${nodejs}/bin/node $out/bin/caveman \
      --add-flags $out/lib/caveman/dist/index.js
    ln -s caveman $out/bin/cave
    runHook postInstall
  '';

  meta.mainProgram = "caveman";
}
