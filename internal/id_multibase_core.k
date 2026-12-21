namespace id_multibase_core;
import std;

inline fn hex_val_lower(b: u8) -> i64 {
    if b >= 48 && b <= 57 { return (b - 48) as i64; }
    if b >= 97 && b <= 102 { return (b - 87) as i64; }
    return -1;
}

inline fn hex_val_upper(b: u8) -> i64 {
    if b >= 48 && b <= 57 { return (b - 48) as i64; }
    if b >= 65 && b <= 70 { return (b - 55) as i64; }
    return -1;
}

inline fn b32_val_lower(b: u8) -> i64 {
    if b >= 97 && b <= 122 { return (b - 97) as i64; }
    if b >= 50 && b <= 55 { return (b - 24) as i64; }
    return -1;
}

inline fn decode_hex_strict(body: const u8[:], upper: bool, out: u8[>..]&) -> bool {
    if body.len == 0 || (body.len & 1) != 0 { return false; }
    var i: i64 = 0;
    while i < body.len {
        let hi = if upper { hex_val_upper(body[i]) } else { hex_val_lower(body[i]) };
        let lo = if upper { hex_val_upper(body[i + 1]) } else { hex_val_lower(body[i + 1]) };
        if hi < 0 || lo < 0 { return false; }
        out.push(((hi << 4) | lo) as u8);
        i += 2;
    }
    return true;
}

inline fn decode_b32_lower(body: const u8[:], out: u8[>..]&) -> bool {
    if body.len == 0 { return false; }
    var acc:  i64 = 0;
    var bits: i64 = 0;
    for i in body.len {
        let v = b32_val_lower(body[i]);
        if v < 0 { return false; }
        acc = (acc << 5) | v;
        bits += 5;
        if bits >= 8 {
            bits -= 8;
            out.push(((acc >> bits) & 255) as u8);
        }
    }
    return true;
}
