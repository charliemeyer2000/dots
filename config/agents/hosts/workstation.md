## This machine: workstation

- **You ARE the Linux workstation — 5090 GPU, 32 CPU.** Rebuild: `just switch workstation` (standalone home-manager, *not* nix-darwin).
- No Homebrew/casks and no macOS defaults here. System-level concerns (GPU drivers, CUDA, k3s, networking) are Ubuntu-managed — don't try to manage them through nix.
- This is the box the laptops SSH *into* for GPU work, so run training/experiments **locally** here rather than offloading. Don't SSH into `workstation` — that's this machine.
- Personal env secrets are NOT injected to `~/.env.local` on this host (`dots.onePassword.injectEnv = false`); load them on demand from 1Password via `op read "op://Developer/<item>/<field>"` or `op-env` (in-memory). Tailscale auth in `hm-secrets.nix` still runs at activation. Standard Linux `sudo` (no TouchID).
- Commits are signed with the 1Password SSH key (`commit.gpgsign = true`); if signing hangs non-interactively, use `git -c commit.gpgsign=false commit`.
- Reachable hosts (see `~/.ssh/config`): `uva-hpc` (multiplexed).
