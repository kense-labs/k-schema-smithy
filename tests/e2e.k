import std;
import schema_smithy from "..";

fn main() {
    var m = schema_smithy::SmithyModel { .. };
    let idl = "namespace com.kense\nstructure GetUserInput {\n  @required\n  userId: String\n  limit: Integer\n}";
    assert(schema_smithy::read_shape(idl, m) == 0);
    assert(m.ns[..] == "com.kense" && m.shape_name[..] == "GetUserInput" && m.member_count == 2);
    assert(m.members[0].required && !m.members[1].required);

    let rc_ns = schema_smithy::read_shape("structure X {\n  id: String\n}", m);
    assert(rc_ns == 1 && schema_smithy::smithy_diagnostic(rc_ns) == "missing_namespace");

    let with_cmt = "// header comment\n\nnamespace com.kense\nstructure Node {\n  self: Node\n}";
    assert(schema_smithy::read_shape(with_cmt, m) == 0 && m.member_count == 1);
    assert(schema_smithy::read_shape("namespace a\nstructure S {\n  : String\n}", m) == 2);
    assert(schema_smithy::read_shape("namespace a\nstructure S {\n  x: UnknownShape\n}", m) == 3);
    assert(schema_smithy::read_shape("namespace a\nstructure S {\n  x: String", m) == 2);
    assert(schema_smithy::smithy_diagnostic(0) == "ok");
    assert(schema_smithy::smithy_diagnostic(2) == "syntax_error");
    assert(schema_smithy::smithy_diagnostic(3) == "unresolved_target_shape");
    print("E2E OK");
}
