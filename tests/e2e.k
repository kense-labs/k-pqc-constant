import std;
import pqc_constant from "..";

fn main() {
    // 01. Constant-time FO selection & equality
    let real_k: u8[16] = [0x11; 16];
    let rej_k:  u8[16] = [0x99; 16];
    let s1 = pqc_constant::ct_select(1, real_k[..], rej_k[..]);
    assert(s1.ok && s1.rc == 0 && !s1.equal_inputs && s1.out[0] == 0x11 && s1.out[15] == 0x11);
    let s0 = pqc_constant::ct_select(0, real_k[..], rej_k[..]);
    assert(s0.ok && s0.out[0] == 0x99 && s0.out[15] == 0x99);
    assert(pqc_constant::ct_eq(s1.out[..16], real_k[..]));
    assert(!pqc_constant::ct_eq(s1.out[..16], rej_k[..]));

    // 02. Secure zeroization & error diagnostics
    var secret: u8[32] = [0xAB; 32];
    assert(pqc_constant::secure_zero(secret));
    assert(secret[0] == 0 && secret[31] == 0);

    let bad_c = pqc_constant::ct_select(2, real_k[..], rej_k[..]);
    assert(!bad_c.ok && bad_c.rc == 1);
    assert(pqc_constant::constant_diagnostic(bad_c.rc) == "invalid constant-time selector flag (must be 0 or 1)");

    let bad_l = pqc_constant::ct_select(1, real_k[..8], rej_k[..16]);
    assert(!bad_l.ok && bad_l.rc == 2);

    // 03. Equal buffers report equal_inputs == true
    let same = pqc_constant::ct_select(1, real_k[..], real_k[..]);
    assert(same.ok && same.equal_inputs && same.out[0] == 0x11);
    assert(pqc_constant::constant_diagnostic(2) == "input buffer lengths mismatched or outside 1..32 bytes");
    assert(pqc_constant::constant_diagnostic(99) == "unknown constant-time error");
    print("E2E OK");
}
