# how lightnovel-crawler reads each site. it downloads these at every start by
# itself; with LNCRAWL_SPECS_PATH set to this it uses them as they are here
{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
}:

stdenvNoCC.mkDerivation {
  pname = "lncrawl-sources";
  version = "0.1.6-unstable-2026-12-27";

  src = fetchFromGitHub {
    owner = "lncrawl";
    repo = "sources";
    rev = "93a8581b0eddf1f58164e96cfe5a3c01afb133ee";
    hash = "sha256-u16ajzY+zCPtxHPto29jUdCl6xUxXIDccCo+4n1SKeo=";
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
