{lib}: settings: let
  inherit (builtins) attrNames attrValues concatMap elem;
  inherit (lib) mkOption types;
  text = mkOption {type = types.nonEmptyStr;};
  names = mkOption {type = types.listOf types.nonEmptyStr;};
  records = options:
    mkOption {
      type = types.attrsOf (types.submodule {inherit options;});
      default = {};
    };
  groupOptions = {
    name = text;
    managedPeers = mkOption {
      type = types.nullOr (types.listOf types.nonEmptyStr);
      default = null;
      description = "Exact membership by managed peer resource key, instead of peer name lookups.";
    };
    peers = mkOption {
      type = types.nullOr (types.listOf types.nonEmptyStr);
      default = null;
      description = "Null leaves existing membership unmanaged; a list manages exact membership.";
    };
  };
  ruleOptions = {
    name = text;
    protocol = mkOption {type = types.enum ["all" "tcp" "udp" "icmp"];};
    ports = names // {default = [];};
    bidirectional = mkOption {
      type = types.bool;
      default = false;
    };
    sources = names;
    destinations = names;
  };
  policyOptions = {
    name = text;
    rules = mkOption {type = types.listOf (types.submodule {options = ruleOptions;});};
  };
  setOptions = {
    peers = mkOption {
      type = types.attrsOf types.nonEmptyStr;
      default = {};
    };
    groups = records groupOptions;
    policies = records policyOptions;
    pingPolicies = records {
      name = text;
      ruleName = text;
      sources = names;
      destinations = names;
    };
    routes = records {
      description = text;
      network = text;
      peer = text;
      groups = names;
      accessControlGroups = names // {default = [];};
      skipAutoApply = mkOption {type = types.bool;};
    };
    provider = mkOption {
      type = types.nonEmptyStr;
      default = provider;
    };
  };
  cfg =
    (lib.evalModules {
      modules = [
        {
          options = {
            managementUrl = text;
            providerAlias = mkOption {
              type = types.strMatching "[a-zA-Z_][a-zA-Z0-9_-]*";
              default = "default";
            };
            accountName = mkOption {
              type = types.strMatching "[a-zA-Z_][a-zA-Z0-9_-]*";
              default = "default";
            };
            networkRange = mkOption {
              type = types.nullOr types.nonEmptyStr;
              default = null;
            };
            accountSettings = mkOption {
              type = types.attrs;
              default = {};
            };
            managedUsers = records {
              externalId = mkOption {
                type = types.nullOr (types.functionTo types.nonEmptyStr);
                default = null;
              };
              name = text;
              email = text;
              autoGroups = names;
              role = text;
            };
            managedPeers = records {
              id = text;
              name = text;
              ip = text;
              expiration = mkOption {
                type = types.nullOr types.bool;
                default = null;
              };
            };
            setupKeys = records {
              expirySeconds = mkOption {
                type = types.ints.unsigned;
                default = 86400;
              };
              type = mkOption {
                type = types.enum ["one-off" "reusable"];
                default = "one-off";
              };
              usageLimit = mkOption {
                type = types.nullOr types.ints.unsigned;
                default = null;
              };
            };
            routeSets = records setOptions;
            groups = records groupOptions;
            policies = records policyOptions;
          };
        }
        settings
      ];
    }).config;
  provider =
    if cfg.providerAlias == "default"
    then "netbird"
    else "netbird.${cfg.providerAlias}";
  base = {
    inherit provider;
    peers = {};
    inherit (cfg) groups policies;
    pingPolicies = {};
    routes = {};
  };
  sets = [base] ++ attrValues cfg.routeSets;
  uniqueKeys = field: let
    keys = concatMap (set: attrNames set.${field}) sets;
  in
    builtins.length keys == builtins.length (lib.unique keys);
  groups = concatMap (set: attrNames set.groups) sets;
  peers = concatMap (set: attrNames set.peers) sets;
  rules =
    concatMap (set:
      concatMap (policy: policy.rules) (attrValues set.policies)
      ++ attrValues set.pingPolicies)
    sets;
  routes = concatMap (set: attrValues set.routes) sets;
  managed = attrValues cfg.managedPeers;
  uniquePeerField = field: builtins.length managed == builtins.length (lib.unique (map (peer: peer.${field}) managed));
  hasAccountSettings = cfg.networkRange != null || cfg.accountSettings != {};
  valid =
    builtins.all uniquePeerField ["id" "ip" "name"]
    && builtins.all (set: set.provider == provider) sets
    && builtins.all uniqueKeys ["peers" "groups" "routes"]
    && (let
      keys = concatMap (set: attrNames set.policies ++ attrNames set.pingPolicies) sets;
    in
      builtins.length keys == builtins.length (lib.unique keys))
    && builtins.all (group:
      if group.managedPeers != null
      then group.peers == null && builtins.all (peer: cfg.managedPeers ? ${peer}) group.managedPeers
      else group.peers == null || builtins.all (peer: elem peer peers) group.peers)
    (concatMap (set: attrValues set.groups) sets)
    && !(elem "all-devices" groups)
    && builtins.all (rule: builtins.all (group: group == "all-devices" || elem group groups) (rule.sources ++ rule.destinations)) rules
    && builtins.all (route: elem route.peer peers && builtins.all (group: elem group groups) (route.groups ++ route.accessControlGroups)) routes;
  renderer = import ./route-set.nix {inherit lib;};
in
  assert lib.assertMsg valid "NetBird policy requires one scoped provider, unique resource names, and declared peer/group references"; {
    tofunix-provider = {
      netbird = import ./provider.nix;
    };
    tofunix = {
      ref,
      utils,
      ...
    }: {
      imports = map (renderer {inherit ref utils;}) sets;

      data = lib.optionalAttrs (builtins.any (rule: elem "all-devices" (rule.sources ++ rule.destinations)) rules) {
        netbird_group.all-devices = {
          inherit provider;

          name = "All";
        };
      };

      variable.NETBIRD_TOKEN = {
        type = "string";
        sensitive = true;
      };
      provider.netbird.${cfg.providerAlias} = {
        management_url = cfg.managementUrl;
        token = ref.var.NETBIRD_TOKEN;
      };
      resource =
        {
          netbird_setup_key =
            builtins.mapAttrs (name: key:
              {
                inherit name provider;
                inherit (key) type;
                expiry_seconds = key.expirySeconds;
              }
              // lib.optionalAttrs (key.usageLimit != null) {usage_limit = key.usageLimit;})
            cfg.setupKeys;
          netbird_user =
            builtins.mapAttrs (_: user:
              {
                inherit provider;
                inherit (user) role;

                is_service_user = false;
                auto_groups = map (name: ref.netbird_group.${name}.id) user.autoGroups;
                lifecycle.prevent_destroy = true;
                depends_on = lib.optional hasAccountSettings "netbird_account_settings.${cfg.accountName}";
              }
              // (
                if user.externalId == null
                then {inherit (user) name email;}
                else {external_id = user.externalId ref;}
              ))
            cfg.managedUsers;
          netbird_peer =
            builtins.mapAttrs (_: peer:
              {
                inherit (peer) id name ip;
                inherit provider;
                lifecycle.prevent_destroy = true;
                depends_on = lib.optional hasAccountSettings "netbird_account_settings.${cfg.accountName}";
              }
              // lib.optionalAttrs (peer.expiration != null) {
                login_expiration_enabled = peer.expiration;
                inactivity_expiration_enabled = peer.expiration;
              })
            cfg.managedPeers;
        }
        // lib.optionalAttrs hasAccountSettings {
          netbird_account_settings.${cfg.accountName} =
            cfg.accountSettings
            // lib.optionalAttrs (cfg.networkRange != null) {network_range = cfg.networkRange;}
            // {inherit provider;};
        };
      output =
        lib.mapAttrs' (name: _:
          lib.nameValuePair "netbird_setup_key_${name}" {
            value = ref.netbird_setup_key.${name}.key;
            sensitive = true;
          })
        cfg.setupKeys;
    };
  }
