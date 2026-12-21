namespace schema_smithy;

import std;
import .internal.schema_smithy_core;

struct ShapeMember {
    name:     u8[..23] = "",
    target:   u8[..23] = "",
    required: bool     = false,
}

struct SmithyModel {
    ns:           u8[..47]        = "",
    shape_name:   u8[..23]        = "",
    members:      ShapeMember[16] = [ShapeMember { .. }; 16],
    member_count: i64             = 0,
}

inline fn smithy_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "missing_namespace"; }
    if rc == 2 { return "syntax_error"; }
    return "unresolved_target_shape";
}

fn read_shape(idl: const u8[:], out: SmithyModel&) -> i64 {
    var next = SmithyModel { .. };
    var in_struct = false;
    var saw_struct = false;
    var next_req = false;

    for raw in split(idl, '\n') {
        let line = trim(raw);
        if line.len == 0 || starts_with(line, "//") {
            continue;
        }
        if starts_with(line, "namespace ") {
            let n = trim(schema_smithy_core::_k_sub(line, 10, line.len));
            if n.len == 0 || n.len > 47 { return 1; }
            next.ns = n;
        } else if !in_struct && schema_smithy_core::_k_sw(line, "structure ") && schema_smithy_core::_k_ew(line, "{") {
            let sn = trim(schema_smithy_core::_k_sub(line, 10, line.len - 1));
            if sn.len == 0 || sn.len > 23 { return 2; }
            next.shape_name = sn;
            in_struct = true;
            saw_struct = true;
        } else if in_struct && line == "}" {
            in_struct = false;
        } else if in_struct && line == "@required" {
            next_req = true;
        } else if in_struct {
            let m_raw, t_raw, ok = split_once(line, ':');
            if !ok { return 2; }
            let mn = trim(m_raw);
            let tg = trim(t_raw);
            if mn.len == 0 || mn.len > 23 || tg.len == 0 || tg.len > 23 || next.member_count >= 16 {
                return 2;
            }
            if !schema_smithy_core::is_smithy_primitive(tg) && tg != next.shape_name[..] {
                return 3;
            }
            next.members[(next.member_count) & 15] = ShapeMember { name: mn, target: tg, required: next_req };
            next.member_count += 1;
            next_req = false;
        } else {
            return 2;
        }
    }
    if next.ns.len == 0 {
        return 1;
    }
    if !saw_struct || in_struct {
        return 2;
    }
    out = next;
    return 0;
}
