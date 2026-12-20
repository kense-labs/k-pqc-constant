# k-pqc-constant

K2019 · 恒定时间与内存清零 · **v0.1.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

恒定时间密码原语：无分支恒定时间字节比较 ct_eq、掩码条件选择 ct_select (FO 隐式拒绝密钥选择器)、恒定时间交换 ct_cswap 及安全清零 secure_zero。

## 架构与安装

根门面 [`pqc_constant.k`](pqc_constant.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import pqc_constant;`：

```sh
k add kense-labs/k-pqc-constant --version "^0.1.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](pqc_constant.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：选择标志 cond (0/1/2=非法) x 长度 (0/8/16/32) x 字节相等与否 (0..1) x 清零后检验 (0..1) 共 48 组状态。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
