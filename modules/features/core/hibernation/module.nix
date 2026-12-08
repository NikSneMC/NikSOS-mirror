{
  den.aspects.hibernation = {
    os = {
      systemd = {
        sleep.settings.Sleep = {
          AllowHibernation = true;
          AllowSuspendThenHibernate = true;
          HibernateDelaySec = "30min";
        };
        tmpfiles.rules = [
          "w /sys/power/image_size - - - - 0"
        ];
      };
    };
  };
}
