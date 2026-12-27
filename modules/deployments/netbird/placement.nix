{lib}: site: let
  inherit (lib) filterAttrs;
  enrolls = key: key ? file || builtins.hasAttr key.age (site.setupKeys or {});
in {
  inherit enrolls;
  enrolledExits = filterAttrs (_: exit: enrolls exit.setupKey) site.exits;
  lan = site.lan or null != null && enrolls site.lan.setupKey;
  transit = site.auto or null != null && enrolls site.auto.entryKey && enrolls site.auto.upstreamKey;
}
