{
  assets,
  den,
  lib,
  ...
}: let
  inherit (lib) mkForce;

  inherit (import ../lib.nix {inherit lib;}) mkHostProvides;
in {
  den.aspects.niksne = {
    includes =
      (with den.batteries; [
        primary-user
        (user-shell "fish")

        host-aspects
      ])
      ++ [
        ({user, ...}: {
          os = {
            users.users.${user.userName}.initialHashedPassword =
              mkForce "$y$j9T$LJAsKCn5LTE4J7mu8opMl.$FHuKUWnTcya6h0eVqREcST0FSwwHFJtlG82WOL2Y0f3";
          };
        })
      ];

    provides = mkHostProvides ./.;

    homeManager = {
      theme = {
        flavor = "mocha";
        accent = "blue";

        wallpaper = "${assets}/wallpapers/night_forest.png";
      };
    };

    user = {
      description = "NikSne";
      extraGroups = [
        "input"
        "video"
        "dialout"
        "i2c"
        "wireshark"
      ];
    };
  };
}
