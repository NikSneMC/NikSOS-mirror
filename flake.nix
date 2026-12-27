# DO-NOT-EDIT. This file was auto-generated using github:denful/flake-file.
# Use `nix run .#write-flake` to regenerate it.
{
  outputs = inputs:
    inputs.flake-parts.lib.mkFlake {inherit inputs;}
    ((inputs.import-tree.match ".*/module\\.nix") ./modules);

  inputs = {
    agenix = {
      url = "github:ryantm/agenix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    agenix-rekey = {
      url = "github:oddlama/agenix-rekey/11b98ab2da10216a9a374db1167d8a9b5b1fda31";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    agenix-template.url = "github:jhillyerd/agenix-template";
    catppuccin.url = "github:catppuccin/nix";
    cord-hx = {
      url = "github:NikSneMC/cord.hx";
      inputs = {
        flake-compat.follows = "flake-compat";
        flake-parts.follows = "flake-parts";
        naersk.follows = "naersk";
        nhx.follows = "nhx";
        systems.follows = "systems";
      };
    };
    dbdelve.url = "github:ShayanAbbas1/dbdelve";
    den.url = "github:denful/den/v0.21.0";
    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    fenix = {
      url = "github:nix-community/fenix";
      inputs = {
        nixpkgs.follows = "";
        rust-analyzer-src.follows = "";
      };
    };
    flake-compat.url = "github:NixOS/flake-compat";
    flake-file.url = "github:denful/flake-file";
    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };
    flake-utils = {
      url = "github:numtide/flake-utils";
      inputs.systems.follows = "systems";
    };
    freesmlauncher = {
      url = "github:ndfined-crp/freesmlauncher-nix";
      inputs.nixpkgs-darwin.follows = "";
    };
    fuerteboote = {
      url = "github:hugoallaine/fuerteboote";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    git-helper = {
      url = "github:NiKSneMC/git-helper";
      inputs = {
        flake-compat.follows = "flake-compat";
        flake-parts.follows = "flake-parts";
        naersk.follows = "naersk";
        systems.follows = "systems";
      };
    };
    git-hooks = {
      url = "github:cachix/git-hooks.nix";
      inputs = {
        flake-compat.follows = "flake-compat";
        nixpkgs.follows = "nixpkgs";
      };
    };
    gitignore = {
      url = "github:hercules-ci/gitignore.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    helium-browser = {
      url = "github:cjavad/nixpille-helium";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    iets.url = "github:NikSneMC/iets/usable";
    import-tree.url = "github:vic/import-tree";
    luciole.url = "github:noctalia-dev/luciole";
    master.url = "github:NixOS/nixpkgs/master";
    naersk = {
      url = "github:nix-community/naersk";
      inputs = {
        fenix.follows = "fenix";
        nixpkgs.follows = "";
      };
    };
    nh-system-manager.url = "github:XYenon/nh/feat/system-manager";
    nhx.url = "github:Ra77a3l3-jar/nhx";
    niri = {
      url = "github:NikSneMC/niri-flake/usable";
      inputs = {
        niri-stable.follows = "";
        nixpkgs-stable.follows = "";
        xwayland-satellite-stable.follows = "";
      };
    };
    niri-autoselect-portal = {
      url = "git+https://codeberg.org/debugloop/niri-autoselect-portal.git";
      inputs.pre-commit-hooks.follows = "git-hooks";
    };
    nix-cachyos-kernel = {
      url = "github:xddxdd/nix-cachyos-kernel/release";
      inputs = {
        flake-compat.follows = "flake-compat";
        flake-parts.follows = "flake-parts";
      };
    };
    nix-index-database = {
      url = "github:nix-community/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixcord = {
      url = "github:4evy/nixcord";
      inputs = {
        home-manager.follows = "home-manager";
        nix-darwin.follows = "";
        nixpkgs.follows = "nixpkgs";
        nixpkgs-ci.follows = "";
        nixpkgs-packages.follows = "nixpkgs";
      };
    };
    nixos-hardware = {
      url = "github:NixOS/nixos-hardware";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixpkgs.follows = "unstable";
    noctalia.url = "github:noctalia-dev/noctalia/cachix";
    noctalia-greeter.url = "github:noctalia-dev/noctalia-greeter";
    noctalia-plugins-community = {
      url = "github:noctalia-dev/community-plugins";
      flake = false;
    };
    noctalia-plugins-official = {
      url = "github:noctalia-dev/official-plugins";
      flake = false;
    };
    rust-overlay = {
      url = "github:oxalica/rust-overlay";
      inputs.nixpkgs.follows = "";
    };
    spicetify-nix = {
      url = "github:Gerg-L/spicetify-nix";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        systems.follows = "systems";
      };
    };
    stable.url = "github:NixOS/nixpkgs/nixos-26.05";
    system-manager = {
      url = "github:numtide/system-manager";
      inputs = {
        flake-compat.follows = "flake-compat";
        nixpkgs.follows = "nixpkgs";
        userborn.inputs = {
          flake-parts.follows = "flake-parts";
          pre-commit-hooks-nix.follows = "git-hooks";
          systems.follows = "systems";
        };
      };
    };
    systems.url = "github:nix-systems/default";
    templates = {
      url = "github:NikSneMC/templates";
      inputs = {
        flake-compat.follows = "flake-compat";
        flake-parts.follows = "flake-parts";
        git-hooks.follows = "git-hooks";
        nixpkgs.follows = "nixpkgs";
        systems.follows = "systems";
      };
    };
    tofunix.url = "gitlab:TECHNOFAB/tofunix?dir=lib";
    try-rs = {
      url = "github:tassiovirginio/try-rs";
      inputs = {
        flake-utils.follows = "flake-utils";
        rust-overlay = {
          follows = "rust-overlay";
          inputs.nixpkgs.follows = "try-rs/nixpkgs";
        };
      };
    };
    unstable.url = "github:NixOS/nixpkgs/nixos-unstable";
    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs = {
        home-manager.follows = "home-manager";
        nixpkgs.follows = "nixpkgs";
      };
    };
  };
}
