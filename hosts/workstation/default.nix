{
  pkgs,
  lib,
  ...
}: let
  sharedPackages = import ../../modules/packages.nix {inherit pkgs lib;};
in {
  imports = [
    ../../home
    ../../modules/hm-secrets.nix
  ];

  home = {
    username = "charlie";
    homeDirectory = "/home/charlie";

    packages =
      sharedPackages
      ++ (with pkgs; [
        # GPU monitoring (drivers + CUDA toolkit managed by Ubuntu)
        nvtopPackages.nvidia
        btop
      ]);
  };

  # Don't write plaintext secrets to ~/.env.local — load on demand from
  # 1Password via `op read` or `op-env` (Tailscale auth in hm-secrets.nix still runs).
  dots.onePassword.injectEnv = false;

  dots.agents.instructions.host =
    builtins.readFile ../../config/agents/hosts/workstation.md;

  nixpkgs.config.allowUnfree = true;
}
