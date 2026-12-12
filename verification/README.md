# 有限域契约验证

- 实现提交 `6dba647117680bb32b648cd662dbdffbb63e4c2b`，工具 `k v0.4.1-65-gaa152f5 (runtime ad0b647c1a57)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为JSON 字符串内容双向转义，调用者传入不含外围引号的内容。每个输出字节标记原文字节来源，转义序列映射到反斜杠。失败返回第一个错误起点且不追加。未检查完整 JSON 文档。
- [独立判据及枚举](model.k) 生成 252 个观察值，期望为真的有 108 个，为假的有 144 个。
- 输入边界为6 个正确片段、14 种后续片段与 3 个前缀长度，核对还原值、逐字节位置、代理对边界、非法输入和状态保留。端到端增加全部 C0 控制字符往返、空串、组合音标和截断。
- 契约文件 SHA-256 为 `3c1016ce924eb221ad9ca6328ac175e2febc0e2cac2e9e864ecec7faad360b92`。

## 结果

```text
states: 503 generated, 252 distinct, 0 left on queue, depth 2
actions (times enabled): Done=251 Evaluate=251
VERDICT: PASS
states: 505 generated, 253 distinct, 0 left on queue, depth 2
actions (times enabled): Done=252 Evaluate=252
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `lo < 56320` 改为 `lo <= 56320` 后，第 6 号观察值出现反例。预期 1，实际 0，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
