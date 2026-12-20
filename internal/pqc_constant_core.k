namespace pqc_constant_core;

import std;

// Branchless mask: cond==1 -> 0xFF, cond==0 -> 0x00 (pure bitwise arithmetic)
fn mask_from_bit(cond: i64) -> u8 {
    let bit = (cond & 1) as u64;
    let m: u64 = (bit << 7) | (bit << 6) | (bit << 5) | (bit << 4) | (bit << 3) | (bit << 2) | (bit << 1) | bit;
    return m as! u8;
}

// Branchless constant-time select: mask=0xFF -> a, mask=0x00 -> b
fn select_u8(mask: u8, a: u8, b: u8) -> u8 {
    return (a & mask) | (b & (~mask));
}

// Branchless constant-time byte slice equality (no early exit)
fn ct_eq_bytes(a: const u8[:], b: const u8[:]) -> bool {
    if a.len != b.len { return false; }
    var diff: u64 = 0;
    for i in 0..a.len {
        diff |= (a[i] ^ b[i]) as u64;
    }
    diff |= diff >> 4;
    diff |= diff >> 2;
    diff |= diff >> 1;
    return ((diff & 1) ^ 1) == 1;
}

// Constant-time wipe of fixed 32-byte secret buffer and post-wipe zero verification
fn zeroize32(buf: u8[32]&) -> bool {
    for i in 0..32 {
        buf[i] = 0;
    }
    var acc: u8 = 0;
    for i in 0..32 {
        acc |= buf[i];
    }
    return acc == 0;
}
