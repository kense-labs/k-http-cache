namespace http_cache;
import std;
struct Timing { request: i64, response: i64, now: i64, date: i64 = -1, age: i64 = 0, expires: i64 = -1 }
struct Decision { age: i64 = 0, lifetime: i64 = 0, store: bool = false, fresh: bool = false, revalidate: bool = false }
fn cache_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; } if rc == 1 { return "invalid timestamps"; } if rc == 2 { return "invalid cache directive"; } return "age overflow";
}
fn seconds(s: const u8[:]) -> i64 {
    if s.len == 0 { return -1; }
    var n = 0; for c in s { if c < 48 || c > 57 { return -1; } let d = (c as i64) - 48; if n > (9223372036854775807 - d) / 10 { return -1; } n = n * 10 + d; } return n;
}
// Times are nonnegative whole seconds on a common clock. -1 marks an absent Date or Expires.
fn freshness(cc: const u8[:], t: const Timing&, shared: bool, out: Decision&) -> i64 {
    if t.request < 0 || t.response < t.request || t.now < t.response || t.age < 0 || t.date < -1 || t.expires < -1 { return 1; }
    if cc.len > 8192 { return 2; } for c in cc { if (c < 32 && c != 9) || c == 127 || c == 34 { return 2; } }
    var max_age: i64 = -1; var shared_age: i64 = -1; var store = true; var check = false; var must = false;
    for piece in split(cc, 44) {
        let directive = trim(piece); if directive.len == 0 { continue; }
        let key, arg, has = split_once(directive, 61); var name = str("");
        if key.len == 0 { return 2; }
        for c in key { if !ascii::is_alnum(c) && c != 45 && c != 95 { return 2; } name.push(if c >= 65 && c <= 90 { c + 32 } else { c }); }
        if name[..] == "max-age" || name[..] == "s-maxage" {
            let value = seconds(arg); if !has || value < 0 { return 2; }
            if name[..] == "max-age" { if max_age >= 0 { return 2; } max_age = value; }
            else { if shared_age >= 0 { return 2; } shared_age = value; }
        } else if name[..] == "no-store" || name[..] == "private" || name[..] == "no-cache" || name[..] == "must-revalidate" || name[..] == "proxy-revalidate" {
            if has { return 2; }
            if name[..] == "no-store" || (shared && name[..] == "private") { store = false; }
            if name[..] == "no-cache" { check = true; }
            if name[..] == "must-revalidate" || (shared && name[..] == "proxy-revalidate") { must = true; }
        }
    }
    let date = if t.date < 0 { t.response } else { t.date };
    let apparent = if t.response > date { t.response - date } else { 0 };
    let delay = t.response - t.request; let resident = t.now - t.response;
    if t.age > 9223372036854775807 - delay { return 3; }
    let corrected = t.age + delay; let initial = if apparent > corrected { apparent } else { corrected };
    if initial > 9223372036854775807 - resident { return 3; }
    let age = initial + resident;
    var lifetime = if t.expires > date { t.expires - date } else { 0 };
    if max_age >= 0 { lifetime = max_age; } if shared && shared_age >= 0 { lifetime = shared_age; must = true; }
    let fresh = store && !check && age < lifetime;
    out = Decision { age, lifetime, store, fresh, store && (check || (!fresh && must)) }; return 0;
}
