# nixpkgs has it too, but updates it a few times a year; extensions and
# sources need newer servers than that. the web page is inside the jar
{
  lib,
  stdenvNoCC,
  fetchurl,
  makeWrapper,
  # the java its own releases come with
  jdk25_headless,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "suwayomi-server";
  version = "2.4.2373";

  src = fetchurl {
    url = "https://github.com/Suwayomi/Suwayomi-Server/releases/download/v${finalAttrs.version}/Suwayomi-Server-v${finalAttrs.version}.jar";
    hash = "sha256-3QXVI8x4W3rPkMn+rAvITFPV+zr1qyozZTZG4gduUhc=";
  };

  strictDeps = true;
  dontUnpack = true;
  nativeBuildInputs = [ makeWrapper ];

  # settings go in JDK_JAVA_OPTIONS as -Dsuwayomi.tachidesk.config.server.<name>,
  # since java reads no options after the jar
  installPhase = ''
    runHook preInstall
    makeWrapper ${lib.meta.getExe jdk25_headless} $out/bin/suwayomi-server \
      --add-flags "-jar $src"
    runHook postInstall
  '';

  meta = {
    description = "Manga server that runs Mihon (Tachiyomi) extensions";
    homepage = "https://github.com/Suwayomi/Suwayomi-Server";
    changelog = "https://github.com/Suwayomi/Suwayomi-Server/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mpl20;
    mainProgram = "suwayomi-server";
    platforms = jdk25_headless.meta.platforms;
    sourceProvenance = [ lib.sourceTypes.binaryBytecode ];
  };
})
