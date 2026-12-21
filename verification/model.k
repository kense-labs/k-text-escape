import std;
import text_escape from "..";
fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    let fragments = ["\\n", "\\u4e2D", "\\ud800\\udc00", "\\uDBFF\\uDFFF", "\\/", "\\u0000", "\\udc00", "\\ud800", "\\u12", "\\", "\\X", "\"", "\x01", "\xf0\x80"];
    let values = ["\n", "中", "\xf0\x90\x80\x80", "\xf4\x8f\xbf\xbf", "/", "\x00"];
    var k = 0; for a in 6 { for b in fragments.len { for p in 3 {
        let prefix = "xy"[0..p]; let s = str(prefix, fragments[a], fragments[b]); var out = str("!"); var map: i64[>..] = [];
        let rc = text_escape::escape_text(s, true, out, map); let want = b < 6; let second = p + fragments[a].len;
        var ok = rc == second && out[..] == "!" && map.len == 0;
        if want { let expected = str("!", prefix, values[a], values[b]); ok = out[..] == expected[..] && map.len + 1 == expected.len;
            for j in map.len { let origin = if j < p { j } else { if j < p + values[a].len { p } else { second } }; if map[j] != origin { ok = false; } } }
        law(k, want, rc == -1, ok); k += 1;
    } } }
    var qj = str("");
    let qrc = text_escape::quote_json("a\"b", qj);
    law(k, true, qrc == -1, qj[..] == "\"a\\\"b\"" && text_escape::needs_escape("a\"b") && !text_escape::needs_escape("abc"));
}
