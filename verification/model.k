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
    var src = error_backtrace::StackTrace { .. };
    for i in 4 { let _ = error_backtrace::push_frame(src, ((i + 1) * 16) as u64, i + 100); }
    var sk = error_backtrace::StackTrace { .. };
    let rc_sk = error_backtrace::capture_skip(src, 1, 2, sk);
    let h1 = error_backtrace::stack_hash(src);
    let h2 = error_backtrace::stack_hash(sk);
    let has = error_backtrace::contains_func(sk, 101) && !error_backtrace::contains_func(sk, 100);
    let popped = error_backtrace::pop_frame(sk);
    error_backtrace::clear_stack(sk);
    law(k, true, rc_sk == 0, has && h1 != h2 && popped && sk.depth == 0);
}
