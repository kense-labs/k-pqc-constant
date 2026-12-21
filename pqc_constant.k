namespace pqc_constant;

import std;
import .internal.pqc_constant_core;

struct CtSelectResult {
    ok:           bool   = false,
    rc:           i64    = 0,
    len:          i64    = 0,
    equal_inputs: bool   = false,
    out:          u8[32] = [0; 32],
}

fn constant_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid constant-time selector flag (must be 0 or 1)"; }
    if rc == 2 { return "input buffer lengths mismatched or outside 1..32 bytes"; }
    return "unknown constant-time error";
}

inline fn ct_eq(a: const u8[:], b: const u8[:]) -> bool {
    return pqc_constant_core::ct_eq_bytes(a, b);
}

inline fn secure_zero(buf: u8[32]&) -> bool {
    return pqc_constant_core::zeroize32(buf);
}

// Constant-time Fujisaki-Okamoto key selector: cond=1 selects a (real secret), cond=0 selects b (rejection key)
inline fn ct_select(cond: i64, a: const u8[:], b: const u8[:]) -> CtSelectResult {
    if cond != 0 && cond != 1 {
        return CtSelectResult { ok: false, rc: 1, .. };
    }
    if a.len != b.len || a.len <= 0 || a.len > 32 {
        return CtSelectResult { ok: false, rc: 2, .. };
    }
    let mask = pqc_constant_core::mask_from_bit(cond);
    var out:  u8[32] = [0; 32];
    var diff: u64    = 0;
    for i in 0..a.len {
        out[i] = pqc_constant_core::select_u8(mask, a[i], b[i]);
        diff |= (a[i] ^ b[i]);
    }
    return CtSelectResult { ok: true, rc: 0, len: a.len, equal_inputs: diff == 0, out: out };
}
