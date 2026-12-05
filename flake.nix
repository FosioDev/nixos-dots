{
  description = "Main flake file";

  # Кеш, чтоб не компилить некоторый софт
  # Сам софт будет в inputs.nix
  nixConfig = {
    extra-substituters = [
      "https://cache.forall.systems"
      "https://nix-gaming.cachix.org"
    ];
    extra-trusted-public-keys = [
      # https://github.com/mrshmllow/affinity-nix
      "cache.forall.systems:5PmD7QO4MSF8YgyRZtkSGXRDo96H3bybIf2SsQh8ScI="

      # https://github.com/fufexan/nix-gaming
      "nix-gaming.cachix.org-1:nbjlureqMbRAxR1gJ/f3hxemL9svXaZF/Ees8vCUUs4="
    ];
  };

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.05";
    nixpkgs2.url = "github:nixos/nixpkgs/nixos-unstable";
    nixpkgsld.url = "github:nixos/nixpkgs/nixos-unstable";
    nixpkgs-stable.url = "github:nixos/nixpkgs/nixos-25.05";

    # Лок конкретного софта
    strawberry.url = "github:nixos/nixpkgs/nixos-26.05";
    throne.url = "github:nixos/nixpkgs/nixos-26.05";
    waybar.url = "github:Alexays/Waybar";
    mpv-ffmpeg.url = "github:nixos/nixpkgs/nixos-unstable";
    pi.url = "github:nixos/nixpkgs/nixos-unstable";

    # Внешние flake inputs
    home-manager = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    stylix = {
      url = "github:nix-community/stylix/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    uniclip = {
      url = "github:yurinek0/uniclip-rs";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    sway-layout-sync = {
      url = "github:fosiodev/sway-layout-sync";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    swayimg = {
      url = "github:fosiodev/swayimg";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    freesmlauncher = {
      url = "github:FreesmTeam/FreesmLauncher";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    mchose = {
      url = "github:fosiodev/mchose-linux";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    n9ctrl = {
      url = "github:fosiodev/n9ctrl";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    waybar-climate = {
      url = "github:fosiodev/waybar-climate";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # nix-gaming.url = "github:fufexan/nix-gaming";
  };

  outputs = { self, nixpkgs, ... }@inputs: let
    username = "fosio";
    state = "26.05"; # Брать значение из родного state и не менять его
    system = "x86_64-linux";
    config = { allowUnfree = true; };

    pkgs  = import nixpkgs { inherit system config; };
    pkgs2 = import inputs.nixpkgs2 { inherit system config; };
    spkgs = import inputs.nixpkgs-stable { inherit system config; };
    pkgsld = import inputs.nixpkgsld { inherit system config; };
    strawberry = import inputs.strawberry { inherit system config; };
    throne = import inputs.throne { inherit system config; };
    mpv-ffmpeg = import inputs.mpv-ffmpeg { inherit system config; };
    pi = import inputs.pi { inherit system config; };

    commonArgs = {
      inherit username state spkgs pkgs2 pkgsld strawberry throne mpv-ffmpeg pi inputs;
    };
  in {
    nixosConfigurations.nixos = nixpkgs.lib.nixosSystem {
      inherit system pkgs;
      specialArgs = commonArgs;
      modules = [
        ./configuration.nix

        inputs.home-manager.nixosModules.home-manager {
          home-manager.useGlobalPkgs = true;
          home-manager.useUserPackages = true;
          home-manager.extraSpecialArgs = commonArgs;
        }
        inputs.stylix.nixosModules.stylix
      ];
    };
  };
}
