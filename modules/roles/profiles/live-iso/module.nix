{den, ...}: {
  den.aspects.live-iso = {
    includes = with den.aspects; [amnezia];

    os = {
      config,
      lib,
      modulesPath,
      pkgs,
      ...
    }: let
      inherit (lib) mkForce toUpper;
      inherit (config.networking) hostName;
    in {
      imports = ["${modulesPath}/installer/cd-dvd/installation-cd-minimal.nix"];

      image.baseName = mkForce "niksos-${hostName}-${config.system.nixos.label}-${pkgs.stdenv.hostPlatform.system}";
      isoImage.volumeID = "NIKSOS_${toUpper hostName}";

      hardware.cpu = {
        amd.updateMicrocode = true;
        intel.updateMicrocode = true;
      };

      users.users = {
        nixos.enable = false;
        root.initialHashedPassword = "";
        niksos = {
          isNormalUser = true;
          extraGroups = ["wheel" "networkmanager" "video"];
          initialHashedPassword = "";
        };
      };

      nix.settings.trusted-users = mkForce ["root" "niksos"];

      services = {
        openssh = {
          enable = true;
          settings = {
            AllowUsers = ["niksos"];
            AuthenticationMethods = "password";
            KbdInteractiveAuthentication = false;
            PasswordAuthentication = true;
            PermitEmptyPasswords = false;
            PermitRootLogin = "no";
          };
        };
        getty = {
          autologinUser = mkForce "niksos";
          helpLine = mkForce ''
            The live "niksos" and "root" accounts have no local password.
            Set a password with `passwd` before connecting over SSH as niksos.
            Remote root login is disabled. To connect to Wi-Fi, run `nmtui`.
          '';
        };
      };
    };
  };
}
