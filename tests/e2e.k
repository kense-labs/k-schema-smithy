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
    print("E2E OK");
}
