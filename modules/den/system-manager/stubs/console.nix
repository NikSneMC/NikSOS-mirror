{
  config,
  lib,
  ...
}: {
  options.console = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = false;
      readOnly = true;
      description = "Whether System Manager owns the virtual console. The parent OS owns it.";
    };
    colors = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [];
      description = "NixOS virtual console palette. System Manager cannot set boot-time palette parameters.";
    };
  };

  config.assertions = [
    {
      assertion = config.console.colors == [];
      message = "System Manager cannot change the virtual console palette; the parent OS owns the kernel command line.";
    }
  ];
}
