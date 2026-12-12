import std;
import http_cache from "..";
fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    let directives = ["max-age=6", "max-age=6,s-maxage=3", "private,max-age=6", "no-store", "no-cache,max-age=6", "max-age=-1", "max-age=8,max-age=2"];
    var n = 0;
    for i in 7 { for shared in 2 { for elapsed in 8 { for age in 4 {
        let t = http_cache::Timing { 9, 10, 10 + elapsed, 8, age, -1 };
        var d = http_cache::Decision { age: 77, .. }; let rc = http_cache::freshness(directives[i], t, shared == 1, d);
        let store = i != 3 && !(shared == 1 && i == 2);
        let ttl = if i == 1 && shared == 1 { 3 } else { if i == 3 { 0 } else { 6 } };
        let now_age = elapsed + (if age <= 1 { 2 } else { age + 1 });
        let valid = i < 5; let fresh = store && i != 4 && now_age < ttl;
        let post = if valid { d.age == now_age && d.lifetime == ttl && d.store == store && d.fresh == fresh && d.revalidate == (i == 4 || (i == 1 && shared == 1 && !fresh)) } else { d.age == 77 };
        law(n, valid, rc == 0, post); n += 1;
    } } } }
}
