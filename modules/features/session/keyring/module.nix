{lib, ...}: let
  inherit (lib) mkForce;
in {
  den.aspects.keyring = {
    os = {
      services = {
        gnome.gnome-keyring.enable = mkForce false;
        oo7.enable = true;
      };

      security.pam.services = {
        login = {
          enableGnomeKeyring = mkForce false;
          oo7.enable = mkForce false;
        };

        greetd = {
          enableGnomeKeyring = false;
          oo7.enable = false;
        };
      };
    };
  };
}
