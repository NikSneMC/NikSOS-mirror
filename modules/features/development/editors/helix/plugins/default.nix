{import-tree}: {
  imports = (import-tree.matchNot ".*/(default|cord)\\.nix").leaves ./.;

  programs.nhx = {
    steel = {
      enable = true;
      lsp.enable = true;
    };
  };
}
