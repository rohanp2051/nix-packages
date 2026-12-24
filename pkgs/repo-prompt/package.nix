{
  lib,
  stdenvNoCC,
  fetchurl,
  xar,
  cpio,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "repo-prompt";
  version = "1.10.0";

  src = fetchurl {
    url = "https://github.com/repoprompt/repoprompt-ce/releases/download/v${finalAttrs.version}/RepoPrompt-1.10.0-44.pkg";
    hash = "sha256-0l9MqbCNEqMgyzXohVrbyFzAZuvZKsWGaKsjE5EskgU=";
  };

  nativeBuildInputs = [
    xar
    cpio
  ];
  sourceRoot = "RepoPrompt CE.app";

  # Upstream ships a flat installer package since 1.10.0 (previously a DMG).
  # The app lives in the component package's gzipped cpio payload.
  unpackPhase = ''
    runHook preUnpack
    xar -xf "$src"
    gzip -dc *.pkg/Payload | cpio -idm --quiet
    runHook postUnpack
  '';

  dontPatch = true;
  dontConfigure = true;
  dontBuild = true;
  dontFixup = true;

  installPhase = ''
    runHook preInstall
    mkdir -p "$out/Applications/RepoPrompt CE.app"
    cp -R . "$out/Applications/RepoPrompt CE.app"

    # Extract original entitlements so they survive re-signing.
    /usr/bin/codesign -d --entitlements :"$TMPDIR/entitlements.plist" \
      "$out/Applications/RepoPrompt CE.app"

    # These two entitlements are tied to the developer's real Apple provisioning
    # profile. Ad-hoc re-signing can't satisfy them, and AMFI SIGKILLs the process
    # at launch if they're left in, so drop them before re-signing.
    /usr/libexec/PlistBuddy -c "Delete :com.apple.application-identifier" "$TMPDIR/entitlements.plist"
    /usr/libexec/PlistBuddy -c "Delete :com.apple.developer.team-identifier" "$TMPDIR/entitlements.plist"

    # Re-sign with ad-hoc signature, preserving entitlements.
    /usr/bin/codesign --force --deep --sign - \
      --entitlements "$TMPDIR/entitlements.plist" \
      "$out/Applications/RepoPrompt CE.app"
    runHook postInstall
  '';

  meta = {
    description = "Context engineering app for AI coding agents";
    homepage = "https://github.com/repoprompt/repoprompt-ce";
    license = lib.licenses.asl20;
    platforms = [ "aarch64-darwin" ];
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
  };
})
