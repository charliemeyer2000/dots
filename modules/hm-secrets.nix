{
  pkgs,
  config,
  lib,
  ...
}: let
  homeDir = config.home.homeDirectory;
  dotsDir = "${homeDir}/all/dots";
  op = "${pkgs._1password-cli}/bin/op";
  tailscale = "${pkgs.tailscale}/bin/tailscale";
  # OAuth client scoped to `auth_keys` + tag:workstation only; read straight from
  # 1Password at activation so it never lands in ~/.env.local.
  tailscaleClientRef = "op://Developer/Tailscale/oauth-client-secret-workstation";
  cfg = config.dots.onePassword;
in {
  options.dots.onePassword = {
    account = lib.mkOption {
      type = lib.types.str;
      default = "my.1password.com";
      example = "my.1password.com";
      description = ''
        Sign-in address of the 1Password account that holds the secrets referenced
        in `secrets/secrets.zsh.tmpl`. Passed as `op --account <value>` in the
        desktop-app (interactive) path so vault lookups disambiguate when multiple
        accounts are signed in (e.g. personal + work). The service-account path
        ignores this — the token already identifies its account.
      '';
    };
    injectEnv = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = ''
        Whether to inject `secrets/secrets.zsh.tmpl` into `~/.env.local` at
        activation. Disable on hosts that should load secrets on demand from
        1Password instead of keeping plaintext secrets on disk — Tailscale
        auth below is unaffected.
      '';
    };
  };

  config.home.activation.injectSecrets = lib.hm.dag.entryAfter ["writeBoundary"] ''
    if [ -f ${homeDir}/.config/op/service-account-token ]; then
      OP_SERVICE_ACCOUNT_TOKEN="$(cat ${homeDir}/.config/op/service-account-token)"
      export OP_SERVICE_ACCOUNT_TOKEN
      OP_CMD="${op}"
      echo "Using 1Password service account..."
    else
      OP_CMD="${op} --account ${cfg.account}"
      echo "Using 1Password desktop app integration (account: ${cfg.account})..."
    fi

    ${lib.optionalString cfg.injectEnv ''
      echo "Injecting secrets via 1Password..."
      if $OP_CMD inject -f -i ${dotsDir}/secrets/secrets.zsh.tmpl -o ${homeDir}/.env.local; then
        chmod 600 ${homeDir}/.env.local
        echo "  -> ~/.env.local injected"
      else
        echo "1Password not signed in or inject failed, skipping secrets."
      fi
    ''}

    if ${tailscale} status &>/dev/null; then
      echo "  -> Tailscale already connected, skipping auth"
    elif TS_CLIENT_SECRET="$($OP_CMD read "${tailscaleClientRef}" 2>/dev/null)"; then
      if sudo -n ${tailscale} up --auth-key="''${TS_CLIENT_SECRET}?ephemeral=false&preauthorized=true" --advertise-tags=tag:workstation 2>/dev/null; then
        echo "  -> Tailscale authenticated"
      else
        echo "  -> Tailscale auth skipped (sudo requires password)"
      fi
      unset TS_CLIENT_SECRET
    fi
  '';
}
