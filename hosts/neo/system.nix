{
  nixpkgs.hostPlatform = "aarch64-darwin";

  # Determinate Nix manages the Nix installation and daemon.
  nix.enable = false;

  # Touch ID for sudo; reattach makes it work inside zellij and tmux.
  security.pam.services.sudo_local = {
    touchIdAuth = true;
    reattach = true;
  };

  system.stateVersion = 6;
}
