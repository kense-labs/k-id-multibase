# k-id-multibase

English | [简体中文](README.zh-CN.md)

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE) [![K >= 0.8.5](https://img.shields.io/badge/K-%3E%3D0.8.5-0f766e.svg)](https://github.com/kense-labs/klang) [![Version](https://img.shields.io/badge/version-v0.2.0-1d4ed8.svg)](CHANGELOG.md) [![E2E Coverage](https://img.shields.io/badge/E2E%20Coverage-100.00%25-16a34a.svg)](tests/e2e.k) [![TLC Verified](https://img.shields.io/badge/TLC%201.7.4-PASS%20x2-16a34a.svg)](verification/README.md)

**K0190** · Pure-K **多基数标识** library (`基础库 / 标识与随机`) for the [Kense K Language Ecosystem](https://github.com/kense-labs/kense/tree/main/ecosystem).

## Overview

Self-describing [multibase](https://github.com/multiformats/multibase) encoder, decoder and transcoder for the unpadded prefixes `f` (base16), `F` (base16upper), `b` (base32), `B` (base32upper), `z` (base58btc), `m` (base64) and `u` (base64url). Decoding is strict: case must match the prefix, impossible lengths and non-zero trailing bits are rejected, and the output buffer is left unchanged on failure.

## Architecture

- **Public Facade**: [`id_multibase.k`](id_multibase.k) (`namespace id_multibase;`) exposes stable domain types, diagnostics, and primary APIs.
- **Isolated Internals**: [`internal/`](internal/) (`id_multibase_core.k`) encapsulates core algorithms and invariants in package-scoped namespaces for collision-free multi-package imports.
- **Zero Native/FFI Dependencies**: 100% pure K (`>=0.8.5`), offline-lockable via `k.kcl` + `k.lock`.

## Installation & Usage

Install via the K package manager (`k >= 0.8.5`) with SemVer range resolution:

```sh
k add kense-labs/k-id-multibase --version "^0.2.0"
k lock
k audit
```

Import the root module in your K source file:

```k
import id_multibase;
```

Public API (v0.2.0):

- `decode_base(encoded, out, info)`: decode a multibase string, appending the bytes to `out` and filling `MultibaseInfo` (returns `0` ok, `1` empty, `2` unsupported prefix, `3` malformed payload).
- `encode_base(prefix, data, out)`: append `prefix` plus the encoded payload to `out` (`1` for empty data, `2` for an unsupported prefix).
- `transcode(encoded, prefix, out)`: re-encode a multibase string under another prefix.
- `is_valid(encoded)`, `is_supported_prefix(prefix)`, `encoding_name(prefix)`, `multibase_diagnostic(rc)`: validation and metadata helpers.

See [`tests/e2e.k`](tests/e2e.k) for complete runnable end-to-end examples covering normal flows, error diagnostics, and isolated replay.

## Verification & Quality Gates

| Gate | Status | Evidence |
| --- | --- | --- |
| Pure-K Purity | **PASS** (zero FFI / foreign code) | [`id_multibase.k`](id_multibase.k) |
| End-to-End Tests | **PASS** (**100.00%** `.k` line coverage via `clang --coverage` + `llvm-cov`) | [`tests/e2e.k`](tests/e2e.k) |
| Formal Verification | **PASS x2** (16 bounded observations, TLC 1.7.4 `Prefix` & `Full`, `able-to-fail`, `escape-hatches: 0`) | [`verification/README.md`](verification/README.md) |
| Mutation Testing | **KILLED** (single-site source mutant caught with recorded counterexample) | [`verification/contract.json`](verification/contract.json) |
| Package & SemVer | **PASS** (`k lock`, `k audit`, `k build -O3 --lto --cpu=native`, `k publish --dry-run`, consumer install verified) | [`k.kcl`](k.kcl) · [`CHANGELOG.md`](CHANGELOG.md) |
| Performance | **PASS** (`-O3 --lto --cpu=native`, BCE-optimized pure K) | [`k.kcl`](k.kcl) |


Run all checks locally:

```sh
k task ci
```

Verification domain: 枚举合法 f/F/b 编码串及空载荷、未知前缀、奇数 hex、非法大小写混用样本，校验解码可逆性与拒绝规则。

## Versioning & Documentation

This package follows [SemVer 2.0.0](https://semver.org/) and the [K Ecosystem Versioning Policy](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md).

- [CHANGELOG](CHANGELOG.md) · [Architecture & Design](DESIGN.md) · [API Specification](API.md) · [Acceptance Criteria](ACCEPTANCE.md)

## License

Licensed under the [MIT License](LICENSE).
