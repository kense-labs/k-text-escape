# k-text-escape

K0029 · 转义与还原 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

JSON 字符串内容双向转义，调用者传入不含外围引号的内容。每个输出字节标记原文字节来源，转义序列映射到反斜杠。失败返回第一个错误起点且不追加。未检查完整 JSON 文档。

## 使用与验证

在消费项目运行 `k add kense-labs/k-text-escape` 和 `k lock`，然后在源码中使用 `import text_escape;`。

[实现](text_escape.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

6 个正确片段、14 种后续片段与 3 个前缀长度，核对还原值、逐字节位置、代理对边界、非法输入和状态保留。端到端增加全部 C0 控制字符往返、空串、组合音标和截断。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。
