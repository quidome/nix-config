{
  pkgs,
  pkgsUnstable,
  ...
}: {
  nixpkgs.hostPlatform = "aarch64-darwin";

  # Determinate Nix manages the Nix installation and daemon.
  nix.enable = false;

  # Touch ID for sudo; reattach makes it work inside zellij and tmux.
  security.pam.services.sudo_local = {
    touchIdAuth = true;
    reattach = true;
  };

  environment.systemPackages = with pkgs; [
    # system
    bottom
    coreutils-prefixed # GNU tools with a "g" in front; the macOS ones stay
    fd
    moreutils
    nushell
    p7zip
    rename
    ripgrep
    watch
    wget

    # git
    gh
    (writeShellApplication {
      name = "git-all";
      runtimeInputs = [fd];
      text = builtins.readFile ../../scripts/git-all.sh;
    })
    git-crypt
    gitui

    # tools
    gopass
    httpie
    jless
    jq
    just
    neovim
    pandoc
    plantuml
    yq-go

    # devops tooling
    helmfile
    k9s
    kubectx
    kubernetes-helm
    kustomize
    stern

    # languages and linters
    go
    shellcheck
    taplo

    # coding agents
    pkgsUnstable.pi-coding-agent

    # checks of this repository
    alejandra
    deadnix
    statix
  ];

  # Homebrew has the macOS apps and the tools that must come from there.
  # A switch installs what is missing; it does not upgrade or remove anything.
  homebrew = {
    enable = true;
    # `brew bundle` uses this list too.
    global.brewfile = true;

    brews = [
      "bash"
      "chezmoi"
      "gnupg" # newer than nixpkgs; see modules/home/programs/gpg.nix
      "poppler"
      "rtk"
      "syncthing" # runs as a Homebrew service

      # C libraries and build tools
      "cmake"
      "libpq"
      "libyaml"
      "ncurses"

      # languages
      "jenv"
      "ktlint"
      "maven"
      "uv"

      # containers; Rancher Desktop runs the daemon
      "docker"
      "docker-compose"
      "docker-credential-helper"
      "kubernetes-cli"
    ];

    casks = [
      "bitwarden"
      "firefox"
      "ghostty"
      "meld"
      "obsidian"
      "raycast"
      "signal"
      "vlc"
      "zed"
      "zulu@25"

      # fonts
      "font-jetbrains-mono-nerd-font"
      "font-roboto-mono-nerd-font"
    ];
  };

  system = {
    # Homebrew runs as this user.
    primaryUser = "quidome";
    stateVersion = 6;
  };
}
