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
}
