# 多基数标识接口草案

建议导入名为 `id_multibase`。以下为讨论用伪签名，未承诺 K ABI。

```text
decode_base(input, options) -> Result
multibase_diagnostic(error) -> Diagnostic
```

| 契约 | 含义 |
| --- | --- |
| 输入 | 标识参数与数据源，首个夹具使用「为多基数标识构造最小有效标识参数与数据源，调用 decode_base。对照组覆盖固定输入和两种数据长度」 |
| 成功 | 返回标识或采样结果，可按[验收用例](ACCEPTANCE.md)复核 |
| 失败 | 保留错误分类和出错上下文。熵源或输入不足时不返回伪造结果 |
| 生命周期 | 调用方持有输入。跨调用保存的数据须显式复制或转移所有权 |

## v0.2.0 新增接口

- `encode_base(prefix: u8, data: const u8[:], out: u8[>..]&) -> i64`: 追加前缀与编码后的载荷；数据为空返回 1，前缀不受支持返回 2。
- `transcode(encoded: const u8[:], prefix: u8, out: u8[>..]&) -> i64`: 解码后以新前缀重新编码；失败时返回解码错误码且不修改 `out`。
- `is_valid(encoded: const u8[:]) -> bool`: 判断输入能否被 `decode_base` 成功解码。
- `is_supported_prefix(prefix: u8) -> bool`: 前缀是否为 `f`、`F`、`b`、`B`、`z`、`m`、`u` 之一。
- `encoding_name(prefix: u8) -> const u8[:]`: 返回 multibase 规范名称（如 `base58btc`），未知前缀返回 `unknown`。
- `decode_base` 新增 `B`(base32upper)、`z`(base58btc)、`m`(base64)、`u`(base64url) 解码；base32 拒绝不可能的长度与非零尾位。
