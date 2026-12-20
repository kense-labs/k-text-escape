# k-text-escape

K0029 · 转义与还原 · **v0.2.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

JSON 字符串内容双向转义，调用者传入不含外围引号的内容。每个输出字节标记原文字节来源，转义序列映射到反斜杠。失败返回第一个错误起点且不追加。未检查完整 JSON 文档。

## 架构与安装

根门面 [`text_escape.k`](text_escape.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import text_escape;`：

```sh
k add kense-labs/k-text-escape --version "^0.2.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](text_escape.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：6 个正确片段、14 种后续片段与 3 个前缀长度，核对还原值、逐字节位置、代理对边界、非法输入和状态保留。端到端增加全部 C0 控制字符往返、空串、组合音标和截断。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
