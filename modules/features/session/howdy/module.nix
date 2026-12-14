{
  den.aspects.howdy = {
    os = {
      services = {
        howdy = {
          enable = true;
          settings = {
            core = {
              abort_if_ssh = true;
              abort_if_lid_closed = true;
            };
          };
        };

        linux-enable-ir-emitter.enable = true;
      };

      security.pam = {
        howdy.enable = false;

        services = {
          login.howdy = {
            enable = true;
            control = "sufficient";
          };
          greetd.howdy = {
            enable = true;
            control = "sufficient";
          };
          sudo.howdy = {
            enable = true;
            control = "sufficient";
          };
        };
      };
    };
  };
}
