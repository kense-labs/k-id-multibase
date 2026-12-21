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

// Supported prefixes: 'f' base16, 'F' base16upper, 'b' base32, 'B' base32upper,
// 'z' base58btc, 'm' base64, 'u' base64url (all unpadded).
inline fn is_supported_prefix(prefix: u8) -> bool {
    return id_multibase_core::is_supported_prefix(prefix);
}

inline fn encoding_name(prefix: u8) -> const u8[:] {
    return id_multibase_core::encoding_name(prefix);
}

inline fn decode_base(encoded: const u8[:], out: u8[>..]&, info: MultibaseInfo&) -> i64 {
    info = MultibaseInfo { .. };
    if encoded.len < 2 {
        return 1;
    }
    let pref = encoded[0];
    let mark = out.len;
    let rc = id_multibase_core::decode_body(pref, encoded[1..encoded.len], out);
    if rc != 0 { return rc; }
    info = MultibaseInfo { prefix: pref, decoded_len: out.len - mark };
    return 0;
}

inline fn encode_base(prefix: u8, data: const u8[:], out: u8[>..]&) -> i64 {
    if !id_multibase_core::is_supported_prefix(prefix) { return 2; }
    if data.len == 0 { return 1; }
    out.push(prefix);
    id_multibase_core::encode_body(prefix, data, out);
    return 0;
}

inline fn is_valid(encoded: const u8[:]) -> bool {
    var tmp: u8[>..] = [];
    var info = MultibaseInfo { .. };
    return decode_base(encoded, tmp, info) == 0;
}

inline fn transcode(encoded: const u8[:], prefix: u8, out: u8[>..]&) -> i64 {
    if !id_multibase_core::is_supported_prefix(prefix) { return 2; }
    var tmp: u8[>..] = [];
    var info = MultibaseInfo { .. };
    let rc = decode_base(encoded, tmp, info);
    if rc != 0 { return rc; }
    return encode_base(prefix, tmp[..], out);
}
