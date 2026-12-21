{
  config,
  lib,
  pkgs,
  pengvin,
  ...
}: let
  pengvinPkg = pengvin.packages.${pkgs.stdenv.hostPlatform.system}.default;
  # The package has no menu entry or icon; add them like `pengvin install` does.
  pengvinDesktop = pkgs.symlinkJoin {
    name = "pengvin-desktop";
    paths = [
      pengvinPkg
      (pkgs.makeDesktopItem {
        name = "pengvin";
        desktopName = "PengVIn Launcher";
        comment = "Set up and run the title";
        exec = "pengvin gui";
        icon = "pengvin";
        categories = ["Game"];
        startupWMClass = "pengvin";
      })
    ];
    postBuild = ''
      for size in 256 512; do
        install -Dm644 ${pengvin}/crates/pengvin-gui/assets/icon-$size.png \
          $out/share/icons/hicolor/''${size}x''${size}/apps/pengvin.png
      done
    '';
  };
in {
  options.settings.pengvin.enable = lib.mkEnableOption "the PengVIn launcher with a start menu entry";

  config = lib.mkIf config.settings.pengvin.enable {
    environment.systemPackages = [pengvinDesktop];
  };
}
