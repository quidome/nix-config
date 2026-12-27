{
  description = "quidome's nix flake";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.11";
    unstable.url = "github:nixos/nixpkgs/nixos-unstable";

    home-manager.url = "github:nix-community/home-manager/release-26.11";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";

    nix-darwin.url = "github:nix-darwin/nix-darwin/nix-darwin-26.11";
    nix-darwin.inputs.nixpkgs.follows = "nixpkgs";

    disko.url = "github:nix-community/disko";
    disko.inputs.nixpkgs.follows = "nixpkgs";

    claude-code.url = "github:sadjow/claude-code-nix";

    nix-index-database.url = "github:nix-community/nix-index-database";
    nix-index-database.inputs.nixpkgs.follows = "nixpkgs";

    # PengVIn launcher, served over HTTPS by a public Radicle seed (Nix cannot read rad:// URLs).
    pengvin.url = "git+https://iris.radicle.xyz/z2K8fticzSEZb5PF9YDFk2GHY3V3b.git";

    plasma-manager = {
      url = "github:nix-community/plasma-manager";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };
  };

  outputs = inputs: let
    system = "x86_64-linux";

    mkPkgs = nixpkgs:
      import nixpkgs {
        inherit system;
        config = {
          allowUnfree = true;
          # Marked insecure only for private repos (unencrypted node traffic); used for public `rad clone`.
          permittedInsecurePackages = ["radicle-node-1.10.3"];
        };
      };

    pkgs = mkPkgs inputs.nixpkgs;
    pkgsUnstable = mkPkgs inputs.unstable;

    mkHost = user: host:
      inputs.nixpkgs.lib.nixosSystem {
        inherit pkgs;
        modules = [
          inputs.disko.nixosModules.disko
          inputs.nix-index-database.nixosModules.nix-index
          {
            _module.args =
              inputs
              // {
                inherit pkgsUnstable;
                desktopUser = user;
              };
          }
          ./modules/shared
          ./modules/system
          ./hosts/${host}/shared.nix
          ./hosts/${host}/system.nix
          inputs.home-manager.nixosModules.home-manager
          {
            home-manager = {
              backupFileExtension = "backup";
              useGlobalPkgs = true;
              useUserPackages = true;
              users.${user} = {...}: {
                imports = [
                  inputs.plasma-manager.homeModules.plasma-manager
                  ./modules/shared
                  ./modules/home
                  ./hosts/${host}/shared.nix
                  ./hosts/${host}/home.nix
                ];
                home = {
                  username = user;
                  homeDirectory = "/home/${user}";
                };
              };
            };
          }
        ];
      };

    # macOS hosts: home-manager loads only the modules the host picks;
    # the other dotfiles stay with chezmoi for now.
    mkDarwinHost = user: host:
      inputs.nix-darwin.lib.darwinSystem {
        modules = [
          {_module.args.pkgsUnstable = inputs.unstable.legacyPackages.aarch64-darwin;}
          ./hosts/${host}/system.nix
          inputs.home-manager.darwinModules.home-manager
          {
            users.users.${user}.home = "/Users/${user}";
            home-manager = {
              backupFileExtension = "backup";
              useGlobalPkgs = true;
              useUserPackages = true;
              users.${user}.imports = [
                ./modules/home/settings.nix
                ./hosts/${host}/home.nix
              ];
            };
          }
        ];
      };
  in {
    formatter.${system} = pkgs.alejandra;

    checks.${system} = let
      # Fails on a secret in a plain file; see docs/product/secrets.md.
      leakGuard = pkgs.writeShellApplication {
        name = "leak-guard";
        runtimeInputs = with pkgs; [coreutils findutils gawk gnugrep];
        text = builtins.readFile ./scripts/leak-guard.sh;
      };
      leakGuardTest = pkgs.writeShellApplication {
        name = "leak-guard-test";
        runtimeInputs = with pkgs; [coreutils];
        text = builtins.readFile ./scripts/leak-guard-test.sh;
      };
    in {
      lint =
        pkgs.runCommand "lint" {
          nativeBuildInputs = with pkgs; [alejandra deadnix statix];
        } ''
          cd ${./.}
          alejandra --check .
          statix check .
          deadnix --fail .
          touch $out
        '';

      leak-guard = pkgs.runCommand "leak-guard" {} ''
        ${leakGuard}/bin/leak-guard ${./.}
        touch $out
      '';

      leak-guard-test = pkgs.runCommand "leak-guard-test" {} ''
        ${leakGuardTest}/bin/leak-guard-test ${leakGuard}/bin/leak-guard
        touch $out
      '';
    };

    darwinConfigurations = {
      neo = mkDarwinHost "quidome" "neo";
    };

    nixosConfigurations = {
      nimbus = mkHost "quidome" "nimbus";
      truce = mkHost "quidome" "truce";
      bea = mkHost "quidome" "bea";

      # Bootable images
      baseIso = inputs.nixpkgs.lib.nixosSystem {
        inherit system;
        modules = [
          "${inputs.nixpkgs}/nixos/modules/installer/cd-dvd/installation-cd-minimal.nix"
          ./live-image/base.nix
        ];
      };
      bcachefsIso = inputs.nixpkgs.lib.nixosSystem {
        inherit system;
        modules = [
          "${inputs.nixpkgs}/nixos/modules/installer/cd-dvd/installation-cd-minimal-new-kernel-no-zfs.nix"
          ./live-image/bcachefs.nix
        ];
      };
    };
  };
}
