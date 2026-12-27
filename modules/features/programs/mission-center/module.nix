{
  den.aspects.mission-center = {
    homeManager = {inputs', ...}: {
      home.packages = with inputs'.stable.legacyPackages; [mission-center];
    };
  };
}
