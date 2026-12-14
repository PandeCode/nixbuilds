{
  lib,
  stdenv,
  fetchFromCodeberg,
  libxkbcommon,
  pkg-config,
  wayland,
  wayland-protocols,
  wayland-scanner,
  zig_0_17,
}:

let
  zig = zig_0_17;
in
stdenv.mkDerivation (finalAttrs: {
  pname = "rill";
  # rill has no releases; pkgs/update.sh moves it to the newest commit
  version = "0.8.0-unstable-2026-12-07";

  src = fetchFromCodeberg {
    owner = "lzj15";
    repo = "rill";
    rev = "bc96e73ca16d7845acf381a1bc78c91a3274d35e";
    hash = "sha256-3ZqbbWdxtx7JWOy0WV55Kb2HsZiI7hiVRaAQAYj0PiQ=";
  };

  strictDeps = true;

  # one hash for every package in build.zig.zon, so nix-update (and the
  # weekly bot) refreshes it with the source instead of leaving it behind
  zigDeps = zig.fetchDeps {
    inherit (finalAttrs) src pname version;
    # newer rill builds its own libwayland from a lazy dependency, which a
    # plain `zig build --fetch` leaves out and the build can't download
    fetchAll = true;
    hash = "sha256-ftVyZBIJz7FgYbdbW9NZ9OtTLWG8EeH0pXtGm+s7xQc=";
  };

  postConfigure = ''
    ln -s ${finalAttrs.zigDeps} "$ZIG_GLOBAL_CACHE_DIR/p"
  '';

  nativeBuildInputs = [
    pkg-config
    wayland-scanner
    zig
  ];

  # wayland-scanner in both, like nixpkgs' river: zig-wayland finds it
  # through pkg-config
  buildInputs = [
    libxkbcommon
    wayland
    wayland-protocols
    wayland-scanner
  ];

  meta = {
    description = "Scrolling window manager for river";
    homepage = "https://codeberg.org/lzj15/rill";
    mainProgram = "rill";
    platforms = lib.platforms.linux;
  };
})
