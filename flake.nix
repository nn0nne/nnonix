{
  description = "Nnonne's";
  inputs = {
    nixpkgs = {
      url = "github:NixOS/nixpkgs/nixos-26.05";
    };

    nixpkgs-unstable = {
      url = "github:NixOS/nixpkgs/nixos-unstable";
    };

    mangowm = {
      url = "github:mangowm/mango";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    home-manager = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    helium = {
      url = "github:schembriaiden/helium-browser-nix-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # yazi = {
    #   url = "github:sxyazi/yazi";
    # };

    nix-cachyos-kernel = {
      url = "github:xddxdd/nix-cachyos-kernel/release";
    };

  };

  outputs =
    {
      self,
      nixpkgs,
      home-manager,
      # yazi,
      nix-cachyos-kernel,
      ...
    }@inputs:
    {
      nixosConfigurations.nnonix = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        specialArgs = { inherit inputs; };
        modules = [
          ./configuration.nix
          home-manager.nixosModules.home-manager
          {
            home-manager = {
              useGlobalPkgs = true;
              useUserPackages = true;
              users.nnonne = import ./home.nix;
              extraSpecialArgs = { inherit inputs; };
              backupFileExtension = "backup";
            };
          }
          # (
          #   { pkgs, ... }:
          #   {
          #     environment.systemPackages = [
          #       (yazi.packages.${pkgs.system}.default.override {
          #         _7zz = pkgs._7zz-rar; # Support for RAR extraction
          #       })
          #     ];
          #   }
          # )
          (
            { pkgs, ... }:
            {
              nixpkgs.overlays = [
                nix-cachyos-kernel.overlays.pinned
              ];
              boot.kernelPackages = pkgs.cachyosKernels.linuxPackages-cachyos-lts-x86_64-v4;
            }

          )
        ];
      };
    };
}
