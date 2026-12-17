# Spec: Identity and Electoral Card (Dominican Republic) — Swift

- **Package**: `republica-dominicana-cedula-de-identidad-y-electoral-with-swift`
- **Source**: [`Sources/PublicProjectsRepublicaDominicanaCedulaDeIdentidadYElectoral/RepublicaDominicanaCedulaDeIdentidadYElectoral.swift`](../Sources/PublicProjectsRepublicaDominicanaCedulaDeIdentidadYElectoral/RepublicaDominicanaCedulaDeIdentidadYElectoral.swift)
- **Status**: implemented
- **Twin**: the Rust crate `republica-dominicana-cedula-de-identidad-y-electoral`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `republica-dominicana-cedula-de-identidad-y-electoral` components and validator; [Junta Central Electoral (República Dominicana)](https://es.wikipedia.org/wiki/Junta_Central_Electoral_(Rep%C3%BAblica_Dominicana))

This file is the contract for the package and the source of truth. Where the code, the
Swift doc comments, the README or the tests disagree with it, this file wins: fix the other file, or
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

### `RepublicaDominicanaCedulaDeIdentidadYElectoral.compact(_ value: String) -> String`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; never traps.
- Idempotent: `compact(compact(x)) == compact(x)`.

| Input | `compact` |
|---|---|
| `001-1391820-5` | `00113918205` |
| `001-1391820-4` | `00113918204` |

## Contract

### `RepublicaDominicanaCedulaDeIdentidadYElectoral.validate(_ value: String) -> ErrorKind?`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Eleven digits: a three-digit issuing office, a seven-digit sequence and a check digit. The check is a Luhn check over all eleven digits, but a few early numbers fail it and are still valid, so `validate` checks only the characters and the length; call `luhnCheckPasses` to apply the check as a warning.
- The rules are tried in this order and the first broken is returned:

1. `.characters`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `.length`: too few or too many characters once separators are removed.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `nil` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `nil`, `Err(Error::K)` ↔ `ErrorKind.k`, whose `rawValue` is `"K"`).

- `validate` returns either `nil` or an `ErrorKind`.
- `isValid(x)` is true exactly when `validate(x)` is `nil`.
- `parse(x)` throws `e` exactly when `validate(x)` returns `e`; otherwise it returns a `RepublicaDominicanaCedulaDeIdentidadYElectoral` holding `compact(x)`. `RepublicaDominicanaCedulaDeIdentidadYElectoral(x)` is `nil` exactly when `parse(x)` throws.
- `RepublicaDominicanaCedulaDeIdentidadYElectoral.value` and `description` give the compact form; encoding writes it as a single string and decoding validates as `parse` does; two values are equal when the UTF-8 bytes of their compact forms are equal, and order by those bytes.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `.characters` | `characters that cannot appear in this identifier` | yes |
| `.length` | `the wrong number of characters` | yes |
| `.checksum` | `the check digit or check letter does not match` | no |
| `.date` | `an embedded date that is not a real calendar date` | no |
| `.structure` | `a structural rule of the scheme is broken` | no |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `001-1391820-5` | `nil` |
| `001-1391820-4` | `nil` |
| `0011391820` | `.length` |
| `§01-1391820-5` | `.characters` |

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
2. the code in `Sources/PublicProjectsRepublicaDominicanaCedulaDeIdentidadYElectoral/RepublicaDominicanaCedulaDeIdentidadYElectoral.swift`, and the Rust twin's;
3. the Swift doc comments and the README;
4. the tests, including the worked examples table above.

## References

- [Junta Central Electoral (República Dominicana)](https://es.wikipedia.org/wiki/Junta_Central_Electoral_(Rep%C3%BAblica_Dominicana))
- Lily Design System `republica-dominicana-cedula-de-identidad-y-electoral-input` and `republica-dominicana-cedula-de-identidad-y-electoral-view` component documentation.
