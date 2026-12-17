# Spec: Identity and Electoral Card (Dominican Republic) — C

- **Package**: `republica-dominicana-cedula-de-identidad-y-electoral-with-c`
- **Source**: [`src/republica_dominicana_cedula_de_identidad_y_electoral.c`](../src/republica_dominicana_cedula_de_identidad_y_electoral.c)
- **Status**: implemented
- **Twin**: the Rust crate `republica-dominicana-cedula-de-identidad-y-electoral`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `republica-dominicana-cedula-de-identidad-y-electoral` components and validator; [Junta Central Electoral (República Dominicana)](https://es.wikipedia.org/wiki/Junta_Central_Electoral_(Rep%C3%BAblica_Dominicana))

This file is the contract for the package and the source of truth. Where the code, the
Doxygen comments, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Dominican Republic (República Dominicana) |
| ISO 3166 code | `DO` |
| Identifier | Identity and Electoral Card |
| Native name | Cédula de Identidad y Electoral |
| Check digit | none published |

Eleven digits, usually written 3-7-1 (001-1391820-5): a three-digit issuing office, a seven-digit sequence and a check digit computed with the Luhn algorithm over all eleven digits. A few early numbers fail the check and are still valid, so treat a Luhn failure as a warning, not a rejection.

Where a person finds it: Printed on the cédula issued by the Junta Central Electoral, and used to vote, to open a bank account and as the personal tax number.

## Format

Eleven digits, usually written 3-7-1 (001-1391820-5): a three-digit issuing office, a seven-digit sequence and a check digit computed with the Luhn algorithm over all eleven digits. A few early numbers fail the check and are still valid, so treat a Luhn failure as a warning, not a rejection.

## Normalization

### `size_t republica_dominicana_cedula_de_identidad_y_electoral_compact(const char *value, char *out, size_t out_size)`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; `NULL` compacts to the empty string; returns the full length and writes at most `out_size` bytes, NUL included.
- Idempotent: `compact(compact(x)) == compact(x)`.

| Input | `compact` |
|---|---|
| `001-1391820-5` | `00113918205` |
| `001-1391820-4` | `00113918204` |

## Contract

### `republica_dominicana_cedula_de_identidad_y_electoral_result republica_dominicana_cedula_de_identidad_y_electoral_validate(const char *value)`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Eleven digits: a three-digit issuing office, a seven-digit sequence and a check digit. The check is a Luhn check over all eleven digits, but a few early numbers fail it and are still valid, so `validate` checks only the characters and the length; call `republica_dominicana_cedula_de_identidad_y_electoral_luhn_check_passes` to apply the check as a warning.
- The rules are tried in this order and the first broken is returned:

1. `REPUBLICA_DOMINICANA_CEDULA_DE_IDENTIDAD_Y_ELECTORAL_CHARACTERS`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `REPUBLICA_DOMINICANA_CEDULA_DE_IDENTIDAD_Y_ELECTORAL_LENGTH`: too few or too many characters once separators are removed.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `REPUBLICA_DOMINICANA_CEDULA_DE_IDENTIDAD_Y_ELECTORAL_OK` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `REPUBLICA_DOMINICANA_CEDULA_DE_IDENTIDAD_Y_ELECTORAL_OK`, `Err(Error::K)` ↔ `REPUBLICA_DOMINICANA_CEDULA_DE_IDENTIDAD_Y_ELECTORAL_K`).

- `republica_dominicana_cedula_de_identidad_y_electoral_validate` returns `REPUBLICA_DOMINICANA_CEDULA_DE_IDENTIDAD_Y_ELECTORAL_OK` (zero) or exactly one of the five error kinds; `NULL` gives `REPUBLICA_DOMINICANA_CEDULA_DE_IDENTIDAD_Y_ELECTORAL_CHARACTERS`.
- `republica_dominicana_cedula_de_identidad_y_electoral_is_valid(x)` is true exactly when `republica_dominicana_cedula_de_identidad_y_electoral_validate(x)` is `REPUBLICA_DOMINICANA_CEDULA_DE_IDENTIDAD_Y_ELECTORAL_OK`.
- `republica_dominicana_cedula_de_identidad_y_electoral_compact(x, out, size)` returns the length of the compact form and, when `out` is not `NULL` and `size` is not zero, writes as much of it as fits followed by a NUL (as `snprintf` does); `out` may be `NULL` (then nothing is written).
- `republica_dominicana_cedula_de_identidad_y_electoral_parse(x, &v)` returns what `republica_dominicana_cedula_de_identidad_y_electoral_validate(x)` returns; on `REPUBLICA_DOMINICANA_CEDULA_DE_IDENTIDAD_Y_ELECTORAL_OK`, `v.compact` holds the compact form, otherwise the empty string.
- `republica_dominicana_cedula_de_identidad_y_electoral_describe(k)` returns the fixed description of `k`, the same text as the Rust crate's `Display`.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `REPUBLICA_DOMINICANA_CEDULA_DE_IDENTIDAD_Y_ELECTORAL_CHARACTERS` | `characters that cannot appear in this identifier` | yes |
| `REPUBLICA_DOMINICANA_CEDULA_DE_IDENTIDAD_Y_ELECTORAL_LENGTH` | `the wrong number of characters` | yes |
| `REPUBLICA_DOMINICANA_CEDULA_DE_IDENTIDAD_Y_ELECTORAL_CHECKSUM` | `the check digit or check letter does not match` | no |
| `REPUBLICA_DOMINICANA_CEDULA_DE_IDENTIDAD_Y_ELECTORAL_DATE` | `an embedded date that is not a real calendar date` | no |
| `REPUBLICA_DOMINICANA_CEDULA_DE_IDENTIDAD_Y_ELECTORAL_STRUCTURE` | `a structural rule of the scheme is broken` | no |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `001-1391820-5` | `REPUBLICA_DOMINICANA_CEDULA_DE_IDENTIDAD_Y_ELECTORAL_OK` |
| `001-1391820-4` | `REPUBLICA_DOMINICANA_CEDULA_DE_IDENTIDAD_Y_ELECTORAL_OK` |
| `0011391820` | `REPUBLICA_DOMINICANA_CEDULA_DE_IDENTIDAD_Y_ELECTORAL_LENGTH` |
| `§01-1391820-5` | `REPUBLICA_DOMINICANA_CEDULA_DE_IDENTIDAD_Y_ELECTORAL_CHARACTERS` |

## Invariants

- Pure: no I/O, no global state, no locale; the same input always gives the same result.
- Total: no string makes validation fail with anything other than an error kind, including empty
  strings, multi-byte characters at any position and strings of any length.
- No runtime dependencies, no code shared with other packages.
- Errors never echo the input.

## Out of scope

- Whether the identifier was issued, is current, or belongs to a particular person.
- Formatting an identifier for display with separators.
- Other identifiers issued by the same authority with a different shape.

## Change workflow

A change to a rule, a signature or an error condition updates, together and in the same change:

1. this file, and the Rust twin's spec;
2. the code in `src/republica_dominicana_cedula_de_identidad_y_electoral.c`, and the Rust twin's;
3. the Doxygen comments and the README;
4. the tests, including the worked examples table above.

## References

- [Junta Central Electoral (República Dominicana)](https://es.wikipedia.org/wiki/Junta_Central_Electoral_(Rep%C3%BAblica_Dominicana))
- Lily Design System `republica-dominicana-cedula-de-identidad-y-electoral-input` and `republica-dominicana-cedula-de-identidad-y-electoral-view` component documentation.
