namespace schema_smithy_core;

import std;

fn is_smithy_primitive(t: const u8[:]) -> bool {
    return t == "String" || t == "Integer" || t == "Long" || t == "Boolean" || t == "Blob" || t == "Timestamp";
}
