{ lib
, stdenv
, fetchurl
, makeWrapper
, makeDesktopItem
, copyDesktopItems
, winePackages
  # Not called "wine", or callPackage would fill in the stable 11.0.
, winePackage ? (if lib.versionAtLeast winePackages.stable.version "11.21" then winePackages.stable else winePackages.unstable)
, coreutils
, findutils
, gnugrep
, gnused
, libx11
, libxrandr
, libnotify
, p7zip
, util-linux
, xdotool
  # Where the game is kept, e.g. "$HOME/Games/TheDesolateHope".
  # null: ~/.local/share/the-desolate-hope
, gameFolder ? null
}:

let
  # Only its d3d9.dll, for 32-bit programs
  dxvk = fetchurl {
    url = "https://github.com/doitsujin/dxvk/releases/download/v2.7.1/dxvk-2.7.1.tar.gz";
    hash = "sha256-2Fznx59X7NdlqqG55wB8uHXm/en20zHfeZvOc9UTzoc=";
  };

  wrapperArgs = [
    "--set" "THEDESOLATEHOPE_PACKAGED" "1"
    "--prefix" "PATH" ":" (lib.makeBinPath [
      winePackage coreutils findutils gnugrep gnused libnotify p7zip util-linux xdotool
    ])
  ] ++ lib.optionals (gameFolder != null) [
    # Double quotes, so that $HOME in it works.
    "--run" ''export THEDESOLATEHOPE_DIR="''${THEDESOLATEHOPE_DIR:-${gameFolder}}"''
  ];
in
stdenv.mkDerivation {
  pname = "the-desolate-hope";
  version = "1.0.0";

  src = lib.fileset.toSource {
    root = ./.;
    fileset = lib.fileset.unions [ ./the-desolate-hope ./icon.png ./bars.c ./cover.c ];
  };

  nativeBuildInputs = [ makeWrapper copyDesktopItems ];
  buildInputs = [ libx11 libxrandr ];
  dontConfigure = true;
  buildPhase = ''
    runHook preBuild
    $CC -O2 -Wall -Wextra -o bars bars.c -lX11
    $CC -O2 -Wall -Wextra -o cover cover.c -lX11 -lXrandr
    runHook postBuild
  '';

  desktopItems = [
    (makeDesktopItem {
      name = "the-desolate-hope";
      desktopName = "The Desolate Hope";
      comment = "A coffee pot is the last hope of a forgotten station";
      exec = "the-desolate-hope";
      icon = "the-desolate-hope";
      categories = [ "Game" ];
      startupWMClass = "the-desolate-hope";
    })
  ];

  installPhase = ''
    runHook preInstall
    install -Dm755 the-desolate-hope $out/bin/the-desolate-hope
    install -Dm644 icon.png $out/share/icons/hicolor/256x256/apps/the-desolate-hope.png
    mkdir -p $out/share/the-desolate-hope
    tar -xzf ${dxvk} -C $out/share/the-desolate-hope --strip-components=2 dxvk-2.7.1/x32/d3d9.dll
    install -Dm755 bars $out/libexec/the-desolate-hope/bars
    install -Dm755 cover $out/libexec/the-desolate-hope/cover
    runHook postInstall
  '';

  postFixup = ''
    wrapProgram $out/bin/the-desolate-hope ${lib.escapeShellArgs wrapperArgs} --set THEDESOLATEHOPE_DXVK $out/share/the-desolate-hope/d3d9.dll --set THEDESOLATEHOPE_BARS $out/libexec/the-desolate-hope/bars --set THEDESOLATEHOPE_COVER $out/libexec/the-desolate-hope/cover
  '';

  meta = {
    description = "Setup and launcher for The Desolate Hope (2012) with Wine; the game itself is not included";
    homepage = "https://github.com/KaleniG/the-desolate-hope";
    license = lib.licenses.mit;
    mainProgram = "the-desolate-hope";
    platforms = [ "x86_64-linux" ];
  };
}
