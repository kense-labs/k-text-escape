# 转义与还原接口草案

建议导入名为 `text_escape`。以下为讨论用伪签名，未承诺 K ABI。

```text
escape_text(src, decode, out, origins) -> i64
escape_json(src, out) -> i64
unescape_json(src, out) -> i64
quote_json(src, out) -> i64
needs_escape(src) -> bool
escape_diagnostic(rc) -> const u8[:]
```

| 契约 | 含义 |
| --- | --- |
| 输入 | 文本与字符偏移，首个夹具使用「为转义与还原构造最小有效文本与字符偏移，调用 escape_text。对照组覆盖ASCII、汉字、组合音标与空串」 |
| 成功 | 返回文本结果与位置映射，可按[验收用例](ACCEPTANCE.md)复核 |
| 失败 | 保留错误分类和出错上下文。无效序列返回首个错误的字节位置 |
| 生命周期 | 调用方持有输入。跨调用保存的数据须显式复制或转移所有权 |
