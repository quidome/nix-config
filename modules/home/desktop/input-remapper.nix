{
  config,
  lib,
  pkgs,
  ...
}: let
  enabled = builtins.elem config.settings.gui ["gnome" "niri"] && config.settings.inputRemapper.enable;

  # Event codes: EV_KEY=1, EV_REL=2, BTN_LEFT=272, BTN_RIGHT=273,
  # REL_WHEEL=8, REL_WHEEL_HI_RES=11.
  swapButtons = [
    {
      input_combination = [
        {
          type = 1;
          code = 272;
        }
      ];
      target_uinput = "mouse";
      output_symbol = "BTN_RIGHT";
    }
    {
      input_combination = [
        {
          type = 1;
          code = 273;
        }
      ];
      target_uinput = "mouse";
      output_symbol = "BTN_LEFT";
    }
  ];

  invertWheel = map (code: {
    input_combination = [
      {
        type = 2;
        inherit code;
      }
    ];
    target_uinput = "mouse";
    output_type = 2;
    output_code = code;
    gain = -1.0;
  }) [8 11];

  # GNOME and niri make every mouse left-handed with natural scrolling.
  # Undo both for the Microsoft keyboard/mouse set (045e:0800), so it
  # works right-handed with traditional scrolling.
  microsoft = "Microsoft Microsoft® Nano Transceiver v2.0";
in {
  config = lib.mkIf enabled {
    home.file = {
      ".config/input-remapper-2/config.json".text = builtins.toJSON {
        # Must match the package, or input-remapper tries to rewrite this
        # read-only file and autoload fails.
        inherit (pkgs.input-remapper) version;
        autoload.${microsoft} = "right-handed";
      };

      ".config/input-remapper-2/presets/${microsoft}/right-handed.json".text =
        builtins.toJSON (swapButtons ++ invertWheel);

      # The package autostart runs before USB input devices are always ready.
      ".config/autostart/input-remapper-autoload.desktop".text = ''
        [Desktop Entry]
        Type=Application
        Name=input-remapper-autoload
        Hidden=true
      '';
    };

    # NixOS keeps input-remapper's root udev autoload rule disabled because of
    # upstream issue #140. Poll from the user session instead so autoloading
    # cannot cross session/user boundaries.
    systemd.user = {
      services.input-remapper-autoload = {
        Unit = {
          Description = "Load input-remapper presets after the graphical session is ready";
          After = ["graphical-session.target"];
          PartOf = ["graphical-session.target"];
        };
        Service = {
          Type = "oneshot";
          RemainAfterExit = true;
          ExecStartPre = "${pkgs.coreutils}/bin/sleep 5";
          # Do not autoload this session's mappings if the previous session was not cleaned up.
          ExecStart = "${pkgs.bash}/bin/bash -c '${pkgs.input-remapper}/bin/input-remapper-control --command stop-all && ${pkgs.input-remapper}/bin/input-remapper-control --command autoload'";
          ExecStop = "${pkgs.input-remapper}/bin/input-remapper-control --command stop-all";
        };
        Install.WantedBy = ["graphical-session.target"];
      };

      services.input-remapper-autoload-refresh = {
        Unit = {
          Description = "Retry input-remapper autoload for newly available devices";
          After = ["input-remapper-autoload.service"];
          PartOf = ["graphical-session.target"];
        };
        Service = {
          Type = "oneshot";
          ExecStart = "${pkgs.input-remapper}/bin/input-remapper-control --command autoload";
        };
      };

      timers.input-remapper-autoload-refresh = {
        Unit = {
          Description = "Retry input-remapper autoload for newly available devices";
          Requires = ["input-remapper-autoload.service"];
          # Without graphical-session.target here, systemd orders the target
          # after this timer. That makes a cycle, and autoload never starts.
          After = ["graphical-session.target" "input-remapper-autoload.service"];
          PartOf = ["graphical-session.target"];
        };
        Timer = {
          AccuracySec = "1s";
          OnStartupSec = "10s";
          OnUnitActiveSec = "10s";
          Unit = "input-remapper-autoload-refresh.service";
        };
        Install.WantedBy = ["graphical-session.target"];
      };
    };
  };
}
