{
  lib,
  pkgs,
  ...
}: let
  inherit (pkgs.stdenv.hostPlatform) isDarwin;
in {
  # On macOS, Homebrew provides gpg. A second, older gpg from nixpkgs would
  # share the same keys, so only the agent settings come from here.
  programs.gpg.enable = !isDarwin;

  services.gpg-agent = {
    enable = true;
    enableSshSupport = true;
    defaultCacheTtl = 3600;
    defaultCacheTtlSsh = 3600;
    maxCacheTtl = 14400;
    maxCacheTtlSsh = 14400;
    pinentry.package = lib.mkDefault (
      if isDarwin
      then pkgs.pinentry_mac
      else pkgs.pinentry-qt
    );
  };

  # The shell starts the Homebrew agent; do not run a second one from nixpkgs.
  launchd.agents.gpg-agent.enable = lib.mkIf isDarwin (lib.mkForce false);
}
