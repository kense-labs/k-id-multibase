import std;
import id_multibase from "..";

fn main() {
    var out: u8[>..] = [];
    var info = id_multibase::MultibaseInfo { .. };
    // 01: lowercase hex 'f', uppercase hex 'F', base32 'b' ("hi" = 0x68 0x69 = b32 "nbug" -> "hi" = 01101000 01101001 -> n(13)a(0)u(20)g(6))
    assert(id_multibase::decode_base("f6869", out, info) == 0 && out[..] == "hi" && info.prefix == 102);
    var out2: u8[>..] = [];
    assert(id_multibase::decode_base("F4B", out2, info) == 0 && out2[..] == "K");

    // 02: prefix-only & unknown prefix rejected
    var bad: u8[>..] = [];
    let rc_short = id_multibase::decode_base("f", bad, info);
    assert(rc_short == 1 && id_multibase::multibase_diagnostic(rc_short) == "empty multibase input or missing payload");
    let rc_unk = id_multibase::decode_base("?68", bad, info);
    assert(rc_unk == 2 && id_multibase::multibase_diagnostic(rc_unk) == "unsupported multibase prefix");

    // 03: odd hex payload rejected without mutating output
    assert(id_multibase::decode_base("f686", bad, info) == 3 && bad.len == 0);

    // 04: lowercase hex a-f, base32 'b' valid & malformed payloads, diagnostics
    var out_hex: u8[>..] = [];
    assert(id_multibase::decode_base("f6a6b", out_hex, info) == 0 && out_hex[..] == "jk");
    assert(id_multibase::decode_base("fzz", bad, info) == 3);
    assert(id_multibase::decode_base("FZZ", bad, info) == 3);
    var out_b32: u8[>..] = [];
    assert(id_multibase::decode_base("bnbswy3dp", out_b32, info) == 0 && out_b32[..] == "hello" && info.prefix == 98);
    let rc_b32 = id_multibase::decode_base("b11", bad, info);
    assert(rc_b32 == 3 && id_multibase::multibase_diagnostic(rc_b32) == "malformed multibase payload");
    assert(id_multibase::multibase_diagnostic(0) == "ok");
    print("E2E OK");
}
