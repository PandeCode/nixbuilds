# koreader plugin that browses a suwayomi server and downloads its manga. it
# goes into koreader's plugins folder
{
  lib,
  stdenvNoCC,
  fetchurl,
  unzip,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "suwayomi-koplugin";
  version = "1.5.1";

  src = fetchurl {
    url = "https://github.com/LK4D4/suwayomi.koplugin/releases/download/v${finalAttrs.version}/suwayomi.koplugin-v${finalAttrs.version}.zip";
    hash = "sha256-VJWf8hWaqTfICp45CoSwviDZvw/RjFcBSLFz1CsGhyU=";
  };

  nativeBuildInputs = [ unzip ];

  dontBuild = true;

  installPhase = ''
    runHook preInstall
    mkdir -p $out/suwayomi.koplugin
    cp -r . $out/suwayomi.koplugin
    runHook postInstall
  '';

  meta = {
    description = "Suwayomi client for KOReader";
    homepage = "https://github.com/LK4D4/suwayomi.koplugin";
    # the repo has no license
    license = lib.licenses.unfree;
    platforms = lib.platforms.all;
  };
})
