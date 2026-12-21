# Changelog

All notable changes to `k-id-multibase` follow [SemVer 2.0.0](https://semver.org/) and the K ecosystem versioning policy.

## [0.2.0] - 2026-12-22

### Added
- Added `encode_base`, `transcode`, `is_valid`, `is_supported_prefix`, and `encoding_name` public APIs.
- `decode_base` now also accepts `B` (base32upper), `z` (base58btc), `m` (base64) and `u` (base64url) payloads.

### Fixed
- Base32 decoding rejects impossible payload lengths and non-zero trailing bits instead of silently dropping them.

### Changed
- Table-driven codecs decode directly into the caller's buffer (rolled back on failure) and process whole 5-byte/8-character and 3-byte/4-character groups; base58 uses multi-digit limbs.

## [0.1.3] - 2026-12-21

### Performance & Verification
- Extreme pure-K performance optimization pass (`inline fn` hot-path inlining, `as!` zero-overhead casts, branchless/hoisted arithmetic, and bounds-check elimination).
- Upgraded `k.kcl` build & CI profile to native LTO (`k build -O3 --lto --cpu=native --offline --locked`) and native `-O3` E2E task (`k test --build -O3 --offline --locked`).
- Verified **100.00%** real `clang --coverage` + `llvm-cov` `.k` E2E line coverage and dual-bound TLC 1.7.4 formal verification (`PASS x2`).

## [0.1.2] - 2026-12-20

### Changed
- Achieved **100.00% E2E `.k` source-line coverage** (62/62 executable lines via `clang --coverage` + `llvm-cov`).
- Added complete bilingual documentation (`README.md` in English + `README.zh-CN.md` in Simplified Chinese) under the MIT License.
- Re-verified `k task ci`, dual-bound TLC 1.7.4 formal proofs, source mutation counterexample, and consumer SemVer installation on K `>=0.8.5`.

## [0.1.1] - 2026-12-20

### Fixed
- Scoped internal module namespace to `id_multibase_core` (`internal/id_multibase_core.k`) to guarantee collision-free multi-package imports across the 2,020-library K ecosystem.
- Re-verified `k task ci`, dual-bound TLC 1.7.4, source mutation witness, and consumer SemVer `^0.1.0` resolution.

## [0.1.0] - 2026-12-20

### Added
- Pure-K implementation of `id_multibase` (多基数标识) on K `>=0.8.5`.
- Clean modular layout (`id_multibase.k` facade + `internal/` core).
- End-to-end test (`tests/e2e.k`), finite-domain oracle (`verification/model.k`), dual-bound TLC 1.7.4 verification, and mutation counterexample.
- Declarative `k.kcl` + `k.lock` package manifest with `tasks` and SemVer tag `v0.1.0`.
