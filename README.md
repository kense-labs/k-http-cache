# k-http-cache

K0427 · 响应缓存协商 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

已具备基础可缓存条件的响应按整数秒计算当前年龄、新鲜期和强制再验证标志。支持共享与私有缓存、max-age、s-maxage、no-store、private、no-cache、must-revalidate、proxy-revalidate 和 Expires。拒绝引号参数、重复时长和溢出。未处理鉴权、方法、状态码、Vary、条件请求发送或缓存存储。

## 使用与验证

在消费项目运行 `k add kense-labs/k-http-cache` 和 `k lock`，然后在源码中使用 `import http_cache;`。

[实现](http_cache.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

七组指令、两种缓存、八个驻留时间和四种 Age，核对新鲜期、共享覆盖、拒绝存储与相等边界。另测 Expires、重复指令和时间溢出。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。
