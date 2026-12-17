# republica-dominicana-cedula-de-identidad-y-electoral-with-swift

Validate the **Identity and Electoral Card** of **Dominican Republic** — Cédula de Identidad y Electoral (República Dominicana) — in Swift.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Swift twin of the Rust crate [`republica-dominicana-cedula-de-identidad-y-electoral`](https://github.com/publicprojects-io/republica-dominicana-cedula-de-identidad-y-electoral/tree/main/implementations/rust): same rules, same results.

## Introduction

Eleven digits, usually written 3-7-1 (001-1391820-5): a three-digit issuing office, a seven-digit sequence and a check digit computed with the Luhn algorithm over all eleven digits. A few early numbers fail the check and are still valid, so treat a Luhn failure as a warning, not a rejection.

**Where to find it:** Printed on the cédula issued by the Junta Central Electoral, and used to vote, to open a bank account and as the personal tax number.

| | |
|---|---|
| Country | Dominican Republic (República Dominicana), ISO 3166 code `DO` |
| Identifier | Identity and Electoral Card |
| Native name | Cédula de Identidad y Electoral |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

Swift Package Manager, in `Package.swift`:

```swift
dependencies: [
    .package(url: "https://github.com/publicprojects-io/republica-dominicana-cedula-de-identidad-y-electoral.git", from: "0.1.0"),
],
targets: [
    .target(name: "MyApp", dependencies: [
        .product(name: "PublicProjectsRepublicaDominicanaCedulaDeIdentidadYElectoral", package: "republica-dominicana-cedula-de-identidad-y-electoral-with-swift"),
    ]),
]
```

The package needs Swift 5.9 or later and imports nothing, not even Foundation, so it builds on macOS 10.15+, iOS 13+, tvOS 13+, watchOS 6+, Linux and Windows. Import it as `import PublicProjectsRepublicaDominicanaCedulaDeIdentidadYElectoral`; the module is named `PublicProjectsRepublicaDominicanaCedulaDeIdentidadYElectoral` and the type `RepublicaDominicanaCedulaDeIdentidadYElectoral`, so they never shadow each other, and it can be used alongside the other identifier packages of this family.

## Quick start

```swift
import PublicProjectsRepublicaDominicanaCedulaDeIdentidadYElectoral

// A well-formed value passes.
RepublicaDominicanaCedulaDeIdentidadYElectoral.validate("001-1391820-5") // nil
RepublicaDominicanaCedulaDeIdentidadYElectoral.isValid("001-1391820-5") // true

// A malformed value fails with the rule it broke.
RepublicaDominicanaCedulaDeIdentidadYElectoral.validate("§01-1391820-5") == .characters // true
```

## Tutorial

### 1. Validate what the user typed

```swift
import PublicProjectsRepublicaDominicanaCedulaDeIdentidadYElectoral

let typed = "001-1391820-5"
if RepublicaDominicanaCedulaDeIdentidadYElectoral.validate(typed) == nil {
    // Accept the value.
    print("accepted")
}
// Prints:
// accepted
```

### 2. Tell the user what is wrong

```swift
import PublicProjectsRepublicaDominicanaCedulaDeIdentidadYElectoral

func message(_ error: ErrorKind) -> String {
    switch error {
    case .characters:
        return "This number contains characters that are not allowed."
    case .length:
        return "This number has the wrong number of characters."
    case .checksum:
        return "This number looks mistyped: its check digit does not match."
    case .date:
        return "The date of birth in this number is not a real date."
    case .structure:
        return "This number does not follow the issuing rules."
    }
}

if let error = RepublicaDominicanaCedulaDeIdentidadYElectoral.validate("§01-1391820-5") {
    print(message(error))
}
// Prints:
// This number contains characters that are not allowed.
```

### 3. Keep the validated value

```swift
import PublicProjectsRepublicaDominicanaCedulaDeIdentidadYElectoral

let id = try RepublicaDominicanaCedulaDeIdentidadYElectoral.parse("001-1391820-5")
print(id)
print("stored \(id.value.count) characters")
// Prints:
// 00113918205
// stored 11 characters
```

### 4. Normalize before storing

```swift
import PublicProjectsRepublicaDominicanaCedulaDeIdentidadYElectoral

print(RepublicaDominicanaCedulaDeIdentidadYElectoral.compact("001-1391820-5"))
// Prints:
// 00113918205
```

### 5. Check many values at once

```swift
import PublicProjectsRepublicaDominicanaCedulaDeIdentidadYElectoral

let inputs = ["001-1391820-5", "§01-1391820-5", ""]
let accepted = inputs.filter { RepublicaDominicanaCedulaDeIdentidadYElectoral.isValid($0) }
print(accepted.count, inputs.count - accepted.count)
// Prints:
// 1 2
```

### 6. Catch an invalid value

```swift
import PublicProjectsRepublicaDominicanaCedulaDeIdentidadYElectoral

do {
    _ = try RepublicaDominicanaCedulaDeIdentidadYElectoral.parse("§01-1391820-5")
} catch {
    print(error as? ErrorKind == .characters)
    print(error)
}
// Prints:
// true
// characters that cannot appear in this identifier
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `001-1391820-5` | `nil` |
| `001-1391820-4` | `nil` |
| `0011391820` | `.length` |
| `§01-1391820-5` | `.characters` |

## Format

Eleven digits, usually written 3-7-1 (001-1391820-5): a three-digit issuing office, a seven-digit sequence and a check digit computed with the Luhn algorithm over all eleven digits. A few early numbers fail the check and are still valid, so treat a Luhn failure as a warning, not a rejection.

## Validation rules

Eleven digits: a three-digit issuing office, a seven-digit sequence and a check digit. The check is a Luhn check over all eleven digits, but a few early numbers fail it and are still valid, so `validate` checks only the characters and the length; call `luhnCheckPasses` to apply the check as a warning.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `.characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§01-1391820-5` |
| `.length` | too few or too many characters once separators are removed | `0011391820` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `RepublicaDominicanaCedulaDeIdentidadYElectoral.validate(_ value: String) -> ErrorKind?` | Check a value; `nil` when valid, otherwise the rule it broke. |
| `RepublicaDominicanaCedulaDeIdentidadYElectoral.isValid(_ value: String) -> Bool` | Check a value when only yes or no matters. |
| `RepublicaDominicanaCedulaDeIdentidadYElectoral.compact(_ value: String) -> String` | The normalized form that is validated and stored. |
| `RepublicaDominicanaCedulaDeIdentidadYElectoral.parse(_ value: String) throws -> RepublicaDominicanaCedulaDeIdentidadYElectoral` | Validate and keep the value; throws the `ErrorKind`. |
| `RepublicaDominicanaCedulaDeIdentidadYElectoral.init?(_ description: String)` | Validate and keep the value, or `nil` (`LosslessStringConvertible`). |
| `RepublicaDominicanaCedulaDeIdentidadYElectoral` | A validated value: `value` and `description` give the compact form; `Hashable`, `Comparable`, `Sendable`, `Codable` (a single string, validated when decoded). |
| `ErrorKind` | `.characters`, `.length`, `.checksum`, `.date`, `.structure`; an `Error`, `CaseIterable` and `Sendable` enum whose `rawValue` is the Rust variant name and whose `description` is the fixed message. |
| `RepublicaDominicanaCedulaDeIdentidadYElectoral.luhnCheckPasses(_ value: String) -> Bool` | Advisory Luhn check; a failure does not make the value invalid. |

Every function is total over strings: none traps or throws anything but an `ErrorKind`. Full documentation is in the Swift doc comments (Quick Help, DocC).

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the Swift doc comments and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** Builds with `-warnings-as-errors`; no Foundation, no dependencies.
- **Bytes, not grapheme clusters.** Rules run on the UTF-8 bytes of the string, exactly as the Rust crate's do, so canonical equivalence and grapheme clustering never change a result; equality, hashing and ordering of values compare bytes too.
- **Same as Rust.** Results match the Rust crate `republica-dominicana-cedula-de-identidad-y-electoral` for every input.

## Privacy and security

A national identifier is personal data, and in many countries a sensitive one. Validate it where
it is entered; store it only where it is needed; keep it out of logs, URLs, analytics and error
messages. This package never logs, stores or transmits anything, and its errors carry no part
of the input.

## Limitations

- A valid value is well formed, not necessarily issued, current or belonging to the person who
  presents it. Only the issuing authority can confirm that.
- Only published rules are applied. This scheme publishes no check-digit algorithm, so format rules are all that can be checked.
- Rules follow the scheme as documented in the references below; issuing practice can change.

## Development

```sh
swift build -Xswiftc -warnings-as-errors
swift test   # unit tests, worked examples and the README examples
```

## References

- [Junta Central Electoral (República Dominicana)](https://es.wikipedia.org/wiki/Junta_Central_Electoral_(Rep%C3%BAblica_Dominicana))
- [Specification](spec/index.md)
- Lily Design System `republica-dominicana-cedula-de-identidad-y-electoral-input` and `republica-dominicana-cedula-de-identidad-y-electoral-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
