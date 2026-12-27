{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.programs.zsh;
  inherit (pkgs.stdenv.hostPlatform) isDarwin;
in {
  config = lib.mkIf cfg.enable {
    home = {
      file.".env.d/70-dev.sh".source = ./zsh/dev.sh;
      sessionVariables = lib.mkIf isDarwin {
        HOMEBREW_BUNDLE_FILE = "${config.xdg.configHome}/homebrew/bundle";
      };
    };

    programs = {
      # enable starship
      starship.enable = true;

      fzf = {
        enable = true;
        enableZshIntegration = true;
        historyWidget.options = [
          "--height 40%"
          "--layout=reverse"
          "--border"
        ];
      };

      zsh = {
        shellAliases =
          {
            find = "noglob find";
          }
          // lib.optionalAttrs isDarwin {
            brew-edit = "$EDITOR $HOMEBREW_BUNDLE_FILE";
            brew-upgrade = "brew update && brew upgrade && brew cleanup && brew doctor";
          };

        enableCompletion = true;
        autosuggestion.enable = true;
        history = {
          size = 50000;
          save = 50000;
          ignoreDups = true;
        };

        defaultKeymap = "emacs";

        syntaxHighlighting.enable = true;

        # Homebrew: PATH for login shells, also when they are not interactive.
        profileExtra = lib.mkIf isDarwin ''
          eval "$(/opt/homebrew/bin/brew shellenv zsh)"
        '';

        initContent = lib.mkMerge [
          # Before compinit, so that zsh finds the Homebrew completions.
          (lib.mkIf isDarwin (lib.mkBefore ''
            [ -n "$HOMEBREW_PREFIX" ] || eval "$(/opt/homebrew/bin/brew shellenv zsh)"
            fpath=(/opt/homebrew/share/zsh/site-functions $fpath)
          ''))
          ''
            # unfortunally a few system paths end up in front of my profile path
            # this just adds the path (again) before the other paths
            export PATH=${config.home.profileDirectory}/bin:$PATH

            # source all .sh file in .env.d
            if [ -d "$HOME"/.env.d ]; then
              for i in "$HOME"/.env.d/*.sh; do
                if [ -r $i ]; then
                  . $i
                fi
              done
              unset i
            fi
          ''
        ];
      };
    };
  };
}
