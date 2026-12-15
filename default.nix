{ pkgs ? import <nixpkgs> { } }:

pkgs.stdenv.mkDerivation rec {
  pname = "dropbasket";
  version = "2.0.0";
  src = ./.;

  nativeBuildInputs = [
    pkgs.swift
    pkgs.swiftpm
  ];

  buildInputs = [
    pkgs.apple-sdk
  ];

  dontStrip = true;
  NIX_CC_WRAPPER_SUPPRESS_TARGET_WARNING = "1";
  MACOSX_DEPLOYMENT_TARGET = "13.0";

  buildPhase = ''
    runHook preBuild
    export HOME=$(mktemp -d)
    SWIFTPM_TMP="$HOME/swiftpm"
    mkdir -p "$SWIFTPM_TMP/config" "$SWIFTPM_TMP/security" "$SWIFTPM_TMP/cache"
    swift build -c release --disable-sandbox \
      --config-path "$SWIFTPM_TMP/config" \
      --security-path "$SWIFTPM_TMP/security" \
      --cache-path "$SWIFTPM_TMP/cache"
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    mkdir -p $out/Applications/DropBasket.app/Contents/MacOS
    mkdir -p $out/Applications/DropBasket.app/Contents/Resources
    mkdir -p $out/bin

    SWIFTPM_TMP="$HOME/swiftpm"
    BIN_PATH="$(swift build -c release --show-bin-path \
      --config-path "$SWIFTPM_TMP/config" \
      --security-path "$SWIFTPM_TMP/security" \
      --cache-path "$SWIFTPM_TMP/cache")/DropBasket"
    cp "$BIN_PATH" $out/Applications/DropBasket.app/Contents/MacOS/DropBasket
    chmod +x $out/Applications/DropBasket.app/Contents/MacOS/DropBasket

    cp Resources/Info.plist $out/Applications/DropBasket.app/Contents/Info.plist
    if [ -f Resources/AppIcon.icns ]; then
      cp Resources/AppIcon.icns $out/Applications/DropBasket.app/Contents/Resources/AppIcon.icns
    fi

    ln -s $out/Applications/DropBasket.app/Contents/MacOS/DropBasket $out/bin/dropbasket
    runHook postInstall
  '';

  meta = with pkgs.lib; {
    description = "Floating drag-and-drop basket companion for AeroSpace on macOS";
    homepage = "https://www.lalitaalaalitah.com";
    license = licenses.mit;
    platforms = platforms.darwin;
    maintainers = [ "lalitaalaalitah" ];
    mainProgram = "dropbasket";
  };
}
