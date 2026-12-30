{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.programs.zellij;
  c = import ../../theme/palette.nix config.settings.theme;
in {
  config = lib.mkIf cfg.enable {
    programs.zellij = {
      settings = {
        keybinds = {
          unbind = "Ctrl b";
          shared_except = {
            _args = ["locked"];
            bind = {
              _args = ["Ctrl q"];
              "" = "Detach";
            };
          };
        };
        scrollback_editor = lib.mkIf config.programs.helix.enable (lib.getExe pkgs.helix);
        pane_frames = false;
        theme = "catppuccin-${c.flavor}";
        default_layout = "layout";
        show_startup_tips = false;
        # Zellij's own window (`zellij terminal`); same font as Ghostty.
        terminal = {
          font = config.settings.monoFont;
          font_size = 12;
        };
      };
    };

    xdg.configFile."zellij/layouts/layout.kdl".source = ./layout.kdl;
    home.file.".env.d/05-always-zellij.sh".source = ./always-zellij.sh;
  };
}
