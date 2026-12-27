{lib}: {
  roles,
  permissions,
  scope,
}: let
  inherit (builtins) attrValues concatMap deepSeq elem length mapAttrs;
  inherit (lib) assertMsg unique;

  expand = kind: records: let
    visit = path: id: let
      record = records.${id};
    in
      assert assertMsg (records ? ${id}) "${scope}: unknown ${kind} ${id}";
      assert assertMsg (!(elem id path)) "${scope}: cyclic ${kind} inclusion at ${id}";
        concatMap (visit (path ++ [id])) record.includes ++ [id];
  in
    mapAttrs (id: _: unique (visit [] id)) records;

  roleTree = expand "role" roles;
  permissionTree = expand "permission" permissions;
  collect = kind: tree: ids:
    assert assertMsg (length ids == length (unique ids)) "${scope}: repeated ${kind}";
      concatMap (id: tree.${id} or (throw "${scope}: unknown ${kind} ${id}")) ids;

  inherited =
    mapAttrs (_: ids:
      concatMap (id: collect "permission" permissionTree roles.${id}.permissions) ids)
    roleTree;
in
  deepSeq (attrValues permissionTree) (deepSeq inherited (subject:
      unique (collect "role" inherited subject.roles ++ collect "permission" permissionTree subject.permissions)))
