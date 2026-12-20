# 有限域契约验证

- 实现提交 `3e81fd48633c23bdc2cf787ea33707aeeba2dd95`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为纯 K MPEG-1 Layer III (MP3) 帧同步头解析器，校验 0xFF/0xFB 同步字、比特率/采样率表并拒绝不完整帧越界读取。
- [独立判据及枚举](model.k) 生成 8 个观察值，期望为真的有 1 个，为假的有 7 个。
- 输入边界为同步字、比特率索引(0/9/15)、采样率索引与帧完整度共 24 组 MP3 帧验证。
- 契约文件 SHA-256 为 `68c1aca84a5173abc11b5b33208bddfc8844550eca0a40b32dc45a9568dc9360`。

## 结果

```text
states: 15 generated, 8 distinct, 0 left on queue, depth 2
actions (times enabled): Done=7 Evaluate=7
VERDICT: PASS
states: 17 generated, 9 distinct, 0 left on queue, depth 2
actions (times enabled): Done=8 Evaluate=8
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `    if frame_bytes > data.len {` 改为 `    if frame_bytes > data.len + 100 {` 后，第 5 号观察值出现反例。预期 0，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
