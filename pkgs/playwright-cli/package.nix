{
  lib,
  buildNpmPackage,
  fetchFromGitHub,
  fetchzip,
  linkFarm,
  makeWrapper,
}:

let
  # Browser revisions from playwright-core 1.67.0-alpha-2026-12-17 browsers.json
  # Chrome for Testing uses cdn.playwright.dev with browserVersion in the URL
  chromium = fetchzip {
    url = "https://cdn.playwright.dev/builds/cft/160.0.8195.19/mac-arm64/chrome-mac-arm64.zip";
    stripRoot = false;
    hash = "sha256-xcx9ZtS5GNm1PAFraObhBQEPYykp1y0M2iZlwqgVQoI=";
  };

  chromium-headless-shell = fetchzip {
    url = "https://cdn.playwright.dev/builds/cft/160.0.8195.19/mac-arm64/chrome-headless-shell-mac-arm64.zip";
    stripRoot = false;
    hash = "sha256-okHyrlc1TNC1PRRO7ooibPUEOH+JKGdh+X5NbY+oAv8=";
  };

  ffmpeg = fetchzip {
    url = "https://cdn.playwright.dev/builds/ffmpeg/1013/ffmpeg-mac-arm64.zip";
    stripRoot = false;
    hash = "sha256-runukRDgLHIcOLqR/O8Kd3N7q73hXUc1YAPsdj3uqvs=";
  };

  browsers = linkFarm "playwright-browsers" {
    "chromium-1259" = chromium;
    "chromium_headless_shell-1259" = chromium-headless-shell;
    "ffmpeg-1013" = ffmpeg;
  };
in
buildNpmPackage {
  pname = "playwright-cli";
  version = "0.1.27";

  src = fetchFromGitHub {
    owner = "microsoft";
    repo = "playwright-cli";
    tag = "v0.1.27";
    hash = "sha256-Fmw8u25KkRBaBfHDe6O3ZXbTGQ8Gd+Y4aEz/0Z/xe9s=";
  };

  npmDepsHash = "sha256-534jscCnU71BM4rsi2A2rfrL10HJPu8Chf6QjgxFjpU=";
  env.PLAYWRIGHT_SKIP_BROWSER_DOWNLOAD = "1";
  dontNpmBuild = true;
  nativeBuildInputs = [ makeWrapper ];

  postInstall = ''
    wrapProgram $out/bin/playwright-cli \
      --set PLAYWRIGHT_BROWSERS_PATH ${browsers} \
      --set-default PLAYWRIGHT_MCP_BROWSER chromium
  '';

  meta = {
    description = "CLI for Playwright browser automation";
    homepage = "https://github.com/microsoft/playwright-cli";
    license = lib.licenses.asl20;
    platforms = [ "aarch64-darwin" ];
    sourceProvenance = with lib.sourceTypes; [ fromSource binaryNativeCode ];
    mainProgram = "playwright-cli";
  };
}
