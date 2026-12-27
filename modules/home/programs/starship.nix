{
  lib,
  config,
  ...
}: let
  cfg = config.programs.starship;
  c = import ../theme/palette.nix config.settings.theme;
in {
  config.programs.starship = lib.mkIf cfg.enable {
    settings = {
      # Starship ignores a style with an unknown color name. Only peach is
      # defined here; the other colors come from the terminal.
      palette = "catppuccin";
      palettes.catppuccin.peach = "#${c.peach}";

      format = "$hostname$directory$nix_shell$git_branch$git_commit$git_status$fill$golang$java$kotlin$nodejs$php$python$ruby$rust$kubernetes$line_break$status$character";
      fill.symbol = " ";

      git_branch.format = "[$symbol$branch]($style) ";
      git_commit.format = "[$hash]($style) ";
      golang.format = "[$symbol($version)]($style) ";
      hostname.format = "[$hostname]($style):";
      java.format = "[$symbol($version)]($style) ";
      kotlin.format = "[$symbol($version)]($style) ";
      nodejs.format = "[$symbol($version)]($style) ";
      php.format = "[$symbol($version)]($style) ";
      python.format = "[\${symbol}\${pyenv_prefix}(\${version})(\($virtualenv\))]($style) ";
      ruby.format = "[$symbol($version)]($style) ";
      rust.format = "[$symbol($version)]($style) ";

      directory = {
        format = "[$path[$read_only]($read_only_style)]($style) ";
        repo_root_format = "[$before_root_path]($style)[$repo_root]($repo_root_style)[$path[$read_only]($read_only_style)]($style) ";
        style = "bold blue";
        repo_root_style = "bold peach";
      };

      git_status = {
        format = "([$all_status$ahead_behind]($style)) ";
        style = "green";
        ahead = "[↑$count](blue)";
        behind = "[↓$count](red)";
        diverged = "[↑$\\{ahead_count\\}](blue)[↓$\\{behind_count\\}](red)";
        conflicted = "✗";
        up_to_date = "✔";
        untracked = "[…](red)";
        stashed = "📦";
        modified = "[+$count](red)";
        staged = "[¤$count](green)";
        deleted = "[✗$count](red)";
      };

      kubernetes = {
        format = "[$context/$namespace]($style) ";
        disabled = false;
      };

      status = {
        disabled = false;
        not_found_symbol = "";
        not_executable_symbol = "";
      };
    };
  };
}
