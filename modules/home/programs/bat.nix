{
  config,
  lib,
  ...
}: let
  c = import ../theme/palette.nix config.settings.theme;
in {
  config = lib.mkIf config.programs.bat.enable {
    programs.bat.config = {
      style = "header,snip";
      theme = "Catppuccin ${c.flavorTitle}";
    };
  };
}
