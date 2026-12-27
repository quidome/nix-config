{
  lib,
  pkgs,
  ...
}: let
  inherit (pkgs.stdenv.hostPlatform) isDarwin;
in {
  # On macOS, Homebrew provides gpg. A second, older gpg from nixpkgs would
  # share the same keys, so only the agent settings come from here.
  programs.gpg = {
    enable = !isDarwin;
    # The shell setup calls gpgconf and gpg-connect-agent from this package.
    package = lib.mkIf isDarwin (pkgs.runCommand "gnupg-homebrew" {} ''
      mkdir -p $out/bin
      for name in gpg gpg-agent gpg-connect-agent gpgconf; do
        ln -s /opt/homebrew/bin/$name $out/bin/$name
      done
    '');
  };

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
