namespace text_escape;
import std;
import .internal.text_utf8;
const HEX: u8[16] = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9', 'a', 'b', 'c', 'd', 'e', 'f'];
const ESC_CODE: u8[128] = [
    1, 1, 1, 1, 1, 1, 1, 1, 'b', 't', 'n', 1, 'f', 'r', 1, 1,
    1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1,
    0, 0, '"', 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
    0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
    0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
    0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, '\\', 0, 0, 0,
    0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
    0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
];
const UNESC_MAP: u8[128] = [
    255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255,
    255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255,
    255, 255, 34, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 47,
    255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255,
    255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255,
    255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 92, 255, 255, 255,
    255, 255, 8, 255, 255, 255, 12, 255, 255, 255, 255, 255, 255, 255, 10, 255,
    255, 255, 13, 255, 9, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255,
];
simd fn safe_ascii_all(s: const u8[:]) -> bool {
    var bad: u8 = 0;
    for i in s.len {
        let c = s[i];
        bad |= if c < 32 || c >= 128 || c == 34 || c == 92 { 1 } else { 0 };
    }
    return bad == 0;
}
inline fn escape_diagnostic(rc: i64) -> const u8[:] { return if rc < 0 { "ok" } else { "invalid UTF-8 or JSON escape" }; }
inline fn unit(s: const u8[:], i: i64) -> i64 {
    let end = i + 6;
    if i < 0 || i > end || end > s.len { return -1; }
    let v = s[i..end];
    if v[0] != 92 || v[1] != 117 { return -1; }
    var n = 0;
    for j in 4 {
        let c: i64 = v[j + 2]; n <<= 4;
        if c >= 48 && c <= 57 { n += c - 48; }
        else if c >= 65 && c <= 70 { n += c - 55; }
        else if c >= 97 && c <= 102 { n += c - 87; }
        else { return -1; }
    }
    return n;
}
// JSON string contents without the surrounding quotes. One source offset per output byte.
inline fn escape_text(src: const u8[:], decode: bool, out: u8[>..]&, origins: i64[>..]&) -> i64 {
    if src.len >= 16 && safe_ascii_all(src) {
        out.append(src);
        let ob = origins.len; origins.resize(ob + src.len, 0);
        if ob >= 0 && ob <= origins.len { let m = origins[ob..]; for i in m.len { m[i] = i; } }
        return -1;
    }
    var d = text_utf8::Decoder { .. }; var stop = src.len;
    if !text_utf8::feed(d, src) || !text_utf8::finish(d) { stop = text_utf8::offset(d); }
    let lim = if stop < 0 { 0 } else if stop > src.len { src.len } else { stop };
    let view = src[0..lim];
    var bytes = str(""); var map: i64[>..] = []; var pos = 0;
    while pos < view.len {
        let start = pos; let c = view[pos]; pos += 1;
        if decode {
            if c == 34 || c < 32 { return start; }
            if c != 92 { bytes.push(c); map.push(start); } else {
                if pos >= view.len { return start; }
                let nxt = view[pos];
                if nxt == 117 {
                    var cp = unit(view, start); if cp < 0 { return start; } pos += 5;
                    if cp >= 55296 && cp <= 56319 {
                        let lo = unit(view, pos); if lo < 56320 || lo > 57343 { return start; }
                        cp = 65536 + ((cp - 55296) << 10) + lo - 56320; pos += 6;
                    } else if cp >= 56320 && cp <= 57343 { return start; }
                    let before = bytes.len;
                    push_utf8(bytes, cp);
                    while map.len < bytes.len { map.push(start); }
                } else {
                    let mapped = if nxt < 128 { UNESC_MAP[(nxt as i64) & 127] } else { 255 };
                    if mapped == 255 { return start; }
                    bytes.push(mapped); map.push(start); pos += 1;
                }
            }
        } else {
            let esc = if c < 128 { ESC_CODE[(c as i64) & 127] } else { 0 };
            if esc == 0 {
                bytes.push(c); map.push(start);
            } else if esc == 1 {
                bytes.append("\\u00"); bytes.push(HEX[((c as i64) >> 4) & 15]); bytes.push(HEX[(c as i64) & 15]);
                for k in 6 { map.push(start); }
            } else {
                bytes.push(92); bytes.push(esc); map.push(start); map.push(start);
            }
        }
    }
    if lim < src.len { return lim; }
    out.append(bytes); origins.append(map); return -1;
}
