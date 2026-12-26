# how lightnovel-crawler reads each site. it downloads these at every start by
# itself; with LNCRAWL_SPECS_PATH set to this it uses them as they are here
{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
}:

stdenvNoCC.mkDerivation {
  pname = "lncrawl-sources";
  version = "0.1.0-unstable-2026-12-26";

  src = fetchFromGitHub {
    owner = "lncrawl";
    repo = "sources";
    rev = "e97d1e7af9a8d2b62da399e3c6b46bf65e158eab";
    hash = "sha256-30uJoAdWrUFNguwq0IzfmGZjsEjLnCRI8LDHeVdva1k=";
    # saved pages of every site, for its own tests
    postFetch = "rm -rf $out/fixtures";
  };

  dontBuild = true;

  installPhase = ''
    runHook preInstall
    mkdir $out
    cp -r base disabled hooks specs $out
    runHook postInstall
  '';

  meta = {
    description = "Site definitions for lightnovel-crawler";
    homepage = "https://github.com/lncrawl/sources";
    license = lib.licenses.asl20;
    platforms = lib.platforms.all;
  };
}
