# 有限域契约验证

- 实现提交 `ac5d5322b398feef4e5b2ca32dea765d42c21ae7`，工具 `k v0.4.1-65-gaa152f5 (runtime ad0b647c1a57)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为已具备基础可缓存条件的响应按整数秒计算当前年龄、新鲜期和强制再验证标志。支持共享与私有缓存、max-age、s-maxage、no-store、private、no-cache、must-revalidate、proxy-revalidate 和 Expires。拒绝引号参数、重复时长和溢出。未处理鉴权、方法、状态码、Vary、条件请求发送或缓存存储。
- [独立判据及枚举](model.k) 生成 448 个观察值，期望为真的有 320 个，为假的有 128 个。
- 输入边界为七组指令、两种缓存、八个驻留时间和四种 Age，核对新鲜期、共享覆盖、拒绝存储与相等边界。另测 Expires、重复指令和时间溢出。
- 契约文件 SHA-256 为 `2bf731b54426c7061ff06d7954e5a54c5c1df44ff8632abd20dec2cb8b412786`。

## 结果

```text
states: 895 generated, 448 distinct, 0 left on queue, depth 2
actions (times enabled): Done=447 Evaluate=447
VERDICT: PASS
states: 897 generated, 449 distinct, 0 left on queue, depth 2
actions (times enabled): Done=448 Evaluate=448
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `age < lifetime` 改为 `age <= lifetime` 后，第 11 号观察值出现反例。预期 1，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
