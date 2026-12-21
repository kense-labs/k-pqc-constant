namespace pqc_constant_core;

import std;

// Branchless mask: cond==1 -> 0xFF, cond==0 -> 0x00 (2 ALU ops)
inline fn mask_from_bit(cond: i64) -> u8 {
    return ((0 as u64) - ((cond & 1) as u64)) as! u8;
}

// Branchless constant-time select: mask=0xFF -> a, mask=0x00 -> b
inline fn select_u8(mask: u8, a: u8, b: u8) -> u8 {
    return b ^ ((a ^ b) & mask);
}

// Branchless constant-time byte slice equality (no early exit)
inline fn ct_eq_bytes(a: const u8[:], b: const u8[:]) -> bool {
    if a.len != b.len { return false; }
    var diff: u64 = 0;
    for i in 0..a.len {
        diff |= (a[i] ^ b[i]);
    }
    return diff == 0;
}

// Constant-time wipe of fixed 32-byte secret buffer and post-wipe zero verification
inline fn zeroize32(buf: u8[32]&) -> bool {
    for i in 0..32 {
        buf[i] = 0;
    }
    var acc: u8 = 0;
    for i in 0..32 {
        acc |= buf[i];
    }
    return acc == 0;
}
