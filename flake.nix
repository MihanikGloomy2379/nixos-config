{
  description = "My NixOS config";

  inputs = {

	# Для обновления поменять числа в конце ссылки
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";
	home-manager = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Нестабильная ветка NixOS
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";
 	
    noctalia = {
        url = "github:noctalia-dev/noctalia";
      };

    # Flatpak
    nix-flatpak.url = "github:gmodena/nix-flatpak";

    zen-browser = {
    	url = "github:youwen5/zen-browser-flake";
    	inputs.nixpkgs.follows = "nixpkgs-unstable";
    };
    helium = {
    	url = "github:schembriaiden/helium-browser-nix-flake";
    	inputs.nixpkgs.follows = "nixpkgs-unstable";
	};

	nix-openclaw.url = "github:openclaw/nix-openclaw";
  };

  outputs =
    { self, nixpkgs, nixpkgs-unstable, home-manager, nix-flatpak, nix-openclaw, ... }@inputs:
    let
      system = "x86_64-linux";
      lib = nixpkgs.lib;

      # Пакеты из unstable с разрешёнными несвободными лицензиями (unstable.<пакет>)
      unstable = import nixpkgs-unstable {
        inherit system;
        config.allowUnfree = true;
      };

      # Автосбор всех *.nix файлов из ./home-manager в список путей для импорта
      homeImports = builtins.attrValues (
        builtins.mapAttrs
          (name: _: ./home-manager/${name})
          (lib.filterAttrs
            (name: type:
              type == "regular" && builtins.match ".*\\.nix$" name != null)
            (builtins.readDir ./home-manager)
          )
      );
    in
    {
      nixosConfigurations.mihanik = lib.nixosSystem {
        inherit system;
        specialArgs = { inherit inputs unstable; };
        modules = [
          ./configuration.nix
          ./packages.nix
          ./hardware-configuration.nix
          ./xray.nix
          ./regreet.nix
          nix-flatpak.nixosModules.nix-flatpak
          home-manager.nixosModules.home-manager
          { nixpkgs.overlays = [ nix-openclaw.overlays.default ]; }
          {
            home-manager = {
              useGlobalPkgs = true;
              useUserPackages = true;
              backupFileExtension = "backup";
              users.mihanik = {
                home.stateVersion = "25.05"; # НЕ менять — версия первой установки
                imports = homeImports ++ [ inputs.noctalia.homeModules.default ];
              };
            };
          }
        ];
      };
    };
}
