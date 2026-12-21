namespace id_multibase;
import std;
import .internal.id_multibase_core;

struct MultibaseInfo {
    prefix:      u8  = 0,
    decoded_len: i64 = 0,
}

inline fn multibase_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "empty multibase input or missing payload"; }
    if rc == 2 { return "unsupported multibase prefix"; }
    return "malformed multibase payload";
}

inline fn decode_base(encoded: const u8[:], out: u8[>..]&, info: MultibaseInfo&) -> i64 {
    info = MultibaseInfo { .. };
    if encoded.len < 2 {
        return 1;
    }
    let pref = encoded[0];
    let body = encoded[1..encoded.len];
    var tmp: u8[>..] = [];
    if pref == 102 {
        if !id_multibase_core::decode_hex_strict(body, false, tmp) { return 3; }
    } else if pref == 70 {
        if !id_multibase_core::decode_hex_strict(body, true, tmp) { return 3; }
    } else if pref == 98 {
        if !id_multibase_core::decode_b32_lower(body, tmp) { return 3; }
    } else {
        return 2;
    }
    out.append(tmp[..]);
    info = MultibaseInfo { prefix: pref, decoded_len: tmp.len };
    return 0;
}
