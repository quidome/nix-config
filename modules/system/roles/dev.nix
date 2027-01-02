{
  claude-code,
  config,
  lib,
  pkgs,
  pkgsUnstable,
  ...
}: let
  cfg = config.settings;
in {
  config = lib.mkIf cfg.roles.dev.enable {
    environment.systemPackages = with pkgs;
      [
        # git
        gh
        git-repo-updater
        gitui
        lazygit
        mani

        # devops tooling
        cilium-cli
        helmfile
        k9s
        kubectl
        kubectx
        kubernetes-helm
        kubeseal
        kustomize
        stern

        # containers
        docker-compose
        lazydocker

        # languages and linters
        gcc
        ktlint
        pandoc
        # Temporary: the docs of 3.14.11 do not build (nixpkgs issue 607229)
        (removeAttrs python3 ["doc"])
        rustup
        shellcheck
        temurin-bin-21
        yamllint

        # coding agents
        claude-code.packages.${pkgs.stdenv.hostPlatform.system}.default
        pkgsUnstable.pi-coding-agent
        vikunja.veans
      ]
      ++ lib.optionals (cfg.gui != "none") [
        adoptopenjdk-icedtea-web
        plantuml
        vscodium
        # don't install jetbrains.ide at this moment as the install never seems to end
        # jetbrains.idea-oss
      ];
  };
}
