{
  lib,
  stdenvNoCC,
  fetchurl,
  _7zz,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "stremio";
  version = "5.1.26";

  src = fetchurl {
    url = "https://dl.strem.io/stremio-shell-macos/v${finalAttrs.version}/Stremio_arm64.dmg";
    hash = "sha256-+FKG8khW541xYOtJPm6GmUhxl5oQvAKqVUcMiTNG+7Q=";
  };

  # 7zz lit les .dmg HFS+ et APFS, undmg seulement HFS+
  nativeBuildInputs = [ _7zz ];

  unpackPhase = ''
    runHook preUnpack
    7zz x -snld "$src" -oextracted
    runHook postUnpack
  '';

  installPhase = ''
    runHook preInstall
    mkdir -p $out/Applications
    cp -R "$(find extracted -maxdepth 2 -name Stremio.app -type d | head -n1)" $out/Applications/
    runHook postInstall
  '';

  meta = {
    description = "Media center (official macOS build, repackaged)";
    homepage = "https://www.stremio.com";
    platforms = [ "aarch64-darwin" ];
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
})
