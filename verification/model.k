import std;
import schema_smithy from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    for has_ns in 2 {
        for req_flag in 2 {
            for target_i in 3 {
                for closed in 2 {
                    var s = str("");
                    if has_ns == 1 { s.append("namespace k.demo\n"); }
                    s.append("structure Node {\n");
                    if req_flag == 1 { s.append("  @required\n"); }
                    s.append("  f: ");
                    s.append(if target_i == 0 { "String\n" } else if target_i == 1 { "Node\n" } else { "Missing\n" });
                    if closed == 1 { s.append("}"); }
                    let expected = has_ns == 1 && target_i < 2 && closed == 1;
                    var m = schema_smithy::SmithyModel { .. };
                    let rc = schema_smithy::read_shape(s[..], m);
                    let actual = rc == 0;
                    let post = if expected {
                        m.member_count == 1 && m.members[0].required == (req_flag == 1)
                    } else {
                        m.member_count == 0 && rc != 0
                    };
                    law(idx, expected, actual, post);
                    idx += 1;
                }
            }
        }
    }
}
