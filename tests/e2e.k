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

    // 05: encoders match the multibase spec vectors for every supported base
    var enc: u8[>..] = [];
    assert(id_multibase::encode_base(102, "yes mani !", enc) == 0 && enc[..] == "f796573206d616e692021");
    enc.clear(); assert(id_multibase::encode_base(70, "yes mani !", enc) == 0 && enc[..] == "F796573206D616E692021");
    enc.clear(); assert(id_multibase::encode_base(98, "yes mani !", enc) == 0 && enc[..] == "bpfsxgidnmfxgsibb");
    enc.clear(); assert(id_multibase::encode_base(66, "yes mani !", enc) == 0 && enc[..] == "BPFSXGIDNMFXGSIBB");
    enc.clear(); assert(id_multibase::encode_base(122, "yes mani !", enc) == 0 && enc[..] == "z7paNL19xttacUY");
    enc.clear(); assert(id_multibase::encode_base(109, "yes mani !", enc) == 0 && enc[..] == "meWVzIG1hbmkgIQ");
    enc.clear(); assert(id_multibase::encode_base(117, "yes mani !", enc) == 0 && enc[..] == "ueWVzIG1hbmkgIQ");
    enc.clear(); assert(id_multibase::encode_base(122, "\x00\x00yes mani !", enc) == 0 && enc[..] == "z117paNL19xttacUY");
    enc.clear(); assert(id_multibase::encode_base(109, "\xfb\xff\xfe", enc) == 0 && enc[..] == "m+//+");
    enc.clear(); assert(id_multibase::encode_base(117, "\xfb\xff\xfe", enc) == 0 && enc[..] == "u-__-");
    enc.clear(); assert(id_multibase::encode_base(122, "\x00", enc) == 0 && enc[..] == "z1");
    enc.clear(); assert(id_multibase::encode_base(113, "hi", enc) == 2 && id_multibase::encode_base(102, "", enc) == 1 && enc.len == 0);

    // 06: new decoders, strict tails, transcoding, and prefix metadata
    var d: u8[>..] = [];
    assert(id_multibase::decode_base("z117paNL19xttacUY", d, info) == 0 && d[..] == "\x00\x00yes mani !" && info.prefix == 122);
    d.clear(); assert(id_multibase::decode_base("u-__-", d, info) == 0 && d[..] == "\xfb\xff\xfe" && info.decoded_len == 3);
    d.clear(); assert(id_multibase::decode_base("BPFSXGIDNMFXGSIBB", d, info) == 0 && d[..] == "yes mani !");
    d.clear(); assert(id_multibase::decode_base("bmz", d, info) == 3 && id_multibase::decode_base("bmzx", d, info) == 3 && d.len == 0);
    assert(id_multibase::decode_base("z0", d, info) == 3 && id_multibase::decode_base("mAB", d, info) == 3 && id_multibase::decode_base("m-w", d, info) == 3);
    assert(id_multibase::is_valid("mAAA") && !id_multibase::is_valid("mA") && !id_multibase::is_valid("q00"));
    var t: u8[>..] = [];
    assert(id_multibase::transcode("f796573206d616e692021", 122, t) == 0 && t[..] == "z7paNL19xttacUY");
    t.clear(); assert(id_multibase::transcode("z7paNL19xttacUY", 117, t) == 0 && t[..] == "ueWVzIG1hbmkgIQ");
    t.clear(); assert(id_multibase::transcode("f6869", 113, t) == 2 && id_multibase::transcode("fzz", 98, t) == 3 && t.len == 0);
    assert(id_multibase::is_supported_prefix(117) && !id_multibase::is_supported_prefix(77));
    assert(id_multibase::encoding_name(122) == "base58btc" && id_multibase::encoding_name(70) == "base16upper" && id_multibase::encoding_name(0) == "unknown");
    print("E2E OK");
}
