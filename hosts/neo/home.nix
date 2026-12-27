{config, ...}: let
  home = config.home.homeDirectory;
in {
  # Only the modules this Mac uses; the other dotfiles stay with chezmoi.
  imports = [
    ../../modules/home/programs/ghostty.nix
    ../../modules/home/programs/gpg.nix
    ../../modules/home/programs/helix
    ../../modules/home/programs/starship.nix
    ../../modules/home/programs/zellij
    ../../modules/home/programs/zsh.nix
  ];

  home = {
    sessionPath = [
      "${home}/.local/bin"
      "${home}/.cargo/bin"
      # PostgreSQL client tools; Homebrew does not link them.
      "/opt/homebrew/opt/libpq/bin"
    ];

    sessionVariables = {
      DEV_PATH = "${home}/dev";
      PI_CODING_AGENT_DIR = "${home}/dev/github.com/quidome/pi-config";
      PI_EXTENSIONS = "${home}/dev/github.com/quidome/pi-extensions/extensions";
      # Rancher Desktop runs Docker on this Mac.
      DOCKER_HOST = "unix://${home}/.rd/docker.sock";
      TESTCONTAINERS_RYUK_DISABLED = "true";
    };

    stateVersion = "26.11";
  };

  programs = {
    direnv = {
      enable = true;
      nix-direnv.enable = true;
    };

    eza = {
      enable = true;
      extraOptions = [
        "--group-directories-first"
        "--header"
      ];
    };

    ghostty.enable = true;
    helix.enable = true;
    zellij.enable = true;
    zoxide.enable = true;

    zsh = {
      enable = true;

      shellAliases = {
        k = "kubectl";
        kc = "kubectx";
        kn = "kubens";
      };

      initContent = ''
        unsetopt beep

        # Java versions
        if command -v jenv >/dev/null 2>&1; then
          eval "$(jenv init -)"
        fi

        # Tokens from gopass; chezmoi owns this file.
        if [ -r "$HOME/.shellrc.d/43-session-secrets.sh" ]; then
          . "$HOME/.shellrc.d/43-session-secrets.sh"
        fi
      '';
    };
  };
}
