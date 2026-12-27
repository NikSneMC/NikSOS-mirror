user: let
  firstName = user.firstName or null;
  lastName = user.lastName or null;
  nickname = user.nickname or null;
  displayNickname = user.displayNickname or false;
  gender = user.gender or null;
  phone = user.phone or null;
  preferredLanguage = user.preferredLanguage or null;
  nonBlank = value: builtins.isString value && builtins.match ".*[^[:space:]].*" value != null;
  hasFullName = nonBlank firstName && nonBlank lastName;
  genders = {
    female = {
      bootstrap = 1;
      provider = "GENDER_FEMALE";
    };
    male = {
      bootstrap = 2;
      provider = "GENDER_MALE";
    };
  };
in
  if !hasFullName
  then throw "Zitadel user ${user.username} needs both firstName and lastName"
  else if displayNickname && !nonBlank nickname
  then throw "Zitadel user ${user.username}: displayNickname requires a non-blank nickname"
  else if gender != null && (!builtins.isString gender || !builtins.hasAttr gender genders)
  then throw "Zitadel user ${user.username}: gender must be female, male, or diverse"
  else if phone != null && (!builtins.isString phone || builtins.match "[+][1-9][0-9]{1,14}" phone == null)
  then throw "Zitadel user ${user.username}: phone must use international E.164 format"
  else if preferredLanguage != null && !nonBlank preferredLanguage
  then throw "Zitadel user ${user.username}: preferredLanguage must be a language tag"
  else {
    inherit firstName lastName;
    displayName =
      if displayNickname
      then nickname
      else "${firstName} ${lastName}";
    nickname =
      if nonBlank nickname
      then nickname
      else "${firstName}${lastName}";
    gender =
      if gender == null
      then null
      else genders.${gender};
    inherit phone preferredLanguage;
  }
