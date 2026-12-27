{lib, ...}: {
  den.lib.niksos = {
    netbirdPolicy = import ./policy.nix {inherit lib;};
    netbirdManagementUrl = import ./management-url.nix;
    netbirdSetupLogin = import ./setup-login.nix {inherit lib;};
  };
}
