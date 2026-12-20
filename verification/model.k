import std;
import error_backtrace from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var k: i64 = 0;
    for src_d in 0..5 {
        for lim in -1..6 {
            var src = error_backtrace::StackTrace { .. };
            for i in src_d {
                let _ = error_backtrace::push_frame(src, ((i + 1) * 16) as u64, i + 100);
            }
            let want = lim >= 1 && lim <= 32;
            var out = error_backtrace::StackTrace { .. };
            let rc = error_backtrace::capture_stack(src, lim, out);
            var ok = true;
            if want {
                let exp_d = if src_d < lim { src_d } else { lim };
                if rc != 0 || out.depth != exp_d || out.truncated != (src_d > lim) { ok = false; }
                for j in exp_d {
                    if out.func_ids[j] != j + 100 { ok = false; }
                }
            } else {
                if rc == 0 || out.depth != 0 { ok = false; }
            }
            law(k, want, rc == 0, ok);
            k += 1;
        }
    }
}
