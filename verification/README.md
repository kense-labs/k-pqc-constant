# 有限域契约验证

- 实现提交 `7c65e6bf925a17fc9d879cc71da07d576334708d`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为恒定时间密码原语：无分支恒定时间字节比较 ct_eq、掩码条件选择 ct_select (FO 隐式拒绝密钥选择器)、恒定时间交换 ct_cswap 及安全清零 secure_zero。
- [独立判据及枚举](model.k) 生成 48 个观察值，期望为真的有 24 个，为假的有 24 个。
- 输入边界为选择标志 cond (0/1/2=非法) x 长度 (0/8/16/32) x 字节相等与否 (0..1) x 清零后检验 (0..1) 共 48 组状态。
- 契约文件 SHA-256 为 `5bd4d4f4a4d81725936082e42315970a7387a48f920d072bacdc2beced3b57f2`。

## 结果

```text
states: 95 generated, 48 distinct, 0 left on queue, depth 2
actions (times enabled): Done=47 Evaluate=47
VERDICT: PASS
states: 97 generated, 49 distinct, 0 left on queue, depth 2
actions (times enabled): Done=48 Evaluate=48
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `        out[i] = pqc_constant_core::select_u8(mask, a[i], b[i]);` 改为 `        out[i] = pqc_constant_core::select_u8(mask, b[i], a[i]);` 后，第 4 号观察值出现反例。预期 1，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
