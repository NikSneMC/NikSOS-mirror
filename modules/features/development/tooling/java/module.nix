{inputs, ...}: {
  den.aspects.java = {
    systemManager = {
      imports = ["${inputs.system-manager.inputs.nixpkgs}/nixos/modules/programs/java.nix"];
    };

    os = {pkgs, ...}: {
      programs.java = {
        enable = true;
        package = pkgs.zulu21;
      };

      environment.variables.JAVA_HOME = "${pkgs.zulu25}/";
    };

    homeManager = {pkgs, ...}: {
      programs.java = {
        enable = true;
        package = pkgs.zulu21;
      };
    };
  };
}
