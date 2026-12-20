import std;
import error_backtrace from "..";

fn main() {
    var st = error_backtrace::StackTrace { .. };
    assert(error_backtrace::push_frame(st, 0x1000, 10) == 0);
    assert(error_backtrace::push_frame(st, 0x2000, 20) == 0);
    assert(error_backtrace::push_frame(st, 0x3000, 30) == 0);
    // 01: capture with truncation
    var cap = error_backtrace::StackTrace { .. };
    assert(error_backtrace::capture_stack(st, 2, cap) == 0);
    assert(cap.depth == 2 && cap.truncated && cap.pcs[0] == 0x1000 && cap.func_ids[1] == 20);

    // 02: invalid max_depth diagnostic
    let rc_bad = error_backtrace::capture_stack(st, 0, cap);
    assert(rc_bad == 1 && error_backtrace::backtrace_diagnostic(rc_bad) == "invalid frame or depth limit");

    // 03: full capture without truncation
    assert(error_backtrace::capture_stack(st, 8, cap) == 0 && cap.depth == 3 && !cap.truncated);

    // 04: fill stack capacity & truncation diagnostic
    var full = error_backtrace::StackTrace { .. };
    for i in 32 {
        assert(error_backtrace::push_frame(full, (0x1000 + i) as u64, i) == 0);
    }
    let rc_full = error_backtrace::push_frame(full, 0x9999, 32);
    assert(rc_full == 2 && full.truncated);
    assert(error_backtrace::backtrace_diagnostic(rc_full) == "stack frame capacity full");
    assert(error_backtrace::backtrace_diagnostic(0) == "ok");
    print("E2E OK");
}
