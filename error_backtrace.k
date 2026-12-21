namespace error_backtrace;
import std;
import .internal.error_backtrace_core;

struct StackTrace {
    depth:     i64     = 0,
    truncated: bool    = false,
    pcs:       u64[32] = [0; 32],
    func_ids:  i64[32] = [0; 32],
}

inline fn backtrace_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid frame or depth limit"; }
    return "stack frame capacity full";
}

inline fn push_frame(st: StackTrace&, pc: u64, func_id: i64) -> i64 {
    if pc == 0 || func_id < 0 { return 1; }
    if st.depth >= 32 {
        st.truncated = true;
        return 2;
    }
    st.pcs[(st.depth) & 31] = pc;
    st.func_ids[(st.depth) & 31] = func_id;
    st.depth += 1;
    return 0;
}

inline fn clear_stack(st: StackTrace&) {
    st.depth = 0;
    st.truncated = false;
}

inline fn pop_frame(st: StackTrace&) -> bool {
    if st.depth <= 0 { return false; }
    st.depth -= 1;
    return true;
}

inline fn contains_func(st: const StackTrace&, func_id: i64) -> bool {
    for i in st.depth {
        if st.func_ids[i] == func_id { return true; }
    }
    return false;
}

inline fn stack_hash(st: const StackTrace&) -> u64 {
    var h: u64 = 14695981039346656037;
    for i in st.depth {
        h = (h ^ st.pcs[i]) * 1099511628211;
        h = (h ^ (st.func_ids[i] as u64)) * 1099511628211;
    }
    return h;
}

inline fn capture_skip(src: StackTrace&, skip: i64, max_depth: i64, out: StackTrace&) -> i64 {
    out.depth = 0;
    out.truncated = false;
    if skip < 0 || max_depth < 1 || max_depth > 32 {
        return 1;
    }
    if skip >= src.depth {
        out.truncated = src.truncated;
        return 0;
    }
    let avail = src.depth - skip;
    let take = error_backtrace_core::min_i64(avail, max_depth);
    for i in take {
        out.pcs[i] = src.pcs[skip + i];
        out.func_ids[i] = src.func_ids[skip + i];
    }
    out.depth = take;
    out.truncated = src.truncated || (avail > max_depth);
    return 0;
}

inline fn capture_stack(src: StackTrace&, max_depth: i64, out: StackTrace&) -> i64 {
    out.depth = 0;
    out.truncated = false;
    if max_depth < 1 || max_depth > 32 {
        return 1;
    }
    let take = error_backtrace_core::min_i64(src.depth, max_depth);
    for i in take {
        out.pcs[i] = src.pcs[i];
        out.func_ids[i] = src.func_ids[i];
    }
    out.depth = take;
    out.truncated = src.truncated || (src.depth > max_depth);
    return 0;
}
