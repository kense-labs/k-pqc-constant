import std;
import pqc_constant from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    let lens: i64[4] = [0, 8, 16, 32];
    var idx: i64 = 0;
    for cond in 0..3 {
        for li in 0..4 {
            let n = lens[li];
            for eq_flag in 0..2 {
                for zero_check in 0..2 {
                    var a: u8[32] = [0x2A; 32];
                    var b: u8[32] = if eq_flag == 1 { [0x2A; 32] } else { [0xD5; 32] };
                    let res = pqc_constant::ct_select(cond, a[..n], b[..n]);
                    let exp = (cond == 0 || cond == 1) && n >= 1 && n <= 32;
                    var post = true;
                    if exp {
                        let want: u8 = if cond == 1 { 0x2A } else if eq_flag == 1 { 0x2A } else { 0xD5 };
                        post = res.rc == 0 && res.len == n && res.equal_inputs == (eq_flag == 1) && res.out[0] == want && res.out[n - 1] == want;
                        if zero_check == 1 {
                            var tmp = res.out;
                            if !pqc_constant::secure_zero(tmp) || tmp[0] != 0 { post = false; }
                        }
                    } else if cond != 0 && cond != 1 {
                        post = res.rc == 1;
                    } else {
                        post = res.rc == 2;
                    }
                    law(idx, exp, res.ok, post);
                    idx += 1;
                }
            }
        }
    }
}
