# Spec: Identity and Electoral Card (Dominican Republic) — Python

- **Package**: `publicprojects-republica-dominicana-cedula-de-identidad-y-electoral`
- **Source**: [`src/publicprojects_republica_dominicana_cedula_de_identidad_y_electoral/__init__.py`](../src/publicprojects_republica_dominicana_cedula_de_identidad_y_electoral/__init__.py)
- **Status**: implemented
- **Twin**: the Rust crate `republica-dominicana-cedula-de-identidad-y-electoral`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `republica-dominicana-cedula-de-identidad-y-electoral` components and validator; [Junta Central Electoral (República Dominicana)](https://es.wikipedia.org/wiki/Junta_Central_Electoral_(Rep%C3%BAblica_Dominicana))

This file is the contract for the package and the source of truth. Where the code, the
docstrings, the README or the tests disagree with it, this file wins: fix the other file, or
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

### `compact(value: str) -> str`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; raises `TypeError` only for a value that is not a `str`.
- Idempotent: `compact(compact(x)) == compact(x)`.

| Input | `compact` |
|---|---|
| `001-1391820-5` | `00113918205` |
| `001-1391820-4` | `00113918204` |

## Contract

### `validate(value: str) -> ErrorKind | None`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Eleven digits: a three-digit issuing office, a seven-digit sequence and a check digit. The check is a Luhn check over all eleven digits, but a few early numbers fail it and are still valid, so `validate` checks only the characters and the length; call `luhn_check_passes` to apply the check as a warning.
- The rules are tried in this order and the first broken is returned:

1. `ErrorKind.CHARACTERS`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `ErrorKind.LENGTH`: too few or too many characters once separators are removed.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `None` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `None`, `Err(Error::Checksum)` ↔ `ErrorKind.CHECKSUM`, and likewise for each kind).

- `is_valid(x)` is true exactly when `validate(x)` is `None`.
- `RepublicaDominicanaCedulaDeIdentidadYElectoral.parse(x)` (and `RepublicaDominicanaCedulaDeIdentidadYElectoral(x)`) raises `IdentifierError` with `.kind is e` exactly when `validate(x)` is `e`; otherwise it holds `compact(x)`.
- `RepublicaDominicanaCedulaDeIdentidadYElectoral.try_parse(x)` is `None` exactly when `parse` would raise.
- `.value` and `str()` give the compact form; `==`, `hash` and ordering use it. Instances are immutable.
- A value that is not a `str` raises `TypeError` from every function.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `ErrorKind.CHARACTERS` | `characters that cannot appear in this identifier` | yes |
| `ErrorKind.LENGTH` | `the wrong number of characters` | yes |
| `ErrorKind.CHECKSUM` | `the check digit or check letter does not match` | no |
| `ErrorKind.DATE` | `an embedded date that is not a real calendar date` | no |
| `ErrorKind.STRUCTURE` | `a structural rule of the scheme is broken` | no |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `001-1391820-5` | `None` |
| `001-1391820-4` | `None` |
| `0011391820` | `ErrorKind.LENGTH` |
| `§01-1391820-5` | `ErrorKind.CHARACTERS` |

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
2. the code in `src/publicprojects_republica_dominicana_cedula_de_identidad_y_electoral/__init__.py`, and the Rust twin's;
3. the docstrings and the README;
4. the tests, including the worked examples table above.

## References

- [Junta Central Electoral (República Dominicana)](https://es.wikipedia.org/wiki/Junta_Central_Electoral_(Rep%C3%BAblica_Dominicana))
- Lily Design System `republica-dominicana-cedula-de-identidad-y-electoral-input` and `republica-dominicana-cedula-de-identidad-y-electoral-view` component documentation.
