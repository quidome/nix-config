{
  # Only the modules this Mac uses; the other dotfiles stay with chezmoi.
  imports = [
    ../../modules/home/programs/ghostty.nix
    ../../modules/home/programs/gpg.nix
    ../../modules/home/programs/helix
    ../../modules/home/programs/starship.nix
    ../../modules/home/programs/zellij
  ];

  programs = {
    ghostty.enable = true;
    helix.enable = true;
    starship.enable = true;
    zellij.enable = true;
  };

  home.stateVersion = "26.11";
}
