import std;
import http_cache from "..";
fn main() {
    let t = http_cache::Timing { 10, 12, 15, 8, 3, 21 }; var d = http_cache::Decision { .. };
    assert(http_cache::freshness("public, max-age=10, s-maxage=8", t, true, d) == 0 && d.age == 8 && !d.fresh && d.revalidate);
    assert(http_cache::freshness("private, max-age=10", t, false, d) == 0 && d.fresh && d.lifetime == 10);
    assert(http_cache::freshness("", t, true, d) == 0 && d.lifetime == 13 && d.fresh);
    assert(http_cache::freshness("max-age=10,Max-Age=11", t, true, d) == 2 && d.lifetime == 13);
    let bad = http_cache::Timing { 0, 1, 2, 0, 9223372036854775807, 3 };
    assert(http_cache::freshness("public", bad, false, d) == 3 && d.lifetime == 13);
    assert(http_cache::freshness("no-store", t, true, d) == 0 && !d.store && !d.fresh);
    print("E2E OK");
}
