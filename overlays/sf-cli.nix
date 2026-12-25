# SF Compute Rust CLI (`sf`) — replaces the archived legacy Node CLI from sf-cli-overlay.
# Upstream installer: https://cli.sfcompute.com (releases at https://cli.sfcc.xyz).
#
# To bump: check `curl -fsSL https://cli.sfcc.xyz/latest.txt`, update `version`,
# then refresh each hash with:
#   nix store prefetch-file --json https://cli.sfcc.xyz/v<version>/sf-v<version>-<target>.tar.gz
_final: prev: let
  version = "1.0.0-alpha.82";

  sources = {
    "x86_64-linux" = {
      target = "x86_64-unknown-linux-musl";
      hash = "sha256-sOH/d3n5Ekh9/CBZMTDoye00PZn1ZtwoO9bjbAp3Fr4=";
    };
    "aarch64-linux" = {
      target = "aarch64-unknown-linux-musl";
      hash = "sha256-A3A9gIcRYNwDKHL9ww/4cVbG+HZkpoQgCIJWomDpAEw=";
    };
    "aarch64-darwin" = {
      target = "aarch64-apple-darwin";
      hash = "sha256-VYXpevBanaoM4IBpClKIkBat/ol5D3LTb43UqEXItPE=";
    };
    "x86_64-darwin" = {
      target = "x86_64-apple-darwin";
      hash = "sha256-IYmgvoIamYOhK399AlitArlYwJIowC1Y06P5/47Q4HE=";
    };
  };

  source =
    sources.${prev.stdenvNoCC.hostPlatform.system}
    or (throw "sf-cli: unsupported system ${prev.stdenvNoCC.hostPlatform.system}");
in {
  sf-cli = prev.stdenvNoCC.mkDerivation {
    pname = "sf-cli";
    inherit version;

    src = prev.fetchurl {
      url = "https://cli.sfcc.xyz/v${version}/sf-v${version}-${source.target}.tar.gz";
      inherit (source) hash;
    };

    sourceRoot = ".";

    dontStrip = true;

    installPhase = ''
      runHook preInstall
      install -Dm755 sf $out/bin/sf
      if [ -d share/man/man1 ]; then
        install -Dm644 share/man/man1/*.1 -t $out/share/man/man1
      fi
      runHook postInstall
    '';

    meta = {
      description = "SF Compute CLI — manage GPU clusters, instances, and orders";
      homepage = "https://cli.sfcompute.com";
      license = prev.lib.licenses.unfree;
      sourceProvenance = [prev.lib.sourceTypes.binaryNativeCode];
      mainProgram = "sf";
      platforms = builtins.attrNames sources;
    };
  };
}
