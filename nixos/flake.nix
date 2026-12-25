{
  description = "NixOS configuration";

  inputs = {
    nixpkgs.url = "https://channels.nixos.org/nixpkgs-unstable/nixexprs.tar.zst";

    zen-browser = {
      url = "github:youwen5/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    caelestia-cli = {
      url = "github:caelestia-dots/cli";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    caelestia-shell = {
      url = "github:caelestia-dots/shell";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.quickshell.url = "github:quickshell-mirror/quickshell";
    };

    nix-flatpak.url = "github:gmodena/nix-flatpak";
    ytm-rs.url = "github:grapedjuice/ytm-rs";

    pixie-sddm.url = "github:xCaptaiN09/pixie-sddm";

    omp-nix.url = "github:yuxqiu/omp-nix";
    orca.url = "github:stslex/orca-nix";

    sls-steam = {
      url = "github:AceSLS/SLSsteam";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    savagewind.url = "github:Revivedx/SavageWindRecomp";

    prismlauncher-nodrm = {
      url = "git+https://codeberg.org/mysteriosa/prismlauncher-nodrm";
    };
  };

  outputs = { self, nixpkgs, home-manager, ... }@inputs: {
    nixosConfigurations.nixos = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";

      specialArgs = {
        inherit inputs;
      };

      modules = [
        {
          nixpkgs.overlays = [
            # Custom package overlays
            (final: prev: {
              zen-browser =
                inputs.zen-browser.packages.${prev.stdenv.hostPlatform.system}.default;

              ytm-rs =
                inputs.ytm-rs.packages.${prev.stdenv.hostPlatform.system}.default;

              pixie =
                inputs.pixie-sddm.packages.${prev.stdenv.hostPlatform.system}.pixie-sddm.override {
                  avatar = builtins.path {
                    path = /home/zephy/Pictures/pfp.jpeg;
                    name = "avatar";
                  };

                  background = builtins.path {
                    path = /home/zephy/Pictures/wallpapers/hollow-lock2.jpg;
                    name = "hollow-lock2";
                  };

                  accentColor = "#3F5F91";
                  autoColor = true;
                  backgroundColor = "#1A1C1E";
                  textColor = "#E2E2E6";
                  fontFamily = "JetBrains Mono";
                };

              omp = inputs.omp-nix.packages.${prev.stdenv.hostPlatform.system}.default;

              orca = inputs.orca.packages.${prev.stdenv.hostPlatform.system}.default;

              botw = inputs.savagewind.packages.${prev.stdenv.hostPlatform.system}.default;

              # Use prismlauncher-nodrm's own pinned nixpkgs instead of applying
              # its overlay to nixpkgs-unstable (which bumped PrismLauncher to 12.0.0)
              prismlauncher-nodrm =
                inputs.prismlauncher-nodrm.packages.${prev.stdenv.hostPlatform.system}.default;
            })
          ];
        }

        ./configuration.nix

        home-manager.nixosModules.default

        {
          home-manager = {
            useGlobalPkgs = true;
            useUserPackages = true;
            backupFileExtension = "backup";

            extraSpecialArgs = {
              inherit inputs;
            };

            users.zephy = import ./zephy/home.nix;
          };
        }
      ];
    };
  };
}