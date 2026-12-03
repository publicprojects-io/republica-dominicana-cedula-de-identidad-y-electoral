# Identity and Electoral Card (Dominican Republic)

Validate the **Identity and Electoral Card** of **Dominican Republic** — Cédula de Identidad y Electoral (República Dominicana) across
15 programming languages, backed by a single language-neutral specification.

## At a glance

| | |
|---|---|
| Country | Dominican Republic (República Dominicana), ISO 3166 code `DO` |
| Identifier | Identity and Electoral Card |
| Native name | Cédula de Identidad y Electoral |
| Example | `001-1391820-5` (compact form `00113918205`) |
| Check digit | none published; format rules only |
| Error kinds reported | `Characters`, `Length` |

Eleven digits, usually written 3-7-1 (001-1391820-5): a three-digit issuing office, a seven-digit sequence and a check digit computed with the Luhn algorithm over all eleven digits. A few early numbers fail the check and are still valid, so treat a Luhn failure as a warning, not a rejection.

**Where to find it:** Printed on the cédula issued by the Junta Central Electoral, and used to vote, to open a bank account and as the personal tax number.

## Format and validation rules

**Format:** Eleven digits, usually written 3-7-1 (001-1391820-5): a three-digit issuing office, a seven-digit sequence and a check digit computed with the Luhn algorithm over all eleven digits. A few early numbers fail the check and are still valid, so treat a Luhn failure as a warning, not a rejection.

**Rules:** Eleven digits: a three-digit issuing office, a seven-digit sequence and a check digit. The check is a Luhn check over all eleven digits, but a few early numbers fail it and are still valid, so `validate` checks only the characters and the length; call `luhn_check_passes` to apply the check as a warning.

Validation is not verification: a valid value is well formed, not proof that the identifier was
issued or belongs to a particular person.

## Specification

- [Language-neutral specification](../specifications/republica-dominicana-cedula-de-identidad-y-electoral-with-specifications/spec/index.md)
- [Algorithm (pseudocode)](../specifications/republica-dominicana-cedula-de-identidad-y-electoral-with-specifications/spec/algorithm.md)
- [Test vectors (JSON)](../specifications/republica-dominicana-cedula-de-identidad-y-electoral-with-specifications/test-vectors.json)
- [Junta Central Electoral (República Dominicana)](https://es.wikipedia.org/wiki/Junta_Central_Electoral_(Rep%C3%BAblica_Dominicana))

## Implementations

Every package is standalone, has zero runtime dependencies, and agrees with the Rust reference
crate on every input:

| Language | Package | Documentation | Package spec |
|---|---|---|---|
| C | [`republica-dominicana-cedula-de-identidad-y-electoral-c`](republica-dominicana-cedula-de-identidad-y-electoral-c/) | [README](republica-dominicana-cedula-de-identidad-y-electoral-c/README.md) | [spec](republica-dominicana-cedula-de-identidad-y-electoral-c/spec/index.md) |
| C++ | [`republica-dominicana-cedula-de-identidad-y-electoral-cpp`](republica-dominicana-cedula-de-identidad-y-electoral-cpp/) | [README](republica-dominicana-cedula-de-identidad-y-electoral-cpp/README.md) | [spec](republica-dominicana-cedula-de-identidad-y-electoral-cpp/spec/index.md) |
| C# | [`republica-dominicana-cedula-de-identidad-y-electoral-csharp`](republica-dominicana-cedula-de-identidad-y-electoral-csharp/) | [README](republica-dominicana-cedula-de-identidad-y-electoral-csharp/README.md) | [spec](republica-dominicana-cedula-de-identidad-y-electoral-csharp/spec/index.md) |
| Elixir | [`republica-dominicana-cedula-de-identidad-y-electoral-elixir`](republica-dominicana-cedula-de-identidad-y-electoral-elixir/) | [README](republica-dominicana-cedula-de-identidad-y-electoral-elixir/README.md) | [spec](republica-dominicana-cedula-de-identidad-y-electoral-elixir/spec/index.md) |
| Go | [`republica-dominicana-cedula-de-identidad-y-electoral-go`](republica-dominicana-cedula-de-identidad-y-electoral-go/) | [README](republica-dominicana-cedula-de-identidad-y-electoral-go/README.md) | [spec](republica-dominicana-cedula-de-identidad-y-electoral-go/spec/index.md) |
| Java | [`republica-dominicana-cedula-de-identidad-y-electoral-java`](republica-dominicana-cedula-de-identidad-y-electoral-java/) | [README](republica-dominicana-cedula-de-identidad-y-electoral-java/README.md) | [spec](republica-dominicana-cedula-de-identidad-y-electoral-java/spec/index.md) |
| JavaScript | [`republica-dominicana-cedula-de-identidad-y-electoral-javascript`](republica-dominicana-cedula-de-identidad-y-electoral-javascript/) | [README](republica-dominicana-cedula-de-identidad-y-electoral-javascript/README.md) | [spec](republica-dominicana-cedula-de-identidad-y-electoral-javascript/spec/index.md) |
| Kotlin | [`republica-dominicana-cedula-de-identidad-y-electoral-kotlin`](republica-dominicana-cedula-de-identidad-y-electoral-kotlin/) | [README](republica-dominicana-cedula-de-identidad-y-electoral-kotlin/README.md) | [spec](republica-dominicana-cedula-de-identidad-y-electoral-kotlin/spec/index.md) |
| PHP | [`republica-dominicana-cedula-de-identidad-y-electoral-php`](republica-dominicana-cedula-de-identidad-y-electoral-php/) | [README](republica-dominicana-cedula-de-identidad-y-electoral-php/README.md) | [spec](republica-dominicana-cedula-de-identidad-y-electoral-php/spec/index.md) |
| Python | [`republica-dominicana-cedula-de-identidad-y-electoral-python`](republica-dominicana-cedula-de-identidad-y-electoral-python/) | [README](republica-dominicana-cedula-de-identidad-y-electoral-python/README.md) | [spec](republica-dominicana-cedula-de-identidad-y-electoral-python/spec/index.md) |
| Ruby | [`republica-dominicana-cedula-de-identidad-y-electoral-ruby`](republica-dominicana-cedula-de-identidad-y-electoral-ruby/) | [README](republica-dominicana-cedula-de-identidad-y-electoral-ruby/README.md) | [spec](republica-dominicana-cedula-de-identidad-y-electoral-ruby/spec/index.md) |
| Rust | [`republica-dominicana-cedula-de-identidad-y-electoral-rust`](republica-dominicana-cedula-de-identidad-y-electoral-rust/) | [README](republica-dominicana-cedula-de-identidad-y-electoral-rust/README.md) | [spec](republica-dominicana-cedula-de-identidad-y-electoral-rust/spec/index.md) |
| Swift | [`republica-dominicana-cedula-de-identidad-y-electoral-swift`](republica-dominicana-cedula-de-identidad-y-electoral-swift/) | [README](republica-dominicana-cedula-de-identidad-y-electoral-swift/README.md) | [spec](republica-dominicana-cedula-de-identidad-y-electoral-swift/spec/index.md) |
| TypeScript | [`republica-dominicana-cedula-de-identidad-y-electoral-typescript`](republica-dominicana-cedula-de-identidad-y-electoral-typescript/) | [README](republica-dominicana-cedula-de-identidad-y-electoral-typescript/README.md) | [spec](republica-dominicana-cedula-de-identidad-y-electoral-typescript/spec/index.md) |
| Zig | [`republica-dominicana-cedula-de-identidad-y-electoral-zig`](republica-dominicana-cedula-de-identidad-y-electoral-zig/) | [README](republica-dominicana-cedula-de-identidad-y-electoral-zig/README.md) | [spec](republica-dominicana-cedula-de-identidad-y-electoral-zig/spec/index.md) |

## Privacy and security

A national identifier is personal data. Validate it at the point of entry, store it only where
needed, and keep it out of logs, URLs, analytics, and error messages. None of these packages log,
store, or transmit input, and their errors carry no part of the rejected value.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](../LICENSE.md).
