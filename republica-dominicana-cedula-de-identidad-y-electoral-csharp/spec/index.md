# Spec: Identity and Electoral Card (Dominican Republic) — C#

- **Package**: `PublicProjects.RepublicaDominicanaCedulaDeIdentidadYElectoral`
- **Source**: [`src/PublicProjects.RepublicaDominicanaCedulaDeIdentidadYElectoral/RepublicaDominicanaCedulaDeIdentidadYElectoral.cs`](../src/PublicProjects.RepublicaDominicanaCedulaDeIdentidadYElectoral/RepublicaDominicanaCedulaDeIdentidadYElectoral.cs)
- **Status**: implemented
- **Twin**: the Rust crate `republica-dominicana-cedula-de-identidad-y-electoral`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `republica-dominicana-cedula-de-identidad-y-electoral` components and validator; [Junta Central Electoral (República Dominicana)](https://es.wikipedia.org/wiki/Junta_Central_Electoral_(Rep%C3%BAblica_Dominicana))

This file is the contract for the package and the source of truth. Where the code, the
XML documentation, the README or the tests disagree with it, this file wins: fix the other file, or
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

### `RepublicaDominicanaCedulaDeIdentidadYElectoral.Compact(string value) : string`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; throws `ArgumentNullException` only for null.
- Idempotent: `Compact(Compact(x)) == Compact(x)`.

| Input | `compact` |
|---|---|
| `001-1391820-5` | `00113918205` |
| `001-1391820-4` | `00113918204` |

## Contract

### `RepublicaDominicanaCedulaDeIdentidadYElectoral.Validate(string value) : RepublicaDominicanaCedulaDeIdentidadYElectoralError?`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Eleven digits: a three-digit issuing office, a seven-digit sequence and a check digit. The check is a Luhn check over all eleven digits, but a few early numbers fail it and are still valid, so `validate` checks only the characters and the length; call `LuhnCheckPasses` to apply the check as a warning.
- The rules are tried in this order and the first broken is returned:

1. `RepublicaDominicanaCedulaDeIdentidadYElectoralError.Characters`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `RepublicaDominicanaCedulaDeIdentidadYElectoralError.Length`: too few or too many characters once separators are removed.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `null` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `null`, `Err(Error::K)` ↔ `RepublicaDominicanaCedulaDeIdentidadYElectoralError.K`).

- `RepublicaDominicanaCedulaDeIdentidadYElectoral.IsValid(x)` is true exactly when `Validate(x)` is null; it is false for null.
- `RepublicaDominicanaCedulaDeIdentidadYElectoral.Parse(x)` throws `RepublicaDominicanaCedulaDeIdentidadYElectoralException` with `Error == e` exactly when `Validate(x) == e`; otherwise it holds `Compact(x)`.
- `RepublicaDominicanaCedulaDeIdentidadYElectoral.TryParse(x, out id)` returns false exactly when `Parse` would throw.
- `Value` and `ToString()` give the compact form; equality and hashing compare it.
- The constructor is private; `default` holds an empty string and was never validated.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `RepublicaDominicanaCedulaDeIdentidadYElectoralError.Characters` | `characters that cannot appear in this identifier` | yes |
| `RepublicaDominicanaCedulaDeIdentidadYElectoralError.Length` | `the wrong number of characters` | yes |
| `RepublicaDominicanaCedulaDeIdentidadYElectoralError.Checksum` | `the check digit or check letter does not match` | no |
| `RepublicaDominicanaCedulaDeIdentidadYElectoralError.Date` | `an embedded date that is not a real calendar date` | no |
| `RepublicaDominicanaCedulaDeIdentidadYElectoralError.Structure` | `a structural rule of the scheme is broken` | no |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `001-1391820-5` | `null` |
| `001-1391820-4` | `null` |
| `0011391820` | `RepublicaDominicanaCedulaDeIdentidadYElectoralError.Length` |
| `§01-1391820-5` | `RepublicaDominicanaCedulaDeIdentidadYElectoralError.Characters` |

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
2. the code in `src/PublicProjects.RepublicaDominicanaCedulaDeIdentidadYElectoral/RepublicaDominicanaCedulaDeIdentidadYElectoral.cs`, and the Rust twin's;
3. the XML documentation and the README;
4. the tests, including the worked examples table above.

## References

- [Junta Central Electoral (República Dominicana)](https://es.wikipedia.org/wiki/Junta_Central_Electoral_(Rep%C3%BAblica_Dominicana))
- Lily Design System `republica-dominicana-cedula-de-identidad-y-electoral-input` and `republica-dominicana-cedula-de-identidad-y-electoral-view` component documentation.
