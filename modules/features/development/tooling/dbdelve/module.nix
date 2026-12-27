{
  flake-file.inputs = {
    dbdelve.url = "github:ShayanAbbas1/dbdelve";
  };

  den.aspects.dbdelve = {
    homeManager = {inputs', ...}: {
      home.packages = [inputs'.dbdelve.packages.default];
    };
  };
}
