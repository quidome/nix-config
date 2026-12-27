{
  # Only the modules this Mac uses; the other dotfiles stay with chezmoi.
  imports = [
    ../../modules/home/programs/helix
    ../../modules/home/programs/zellij
  ];

  programs = {
    helix.enable = true;
    zellij.enable = true;
  };

  home.stateVersion = "26.11";
}
