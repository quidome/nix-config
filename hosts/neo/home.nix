{
  # Only the modules this Mac uses; the other dotfiles stay with chezmoi.
  imports = [../../modules/home/programs/helix];

  programs.helix.enable = true;

  home.stateVersion = "26.11";
}
