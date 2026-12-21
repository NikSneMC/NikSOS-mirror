{
  config,
  lib,
  ...
}: let
  inherit (lib) mkOption genAttrs mkIf mkOverride;
  inherit (lib.types) lines;
  shellInit = mkOption {
    type = lines;
    default = "";
    description = "Initialization for managed shells.";
  };
in {
  options.environment = {
    inherit shellInit;
    interactiveShellInit = shellInit;
  };
  options.programs = genAttrs ["bash" "zsh" "fish"] (_: {interactiveShellInit = shellInit;});

  config = {
    environment.extraInit = config.environment.shellInit;
    environment.etc.gitconfig = mkIf ((config.programs.git.config or []) == [{}]) {
      enable = false;
    };
    home-manager.sharedModules = [
      {
        programs = {
          bash.initExtra = config.environment.interactiveShellInit + "\n" + config.programs.bash.interactiveShellInit;
          zsh.initContent = config.environment.interactiveShellInit + "\n" + config.programs.zsh.interactiveShellInit;
          fish.interactiveShellInit = config.programs.fish.interactiveShellInit;
          nix-index = mkIf (config.programs.nix-index.enable or false) {
            enableBashIntegration = mkOverride 900 false;
            enableFishIntegration = mkOverride 900 false;
            enableZshIntegration = mkOverride 900 false;
          };
        };
      }
    ];
  };
}
