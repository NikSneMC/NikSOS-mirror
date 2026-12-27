{
  credentialRequirements.NETBIRD_TOKEN = "secret";
  owner = "netbirdio";
  repo = "netbird";
  version = "0.0.11-niksos.2";
  package = pkgs:
    pkgs.callPackage (
      {
        buildGoModule,
        fetchFromGitHub,
      }:
        buildGoModule {
          pname = "terraform-provider-netbird-patched";
          version = "0.0.11";
          src = fetchFromGitHub {
            owner = "netbirdio";
            repo = "terraform-provider-netbird";
            rev = "fcec8e3702d248ad0c0d8f6d8a47116db6b07548";
            hash = "sha256-ojtMtGmSokA6x1ut09W6Oc8ESGT0fpLoorc5XNQvpyY=";
          };
          vendorHash = "sha256-s5UVLL+BZX8dTGL8SZXvPJcyPFxzIOf0VEW9iYZZ1b8=";
          patches = [./peer-ip.patch ./provision-existing-user.patch];
          subPackages = ["."];
        }
    ) {};
}
