import std;
import text_escape from "..";
fn main() {
    let src = "中é\n\"\x00\\/\t"; var a = str(""); var m: i64[>..] = [];
    assert(text_escape::escape_text(src, false, a, m) == -1 && a[..] == "中é\\n\\\"\\u0000\\\\/\\t" && m[7] == 6);
    var b = str(""); var n: i64[>..] = [];
    assert(text_escape::escape_text(a, true, b, n) == -1 && b[..] == src);
    assert(text_escape::escape_text("中\xe4\xb8", false, a, m) == 3 && m.len == a.len);
    assert(text_escape::escape_text("a\\z\xff", true, b, n) == 1 && b[..] == src && n.len == src.len);
    assert(text_escape::escape_diagnostic(text_escape::escape_text("\\ud800\\u0000", true, b, n)) != "ok");
    assert(text_escape::escape_text("", true, b, n) == -1 && b[..] == src);
    var replay = str(""); assert(text_escape::escape_text(src, false, replay, n) == -1 && replay[..] == a[..]);
    for i in 32 { var c: u8[1] = [i as u8]; var x = str(""); var y = str(""); assert(text_escape::escape_text(c[..], false, x, n) == -1 && text_escape::escape_text(x, true, y, n) == -1 && y[..] == c[..]); }
    var e4 = str(""); var m4: i64[>..] = []; assert(text_escape::escape_text("😀", false, e4, m4) == -1 && e4[..] == "😀");
    var es = str(""); var ms: i64[>..] = []; assert(text_escape::escape_text("plain ascii text without escapes 0123456789", false, es, ms) == -1 && es[..] == "plain ascii text without escapes 0123456789" && ms.len == 43);

    assert(!text_escape::needs_escape("hello world") && text_escape::needs_escape("a\"b") && text_escape::needs_escape("a\nb"));
    var ej = str(""); assert(text_escape::escape_json("a\n\"b", ej) == -1 && ej[..] == "a\\n\\\"b");
    var uj = str(""); assert(text_escape::unescape_json(ej, uj) == -1 && uj[..] == "a\n\"b");
    var qj = str(""); assert(text_escape::quote_json("a\"b", qj) == -1 && qj[..] == "\"a\\\"b\"");
    print("E2E OK");
}
