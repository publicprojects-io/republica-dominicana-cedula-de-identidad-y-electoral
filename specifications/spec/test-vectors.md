---
title: "Test vectors: Identity and Electoral Card (Dominican Republic)"
identifier: republica-dominicana-cedula-de-identidad-y-electoral
version: 0.1.0
status: accepted
---

# Test vectors: Identity and Electoral Card (Dominican Republic)

Every row is a test that an implementation MUST pass ([REQ-30](requirements.md#req-30),
[REQ-31](requirements.md#req-31)). The same vectors are in
[test-vectors.json](../test-vectors.json). Each comes from the reference implementation's
documentation and tests and is checked against it. Inputs are shown in backticks;
"(empty string)" is the empty string, and `\|` stands for a vertical bar.

## Worked examples

`Expected` is `Ok` (valid) or the error kind `validate(input)` reports. `Compact form` is
`compact(input)`.

| ID | Input | Expected | Compact form |
|---|---|---|---|
| <a id="tv-1"></a>TV-1 | `001-1391820-5` | `Ok` | `00113918205` |
| <a id="tv-2"></a>TV-2 | `001-1391820-4` | `Ok` | `00113918204` |
| <a id="tv-3"></a>TV-3 | `0011391820` | `Length` | `0011391820` |
| <a id="tv-4"></a>TV-4 | `§01-1391820-5` | `Characters` | `§0113918205` |

## Compact examples

| ID | Input | `compact(input)` |
|---|---|---|
| <a id="cv-1"></a>CV-1 | `001-1391820-5` | `00113918205` |
| <a id="cv-2"></a>CV-2 | `001-1391820-4` | `00113918204` |
