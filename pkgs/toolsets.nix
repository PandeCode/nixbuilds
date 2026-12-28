# language tools shared by my editors (hermes, libys), so both install the
# same versions
{ pkgs }:

let
  inherit (pkgs) lib;
  inherit (lib.lists) concatLists unique;

  debug = with pkgs; [
    gdb
    lldb
    vscode-extensions.vadimcn.vscode-lldb
  ];

  # agda with the standard library, als embeds its own agda and gets the same
  # libraries through AGDA_DIR
  agdaWithLibraries = pkgs.agda.withPackages (p: [ p.standard-library ]);
  alsWithLibraries = pkgs.symlinkJoin {
    name = "als-with-libraries";
    paths = [ pkgs.agda-language-server ];
    nativeBuildInputs = [ pkgs.makeWrapper ];
    postBuild = "wrapProgram $out/bin/als --set-default AGDA_DIR ${agdaWithLibraries.agdaDir}";
  };

  # nixpkgs' cargo hook now makes zstd-sys and onig_sys link the system
  # library instead of their bundled copy, and these three don't list it yet
  withSystemLibs =
    libs: p:
    p.overrideAttrs (old: {
      nativeBuildInputs = old.nativeBuildInputs or [ ] ++ [ pkgs.pkg-config ];
      buildInputs = old.buildInputs or [ ] ++ libs;
    });

  # nixpkgs now fails a python package whose pname isn't its name on pypi,
  # which are cmakelang and cmakelint for these two
  withoutNameCheck = p: p.overridePythonAttrs { dontCheckPythonMetadata = true; };

  tools = with pkgs; {
    # keep-sorted start block=yes newline_separated=yes
    agda = [
      agdaWithLibraries
      alsWithLibraries
    ];

    base = [
      ast-grep
      fd
      harper
      just-lsp
      proselint
      ripgrep
      universal-ctags
    ];

    cxx = [
      (withSystemLibs [ zstd ] asm-lsp)
      ccls
      clang-tools
      (withoutNameCheck cmake-format)
      (withoutNameCheck cmake-lint)
      (withSystemLibs [ oniguruma ] neocmakelsp)
    ];

    fennel = [
      fennel-ls
      fnlfmt
      luaPackages.fennel
    ];

    fun = [
      cabal-install
      ghc
      haskell-language-server
      matlab-language-server
      ocaml
      ocamlPackages.ocaml-lsp
      # swank for conjure in hermes
      (sbcl.withPackages (p: [ p.swank ]))
      stack
    ];

    go = [
      go
      go-tools
      gopls
      gotools
    ];

    janet = [
      janet
      janet-lsp
    ];

    lua = [
      emmylua-check
      emmylua-doc-cli
      emmylua-ls
      stylua
    ];

    nix = [
      alejandra
      deadnix
      nixd
      nixfmt
      statix
    ];

    python = [
      basedpyright
      black
      (withSystemLibs [ zstd ] pyrefly)
      ruff
    ];

    # racket for conjure, raco for the run keys, the server with its packages
    racket = [
      racket
      racket-langserver
    ];

    rust = [
      cargo
      rust-analyzer
      rustc
    ];

    shell = [
      bash-language-server
      shfmt
    ];

    web = [
      emmet-ls
      eslint
      mermaid-cli
      tailwindcss-language-server
      # typescript-language-server
      vscode-langservers-extracted
    ];

    zig = [
      zig_0_17
      zls-master
    ];
    # keep-sorted end
  };

  minimal = concatLists (
    with tools;
    [
      base
      fennel
      janet
      lua
      nix
      shell
    ]
  );
in

tools
// {
  inherit debug;

  profiles = {
    inherit minimal;

    # keep-sorted start
    cxx = minimal ++ tools.cxx ++ debug;
    fun = minimal ++ tools.agda ++ tools.fun ++ tools.racket ++ debug;
    go = minimal ++ tools.go ++ debug;
    python = minimal ++ tools.python;
    rust = minimal ++ tools.rust ++ debug;
    web = minimal ++ tools.web;
    zig = minimal ++ tools.zig ++ debug;
    # keep-sorted end

    full = unique (concatLists (builtins.attrValues tools) ++ debug);
  };
}
