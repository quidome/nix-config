{config, ...}: let
  home = config.home.homeDirectory;

  # Tokens from gopass; chezmoi owns this file.
  sessionSecrets = ''
    if [ -r "$HOME/.shellrc.d/43-session-secrets.sh" ]; then
      . "$HOME/.shellrc.d/43-session-secrets.sh"
    fi
  '';
in {
  # Only the modules this Mac uses; the other dotfiles stay with chezmoi.
  imports = [
    ./home-vars.nix
    ../../modules/home/programs/bash.nix
    ../../modules/home/programs/bat.nix
    ../../modules/home/programs/ghostty.nix
    ../../modules/home/programs/git.nix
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

    shellAliases = {
      k = "kubectl";
      kc = "kubectx";
      kn = "kubens";
    };

    stateVersion = "26.11";
  };

  programs = {
    bash = {
      enable = true;
      initExtra = ''
        # Java versions
        if command -v jenv >/dev/null 2>&1; then
          eval "$(jenv init - bash)"
        fi

        ${sessionSecrets}
      '';
    };

    bat.enable = true;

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

    git = {
      enable = true;
      ignores = [
        ".*.un~"
        "setup/Gemfile.lock"
        "*~"
        ".rbenv-gemsets"
        ".vscode"
        ".idea"
        "*.iml"
        ".directory"
        ".ruby-version"
        ".ruby-gemset"
        ".venv"
        ".envrc"
        ".zed"
        "**/.claude/settings.local.json"
        "workflow"
        ".DS_Store"
        "tasks/"
      ];
      settings.alias = {
        cleanup-branches = "!git branch --merged main | grep -Ev '^\\*|^\\s*main$' | xargs git branch -d";
        cleanup-branches-force = "!git branch | grep -Ev '^\\*|^\\s*main$' | xargs git branch -D";
      };
    };

    helix.enable = true;

    htop = {
      enable = true;
      settings = {
        fields = [0 48 17 18 38 39 2 46 47 49 1];
        show_program_path = true;
      };
    };

    zellij.enable = true;
    zoxide.enable = true;

    zsh = {
      enable = true;

      initContent = ''
        unsetopt beep

        # Java versions
        if command -v jenv >/dev/null 2>&1; then
          eval "$(jenv init -)"
        fi

        ${sessionSecrets}
      '';
    };
  };
}
