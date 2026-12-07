# The grammar's L1 renames here (R10 rule 3): the checked composites are
# `checkedListOf`/`checkedAttrsOf`/`checkedOption`, and the nullary checker is `checkedAttrs`.
# `listOf`, `attrsOf`, `attrs` and `option` are no published names at all:
# gen-merge's option types hold the first three, and each successor mints under
# the constructor its name was built from.
{ genTypes, ... }:
let
  t = genTypes;
  # agree on one input, differ on a control input
  serves = ty: ok: bad: [
    (ty.verify ok == null)
    (ty.verify bad == null)
  ];
in
{
  flake.tests.types-grammar-renames.test-old-names-are-no-names = {
    expr = map (n: t ? ${n}) [
      "listOf"
      "attrsOf"
      "attrs"
    ];
    expected = [
      false
      false
      false
    ];
  };

  flake.tests.types-grammar-renames.test-option-is-no-name = {
    expr = {
      option = t ? option;
      successor = t ? checkedOption;
    };
    expected = {
      option = false;
      successor = true;
    };
  };

  flake.tests.types-grammar-renames.test-successors-serve = {
    expr = {
      listOf = serves (t.checkedListOf t.int) [ 1 ] [ "a" ];
      attrsOf = serves (t.checkedAttrsOf t.int) { a = 1; } { a = "a"; };
      option = serves (t.checkedOption t.int) null "a";
      attrs = serves t.checkedAttrs { a = 1; } [ 1 ];
      attrsName = t.checkedAttrs.name;
      ctors = map (ty: (t.payloadOf ty).ctor) [
        (t.checkedListOf t.int)
        (t.checkedAttrsOf t.int)
        (t.checkedOption t.int)
      ];
    };
    expected = {
      listOf = [
        true
        false
      ];
      attrsOf = [
        true
        false
      ];
      option = [
        true
        false
      ];
      attrs = [
        true
        false
      ];
      attrsName = "attrs";
      ctors = [
        "listOf"
        "attrsOf"
        "option"
      ];
    };
  };
}
