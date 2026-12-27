{lib}: organization: owner: let
  inherit (lib) optionalAttrs;
  ownerProfile = import ./user-profile.nix owner;
in {
  InstanceName = organization;
  Org = {
    Name = organization;
    Human =
      {
        UserName = owner.username;
        FirstName = ownerProfile.firstName;
        LastName = ownerProfile.lastName;
        DisplayName = ownerProfile.displayName;
        Email.Address = owner.email;
      }
      // optionalAttrs (ownerProfile.nickname != null) {NickName = ownerProfile.nickname;}
      // optionalAttrs (ownerProfile.gender != null) {Gender = ownerProfile.gender.bootstrap;}
      // optionalAttrs (ownerProfile.preferredLanguage != null) {PreferredLanguage = ownerProfile.preferredLanguage;}
      // optionalAttrs (ownerProfile.phone != null) {Phone.Number = ownerProfile.phone;};
  };
}
