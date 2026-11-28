{
  pkgs,
  pkgsUnstable,
  ...
}: {
  imports = [
    ./disk-config.nix
    ./vars.nix
    ./hardware-configuration.nix
  ];

  boot = {
    initrd = {
      availableKernelModules = ["r8169"];
      network.enable = true;
      systemd = {
        enable = true;
        network = {
          enable = true;
          networks."10-enp42s0" = {
            matchConfig.Name = "enp42s0";
            networkConfig.DHCP = "yes";
            linkConfig.RequiredForOnline = true;
          };
        };
      };
      clevisLuksAskpass = {
        enable = true;
        useTang = true;
      };
    };

    loader.systemd-boot.windows."11".efiDeviceHandle = "FS0";

    kernelParams = [
      "consoleblank=180"
      "ip=:::::enp42s0:dhcp"
    ];
    # For the old disks project; also add the zfs package below.
    # supportedFilesystems.zfs = true;
  };

  environment.systemPackages = with pkgs; [
    # zfs

    discord

    # devops
    postgresql

    # multimedia
    obs-studio
    pkgsUnstable.iptvnator
    # obs-studio-plugins

    # heroic
    mangohud
    # lutris
    gogdl
    itch
    mesa-demos
    vulkan-tools
    clinfo
    libva-utils
    lact
    amdgpu_top
    nvtopPackages.amd
    # streamcontroller
  ];

  networking = {
    hostName = "bea";

    # Disable secondary interface to prevent IPv6 routing conflicts
    interfaces.enp47s0f3u3u3.useDHCP = false;
    networkmanager.unmanaged = ["enp47s0f3u3u3"];
  };

  time.hardwareClockInLocalTime = true;

  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };

  programs = {
    appimage.enable = true;
    appimage.binfmt = true;
    gamemode = {
      enable = true;
      enableRenice = true;
    };
    java.enable = true;
    steam = {
      enable = true;
      extraPackages = with pkgs; [
        gamemode
        jdk
        mangohud
      ];
      extraCompatPackages = with pkgs; [proton-ge-bin];
      protontricks.enable = true;
    };
  };

  system.stateVersion = "26.05";
}
