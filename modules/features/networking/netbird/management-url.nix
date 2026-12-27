url: let
  inherit (builtins) elemAt match;
  parts = match "https://([[][0-9A-Fa-f:.]+[]]|[a-zA-Z0-9.-]+)(:([0-9]+))?/?" url;
  port = elemAt parts 2;
in
  if parts == null
  then throw "NetBird management URL must be a bare HTTPS origin."
  else {
    Scheme = "https";
    Host = "${elemAt parts 0}:${
      if port == null
      then "443"
      else port
    }";
  }
