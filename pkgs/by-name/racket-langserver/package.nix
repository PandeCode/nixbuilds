{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
  fetchurl,
  makeWrapper,
  racket,
}:

let
  # html-parsing and the two it needs are zips on their author's site, the
  # hashes are the sha1 checksums from pkgs.racket-lang.org
  neilZip =
    name: version: sha1:
    fetchurl {
      url = "https://www.neilvandyke.org/racket/${name}--${version}.zip";
      inherit sha1;
    };

  # in dependency order, the rest of what it needs ships with racket
  zips = [
    {
      name = "mcfly";
      src = neilZip "mcfly" "2-2" "e670b083eefe6ac27c23cc9423bac0f31720d58c";
    }
    {
      name = "overeasy";
      src = neilZip "overeasy" "4-3" "f7cff9a14b313c4a51e1dcd47bb3aa4fe7d50526";
    }
    {
      name = "html-parsing";
      src = neilZip "html-parsing" "11-0" "8b469e50b1629c3f694a458fc9f797258b362adb";
    }
  ];

  fixw = fetchFromGitHub {
    owner = "6cdh";
    repo = "racket-fixw";
    rev = "036d0f2cd2d6e061f5acf0835662f194509f2a46";
    hash = "sha256-ep1Y9YfJdZRJdJkMA9FlV1ogK+ed/mLTIRRqZ0bWzu8=";
  };
in

stdenvNoCC.mkDerivation {
  pname = "racket-langserver";
  version = "1.0-unstable-2026-12-01";

  src = fetchFromGitHub {
    owner = "jeapostrophe";
    repo = "racket-langserver";
    rev = "66aff6ad0f392edae802a370c04ce52e619c0edb";
    hash = "sha256-8xlG1xrCznI8dVcX6UK5vXB/GS4C0F7M37leFYe7k3s=";
  };

  nativeBuildInputs = [
    makeWrapper
    racket
  ];

  # the benchmarks are the only user of profile-flame-graph, which is not
  # in the racket distribution
  postPatch = ''
    rm -r bench
    sed -i '/"profile-flame-graph"/d' info.rkt
  '';

  # raco wants a package directory named like the package
  buildPhase = ''
    runHook preBuild

    export PLTADDONDIR=$out/share/racket-langserver
    raco_install() {
      raco pkg install --scope user --copy --deps fail --no-docs --batch "$@"
    }
    ${lib.concatMapStrings (z: ''
      raco_install --name ${z.name} ${z.src}
    '') zips}
    cp -r ${fixw} fixw
    cp -r . ../racket-langserver
    raco_install ./fixw ../racket-langserver

    runHook postBuild
  '';

  # -S adds the installed packages as collections, so a project's own
  # PLTADDONDIR and user packages still resolve in the files it checks
  installPhase = ''
    runHook preInstall

    pkgs=$PLTADDONDIR/$(racket -e '(display (version))')/pkgs
    makeWrapper ${lib.getExe racket} $out/bin/racket-langserver \
      --add-flags "-S $pkgs -l racket-langserver"

    runHook postInstall
  '';

  meta = {
    description = "Language server for Racket";
    homepage = "https://github.com/jeapostrophe/racket-langserver";
    license = with lib.licenses; [
      asl20
      mit
    ];
    mainProgram = "racket-langserver";
    inherit (racket.meta) platforms;
  };
}
