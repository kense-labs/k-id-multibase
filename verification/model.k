import std;
import id_multibase from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var k: i64 = 0;
    for i in 0..16 {
        var inp: const u8[:] = "f00";
        var want = true;
        var exp_len: i64 = 1;
        if i == 0 { inp = "f00"; exp_len = 1; }
        else if i == 1 { inp = "f6162"; exp_len = 2; }
        else if i == 2 { inp = "fdeed"; exp_len = 2; }
        else if i == 3 { inp = "F00"; exp_len = 1; }
        else if i == 4 { inp = "F4142"; exp_len = 2; }
        else if i == 5 { inp = "FDEAF"; exp_len = 2; }
        else if i == 6 { inp = "bmzxw6"; exp_len = 3; }
        else if i == 7 { inp = "bmy"; exp_len = 1; }
        else if i == 8 { inp = ""; want = false; }
        else if i == 9 { inp = "f"; want = false; }
        else if i == 10 { inp = "F"; want = false; }
        else if i == 11 { inp = "f0"; want = false; }
        else if i == 12 { inp = "fAA"; want = false; }
        else if i == 13 { inp = "Faa"; want = false; }
        else if i == 14 { inp = "x00"; want = false; }
        else { inp = "b189"; want = false; }

        var out: u8[>..] = [];
        var info = id_multibase::MultibaseInfo { .. };
        let rc = id_multibase::decode_base(inp, out, info);
        var ok = true;
        if want {
            if rc != 0 || info.decoded_len != exp_len || out.len != exp_len { ok = false; }
        } else {
            if rc == 0 || out.len != 0 || info.decoded_len != 0 { ok = false; }
        }
        law(k, want, rc == 0, ok);
        k += 1;
    }

    let prefixes: u8[7] = [102, 70, 98, 66, 122, 109, 117];
    let yes_vectors = ["f796573206d616e692021", "F796573206D616E692021", "bpfsxgidnmfxgsibb", "BPFSXGIDNMFXGSIBB", "z7paNL19xttacUY", "meWVzIG1hbmkgIQ", "ueWVzIG1hbmkgIQ"];
    let lens: i64[12] = [0, 1, 2, 3, 4, 5, 7, 8, 13, 32, 33, 64];
    var data: u8[>..] = [];
    var enc: u8[>..] = [];
    var dec: u8[>..] = [];
    var alt: u8[>..] = [];
    for p in 7 {
        let pref = prefixes[p];
        enc.clear();
        let rc0 = id_multibase::encode_base(pref, "yes mani !", enc);
        law(k, true, rc0 == 0, enc[..] == yes_vectors[p] && id_multibase::is_valid(enc) && id_multibase::is_supported_prefix(pref) && id_multibase::encoding_name(pref) != "unknown");
        k += 1;
        for li in 12 {
            let n = lens[li];
            data.clear();
            for i in n { data.push(if i < li % 3 { 0 } else { ((i * 53 + li * 7 + 11) & 255) as! u8 }); }
            enc.clear();
            dec.clear();
            alt.clear();
            let rc = id_multibase::encode_base(pref, data, enc);
            let want = n > 0;
            var ok = rc == 1 && enc.len == 0;
            if want {
                var info = id_multibase::MultibaseInfo { .. };
                let drc = id_multibase::decode_base(enc, dec, info);
                let next = prefixes[(p + 1) % 7];
                let trc = id_multibase::transcode(enc, next, alt);
                ok = drc == 0 && dec[..] == data[..] && info.prefix == pref && info.decoded_len == n &&
                     trc == 0 && alt[0] == next && id_multibase::is_valid(alt);
            }
            law(k, want, rc == 0, ok);
            k += 1;
        }
    }

    let strict_inputs = ["bm", "bmzx", "bmz", "BMY", "Bmy", "z1", "z11", "z0", "zl", "mAA", "mAAA", "mA", "m+/", "m-w", "u-w", "mAB", "mAAB", "q00"];
    let strict_lens: i64[18] = [-1, -1, -1, 1, -1, 1, 2, -1, -1, 1, 2, -1, -1, -1, 1, -1, -1, -1];
    for t in 18 {
        let exp_len = strict_lens[t];
        let want = exp_len >= 0;
        dec.clear();
        var info = id_multibase::MultibaseInfo { .. };
        let rc = id_multibase::decode_base(strict_inputs[t], dec, info);
        var ok = rc != 0 && dec.len == 0 && info.decoded_len == 0 && !id_multibase::is_valid(strict_inputs[t]);
        if want { ok = rc == 0 && dec.len == exp_len && info.decoded_len == exp_len && id_multibase::is_valid(strict_inputs[t]); }
        law(k, want, rc == 0, ok);
        k += 1;
    }

    alt.clear();
    let rc_t = id_multibase::transcode("f6869", 113, alt);
    let rc_e = id_multibase::encode_base(113, "hi", alt);
    law(k, false, rc_t == 0 || rc_e == 0, rc_t == 2 && rc_e == 2 && alt.len == 0 && !id_multibase::is_supported_prefix(113) && id_multibase::encoding_name(113) == "unknown");
}
