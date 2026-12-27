{
  config,
  lib,
  pkgs,
  ...
}: let
  inherit (pkgs.stdenv.hostPlatform) isDarwin;
in {
  config = lib.mkIf config.programs.ghostty.enable {
    programs.ghostty = {
      # nixpkgs has no Ghostty for macOS; Homebrew installs the app there.
      package = lib.mkIf isDarwin null;

      settings = lib.mkMerge [
        # Only values that differ from Ghostty's defaults.
        {
          font-family = config.settings.monoFont;
          # Follows the light/dark mode of the desktop; same flavors as Zellij.
          theme = "light:Catppuccin Latte,dark:Catppuccin Mocha";
          scrollbar = "never";
          # Other hosts do not know TERM=xterm-ghostty: over SSH, send a known
          # TERM or install Ghostty's terminfo there.
          shell-integration-features = "ssh-env,ssh-terminfo";
          # Let Ctrl+Enter reach the program; by default it toggles full screen.
          keybind = ["ctrl+enter=unbind"];
        }

        (lib.mkIf (!isDarwin) {
          # Let the desktop draw the title bar.
          window-decoration = "server";
        })

        (lib.mkIf isDarwin {
          window-height = 40;
          window-width = 120;
          # macOS has no selection clipboard; copy to the normal one.
          copy-on-select = "clipboard";
          macos-titlebar-style = "transparent";
          macos-option-as-alt = "left";
          # Homebrew updates the app.
          auto-update = "off";
          # Zellij does tabs and splits; let these keys reach the terminal.
          keybind = map (key: "${key}=unbind") (
            [
              "alt+left"
              "alt+right"
              "super+t"
              "super+shift+["
              "super+shift+]"
              "ctrl+tab"
              "ctrl+shift+tab"
              "super+n"
              "super+d"
              "super+shift+d"
              "super+shift+enter"
              "super+["
              "super+]"
              "super+alt+arrow_up"
              "super+alt+arrow_down"
              "super+alt+arrow_left"
              "super+alt+arrow_right"
              "super+ctrl+arrow_up"
              "super+ctrl+arrow_down"
              "super+ctrl+arrow_left"
              "super+ctrl+arrow_right"
              "super+ctrl+="
              "super+w"
              "super+shift+w"
              "super+alt+shift+w"
              "super+shift+t"
              "super+enter"
              "super+ctrl+f"
              "super+ctrl+shift+j"
              "super+shift+j"
              "super+alt+shift+j"
              "super+shift+p"
              "super+alt+i"
              "super+alt+w"
            ]
            ++ map (n: "super+${toString n}") (lib.range 1 9)
            ++ map (n: "super+digit_${toString n}") (lib.range 1 8)
          );
        })
      ];
    };
  };
}
