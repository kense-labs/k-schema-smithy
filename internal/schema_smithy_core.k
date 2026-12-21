namespace schema_smithy_core;

import std;

inline fn _k_sub(b: const u8[:], a: i64, c: i64) -> const u8[:] {
    let lo = if a < 0 { 0 } else if a > b.len { b.len } else { a };
    let hi = if c < lo { lo } else if c > b.len { b.len } else { c };
    return b[lo..hi];
}

inline fn _k_sw(s: const u8[:], p: const u8[:]) -> bool {
    if p.len > s.len { return false; }
    let w = s[0..p.len];
    for i in w.len { if w[i] != p[i] { return false; } }
    return true;
}

inline fn _k_ew(s: const u8[:], p: const u8[:]) -> bool {
    if p.len > s.len { return false; }
    let w = s[s.len - p.len..s.len];
    for i in w.len { if w[i] != p[i] { return false; } }
    return true;
}
inline fn is_smithy_primitive(t: const u8[:]) -> bool {
    return t == "String" || t == "Integer" || t == "Long" || t == "Boolean" || t == "Blob" || t == "Timestamp";
}
