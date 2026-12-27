{lib}: {
  name,
  options,
  aspect,
  imports ? [],
  validate ? (_: true),
}: args: let
  inherit (builtins) deepSeq removeAttrs;
  inherit (lib) assertMsg evalModules mkOption types;

  settings =
    (evalModules {
      prefix = ["capabilities" name];
      modules =
        imports
        ++ [
          {
            options =
              options
              // {
                instanceName = mkOption {
                  type = types.strMatching "[a-zA-Z0-9][a-zA-Z0-9_-]*";
                  default = "default";
                };
              };
          }
          {config = args;}
        ];
    }).config;

  instance = aspect (removeAttrs settings ["instanceName"]);
in
  assert assertMsg (validate settings) "Invalid ${name} capability settings";
    deepSeq settings (instance // {name = "${name}-${settings.instanceName}";})
