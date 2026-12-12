namespace text_escape;
import std;
import .internal.text_utf8;
fn escape_diagnostic(rc: i64) -> const u8[:] { return if rc < 0 { "ok" } else { "invalid UTF-8 or JSON escape" }; }
fn unit(s: const u8[:], i: i64) -> i64 {
    if i + 6 > s.len || s[i] != 92 || s[i + 1] != 117 { return -1; }
    var n = 0; for j in 4 { let c: i64 = s[i + j + 2]; n *= 16;
        if c >= 48 && c <= 57 { n += c - 48; } else if c >= 65 && c <= 70 { n += c - 55; } else if c >= 97 && c <= 102 { n += c - 87; } else { return -1; } }
    return n;
}
// JSON string contents without the surrounding quotes. One source offset per output byte.
fn escape_text(src: const u8[:], decode: bool, out: u8[>..]&, origins: i64[>..]&) -> i64 {
    var d = text_utf8::Decoder { .. }; var stop = src.len;
    if !text_utf8::feed(d, src) || !text_utf8::finish(d) { stop = text_utf8::offset(d); }
    let raw = "\"\\\x08\x0c\n\r\t/"; let codes = "\"\\bfnrt/"; let hex = "0123456789abcdef";
    var bytes = str(""); var map: i64[>..] = []; var pos = 0;
    while pos < stop {
        let start = pos; let c = src[pos]; pos += 1;
        if decode {
            if c == 34 || c < 32 { return start; }
            if c != 92 { bytes.push(c); } else {
                if pos >= stop { return start; }
                if src[pos] == 117 {
                    var cp = unit(src, start); if cp < 0 { return start; } pos += 5;
                    if cp >= 55296 && cp <= 56319 {
                        let lo = unit(src, pos); if lo < 56320 || lo > 57343 { return start; }
                        cp = 65536 + (cp - 55296) * 1024 + lo - 56320; pos += 6;
                    } else if cp >= 56320 && cp <= 57343 { return start; }
                    push_utf8(bytes, cp);
                } else {
                    var found = false; for i in codes.len { if codes[i] == src[pos] { bytes.push(raw[i]); found = true; break; } }
                    if !found { return start; } pos += 1;
                }
            }
        } else {
            var found = false; for i in 7 { if c == raw[i] { bytes.push(92); bytes.push(codes[i]); found = true; break; } }
            if !found { if c < 32 { bytes.append("\\u00"); bytes.push(hex[c / 16]); bytes.push(hex[c % 16]); } else { bytes.push(c); } }
        }
        while map.len < bytes.len { map.push(start); }
    }
    if stop < src.len { return stop; }
    out.append(bytes); origins.append(map); return -1;
}
