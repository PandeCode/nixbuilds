# downloads web novels and binds them into epubs, with a web page
# (`lncrawl server`). its repo has the page already built. wheels.json holds
# the libraries its author splits out of it and two that nixpkgs has in
# versions it refuses. pkgs/update.sh moves them all together
{
  lib,
  stdenv,
  autoPatchelfHook,
  fetchFromGitHub,
  fetchurl,
  python3Packages,
}:

let
  inherit (python3Packages) buildPythonPackage;

  wheel =
    name:
    let
      pin = (lib.trivial.importJSON ./wheels.json).${name};
    in
    {
      pname = name;
      inherit (pin) version;
      format = "wheel";
      src = fetchurl { inherit (pin) url hash; };
    };

  curl-cffi = buildPythonPackage (
    wheel "curl-cffi"
    // {
      nativeBuildInputs = [ autoPatchelfHook ];
      buildInputs = [ stdenv.cc.cc.lib ];
      dependencies = with python3Packages; [
        certifi
        cffi
        rich
      ];
      pythonImportsCheck = [ "curl_cffi" ];
    }
  );

  python-box = buildPythonPackage (wheel "python-box" // { pythonImportsCheck = [ "box" ]; });

  scraper = buildPythonPackage (
    wheel "lncrawl-scraper"
    // {
      dependencies =
        with python3Packages;
        [
          beautifulsoup4
          cryptography
          lxml
          pillow
          requests
          websockets
        ]
        ++ requests.optional-dependencies.socks
        ++ [ curl-cffi ];
      pythonImportsCheck = [ "scraper" ];
    }
  );

  sourcelib = buildPythonPackage (
    wheel "lncrawl-sourcelib"
    // {
      dependencies =
        with python3Packages;
        [
          beautifulsoup4
          click
          idna
          lxml
          pydantic
          pyyaml
          soupsieve
        ]
        ++ [ scraper ];
      pythonImportsCheck = [ "sourcelib" ];
    }
  );

  # imported at start, though nothing gets translated unless it is asked to
  translator = buildPythonPackage (
    wheel "lncrawl-translator"
    // {
      dependencies = with python3Packages; [
        beautifulsoup4
        fastapi
        httpx
        pydantic
        pyyaml
      ];
    }
  );
in

python3Packages.buildPythonApplication (finalAttrs: {
  pname = "lightnovel-crawler";
  version = "4.15.2";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "lncrawl";
    repo = "lightnovel-crawler";
    tag = "v${finalAttrs.version}";
    hash = "sha256-i/lmgRebLwahq3q56Ylt9ejRR5syK481lGJPoW3LwyM=";
  };

  # the volume and .epub are added to a title cut to 255, the most a file name
  # can be
  postPatch = ''
    substituteInPlace lncrawl/utils/file_tools.py \
      --replace-fail "max_length=255" "max_length=200"
  '';

  build-system = [ python3Packages.setuptools ];

  dependencies =
    with python3Packages;
    [
      alembic
      beautifulsoup4
      brotli
      cryptography
      ebooklib
      email-validator
      fastapi
      httpx
      imap-tools
      jinja2
      lxml
      passlib
      pillow
      psycopg
      pycryptodome
      pyjwt
      python-dotenv
      python-multipart
      python-slugify
      pyyaml
      questionary
      sqlmodel
      tqdm
      typer
      uvicorn
      zstd
    ]
    ++ passlib.optional-dependencies.argon2
    ++ psycopg.optional-dependencies.c
    ++ uvicorn.optional-dependencies.standard
    ++ [
      curl-cffi
      python-box
      scraper
      sourcelib
      translator
    ];

  # the import opens its data folder
  preInstallCheck = "export LNCRAWL_DATA_PATH=$TMPDIR";
  pythonImportsCheck = [ "lncrawl.server.app" ];

  meta = {
    description = "Download web novels and bind them into ebooks";
    homepage = "https://github.com/lncrawl/lightnovel-crawler";
    license = lib.licenses.gpl3Plus;
    mainProgram = "lncrawl";
    # curl-cffi's wheel
    platforms = [ "x86_64-linux" ];
  };
})
