{
  config,
  lib,
  ...
}: {
  options.environment.profileRelativeSessionVariables = lib.mkOption {
    type = lib.types.attrsOf (lib.types.listOf lib.types.str);
    default = {};
    description = "Session variable paths appended to each System Manager profile, in profile precedence order.";
  };

  config.environment.sessionVariables =
    lib.mapAttrs (
      _: suffixes:
        lib.mkAfter (lib.concatMap (profile: map (suffix: "${profile}${suffix}") suffixes)
          (lib.reverseList config.environment.profiles))
    )
    config.environment.profileRelativeSessionVariables;
}
