{
  config,
  lib,
  pkgs,
  ...
}: let
  inherit (pkgs.stdenv.hostPlatform) isDarwin;
in {
  config = lib.mkIf config.programs.bash.enable {
    programs.bash = {
      # /bin/bash on macOS is 3.2; the setup below needs a newer bash.
      bashrcExtra = lib.mkIf isDarwin ''
        [ "''${BASH_VERSINFO[0]}" -ge 4 ] || return
        # A shell that is not a login shell can miss the variables and PATH.
        [ -n "$__HM_SESS_VARS_SOURCED" ] || . "$HOME/.profile"
      '';

      profileExtra = lib.mkIf isDarwin ''
        eval "$(/opt/homebrew/bin/brew shellenv bash)"
      '';

      initExtra = ''
        export PATH=${config.home.profileDirectory}/bin:$PATH

        # Shell scripts of the other modules, as in zsh.
        for i in "$HOME"/.env.d/*.sh; do
          [ -r "$i" ] && . "$i"
        done
        unset i
      '';
    };
  };
}
