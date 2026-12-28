{
  config,
  lib,
  ...
}: let
  plasmaEnabled = config.settings.gui == "plasma";

  # Only the color scheme: a full look-and-feel package also resets the panel layout.
  colorScheme =
    if config.settings.theme == "light"
    then "BreezeLight"
    else "BreezeDark";
in {
  config = lib.mkIf plasmaEnabled {
    programs.plasma = {
      enable = true;
      workspace.colorScheme = colorScheme;
      workspace.splashScreen.theme = "None";
      configFile = {
        kdeglobals.KDE.AnimationDurationFactor = 0.75;
        kwinrc = {
          # No screen edge actions: 9 means "no action"; overview on the top-left corner is the only default.
          "Effect-overview".BorderActivate = 9;
          Windows.FocusPolicy = "FocusFollowsMouse";
          TabBox = {
            LayoutName = "big_icons";
            HighlightWindows = false;
          };
        };
        # KWin defaults for every device of a type; the plasma-manager options are per device only.
        kcminputrc = {
          "Libinput/Defaults/Pointer" = {
            LeftHanded = true;
            NaturalScroll = true;
          };
          "Libinput/Defaults/Touchpad".NaturalScroll = true;
        };
      };
      input = {
        keyboard = {
          repeatDelay = 300;
          repeatRate = 30;
        };
        # This right-handed mouse reverses its wheel in hardware, so it opts out of the defaults above.
        mice = [
          {
            name = "Microsoft Microsoft® Nano Transceiver v2.0 Mouse";
            vendorId = "045e";
            productId = "0800";
            leftHanded = false;
            naturalScroll = false;
          }
        ];
      };
    };
  };
}
