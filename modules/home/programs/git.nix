{
  config,
  lib,
  ...
}: let
  cfg = config.programs.git;
  c = import ../theme/palette.nix config.settings.theme;
in {
  config = lib.mkIf cfg.enable {
    programs.delta = {
      enable = true;
      enableGitIntegration = true;
      options = {
        syntax-theme = "Catppuccin ${c.flavorTitle}";
        light = config.settings.theme == "light";
      };
    };

    programs.git = {
      settings = {
        branch.autosetuprebase = "always";
        color.ui = "auto";
        # A list in programs.git.ignores goes to the file that git reads by default.
        core.excludesfile = lib.mkIf (cfg.ignores == []) "${config.home.homeDirectory}/.gitignore_global";
        init.defaultBranch = "main";
        pull.rebase = true;
        push.autoSetupRemote = true;
        rebase.autoStash = true;
        # Aliases
        alias = {
          "hist" = "log --color --graph --pretty=format:'%Cred%h%Creset -%C(yellow)%d%Creset %s %Cgreen(%cr) %C(bold blue)<%an>%Creset' --abbrev-commit";
        };
      };
    };
  };
}
