# k-id-multibase

K0190 · 多基数标识 · **v0.1.1** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

Multibase 多基数自描述解码器，支持 f(小写 hex)、F(大写 hex) 与 b(小写 base32) 前缀校验与字节解码。

## 架构与安装

根门面 [`id_multibase.k`](id_multibase.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import id_multibase;`：

```sh
k add kense-labs/k-id-multibase --version "^0.1.1"
k lock
k audit
```

## 本地验证与版本演进

[实现](id_multibase.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：枚举合法 f/F/b 编码串及空载荷、未知前缀、奇数 hex、非法大小写混用样本，校验解码可逆性与拒绝规则。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
