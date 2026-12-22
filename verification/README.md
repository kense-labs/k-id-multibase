# 有限域契约验证

- 实现提交 `bf6015f70ebb1540359e62cf5d56887b086b76c4`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为Multibase 多基数自描述解码器，支持 f(小写 hex)、F(大写 hex) 与 b(小写 base32) 前缀校验与字节解码。
- [独立判据及枚举](model.k) 生成 126 个观察值，期望为真的有 98 个，为假的有 28 个。
- 输入边界为枚举合法 f/F/b 编码串及空载荷、未知前缀、奇数 hex、非法大小写混用样本，校验解码可逆性与拒绝规则。
- 契约文件 SHA-256 为 `52e4318dd952b50b08546128a1c3aba7e6e6fda8ab747aff8fe028a9cb527dc4`。

## 结果

```text
states: 251 generated, 126 distinct, 0 left on queue, depth 2
actions (times enabled): Done=125 Evaluate=125
VERDICT: PASS
states: 253 generated, 127 distinct, 0 left on queue, depth 2
actions (times enabled): Done=126 Evaluate=126
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `let pref = encoded[0];` 改为 `let pref = if encoded[0] == 102 { 103 as u8 } else { encoded[0] };` 后，第 0 号观察值出现反例。预期 1，实际 0，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
