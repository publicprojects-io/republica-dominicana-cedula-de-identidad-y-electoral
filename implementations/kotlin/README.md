# republica-dominicana-cedula-de-identidad-y-electoral-with-kotlin

Validate the **Identity and Electoral Card** of **Dominican Republic** — Cédula de Identidad y Electoral (República Dominicana) — in Kotlin.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Kotlin twin of the Rust crate [`republica-dominicana-cedula-de-identidad-y-electoral`](https://github.com/publicprojects-io/republica-dominicana-cedula-de-identidad-y-electoral/tree/main/implementations/rust): same rules, same results.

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

Gradle (Kotlin DSL):

```kotlin
implementation("io.publicprojects:republica-dominicana-cedula-de-identidad-y-electoral-with-kotlin:0.1.1")
```

Maven:

```xml
<dependency>
  <groupId>io.publicprojects</groupId>
  <artifactId>republica-dominicana-cedula-de-identidad-y-electoral-with-kotlin</artifactId>
  <version>0.1.1</version>
</dependency>
```

The package targets the JVM, Java 17 or later, and its only runtime dependency is the Kotlin standard library. Its Kotlin package is `io.publicprojects.republica_dominicana_cedula_de_identidad_y_electoral`, so it can be used alongside the other identifier packages of this family. It is usable from Java too: the companion functions are `@JvmStatic`.

## Quick start

```kotlin
import io.publicprojects.republica_dominicana_cedula_de_identidad_y_electoral.RepublicaDominicanaCedulaDeIdentidadYElectoral

// A well-formed value passes.
RepublicaDominicanaCedulaDeIdentidadYElectoral.validate("001-1391820-5") // null
RepublicaDominicanaCedulaDeIdentidadYElectoral.isValid("001-1391820-5") // true

// A malformed value fails with the rule it broke.
RepublicaDominicanaCedulaDeIdentidadYElectoral.validate("\u00a701-1391820-5") // ErrorKind.CHARACTERS
```

## Tutorial

### 1. Validate what the user typed

```kotlin
import io.publicprojects.republica_dominicana_cedula_de_identidad_y_electoral.RepublicaDominicanaCedulaDeIdentidadYElectoral
import io.publicprojects.republica_dominicana_cedula_de_identidad_y_electoral.ErrorKind
import io.publicprojects.republica_dominicana_cedula_de_identidad_y_electoral.IdentifierException
import kotlin.test.*

val typed = "001-1391820-5"
if (RepublicaDominicanaCedulaDeIdentidadYElectoral.validate(typed) == null) {
    // Accept the value.
}
assertTrue(RepublicaDominicanaCedulaDeIdentidadYElectoral.isValid(typed))
```

### 2. Tell the user what is wrong

```kotlin
import io.publicprojects.republica_dominicana_cedula_de_identidad_y_electoral.RepublicaDominicanaCedulaDeIdentidadYElectoral
import io.publicprojects.republica_dominicana_cedula_de_identidad_y_electoral.ErrorKind
import io.publicprojects.republica_dominicana_cedula_de_identidad_y_electoral.IdentifierException
import kotlin.test.*

fun message(error: ErrorKind): String = when (error) {
    ErrorKind.CHARACTERS -> "This number contains characters that are not allowed."
    ErrorKind.LENGTH -> "This number has the wrong number of characters."
    ErrorKind.CHECKSUM -> "This number looks mistyped: its check digit does not match."
    ErrorKind.DATE -> "The date of birth in this number is not a real date."
    ErrorKind.STRUCTURE -> "This number does not follow the issuing rules."
}

val error = RepublicaDominicanaCedulaDeIdentidadYElectoral.validate("\u00a701-1391820-5")
assertEquals("This number contains characters that are not allowed.", error?.let { message(it) })
```

### 3. Keep the validated value

```kotlin
import io.publicprojects.republica_dominicana_cedula_de_identidad_y_electoral.RepublicaDominicanaCedulaDeIdentidadYElectoral
import io.publicprojects.republica_dominicana_cedula_de_identidad_y_electoral.ErrorKind
import io.publicprojects.republica_dominicana_cedula_de_identidad_y_electoral.IdentifierException
import kotlin.test.*

val id = RepublicaDominicanaCedulaDeIdentidadYElectoral.parse("001-1391820-5")
assertEquals("00113918205", id.value)
assertEquals("stored 11 characters", "stored ${id.value.length} characters")
```

### 4. Normalize before storing

```kotlin
import io.publicprojects.republica_dominicana_cedula_de_identidad_y_electoral.RepublicaDominicanaCedulaDeIdentidadYElectoral
import io.publicprojects.republica_dominicana_cedula_de_identidad_y_electoral.ErrorKind
import io.publicprojects.republica_dominicana_cedula_de_identidad_y_electoral.IdentifierException
import kotlin.test.*

assertEquals("00113918205", RepublicaDominicanaCedulaDeIdentidadYElectoral.compact("001-1391820-5"))
```

### 5. Check many values at once

```kotlin
import io.publicprojects.republica_dominicana_cedula_de_identidad_y_electoral.RepublicaDominicanaCedulaDeIdentidadYElectoral
import io.publicprojects.republica_dominicana_cedula_de_identidad_y_electoral.ErrorKind
import io.publicprojects.republica_dominicana_cedula_de_identidad_y_electoral.IdentifierException
import kotlin.test.*

val inputs = listOf("001-1391820-5", "\u00a701-1391820-5", "")
val accepted = inputs.filter { RepublicaDominicanaCedulaDeIdentidadYElectoral.isValid(it) }
assertEquals(listOf("001-1391820-5"), accepted)

val problems = inputs.mapNotNull { RepublicaDominicanaCedulaDeIdentidadYElectoral.validate(it) }
assertEquals(2, problems.size)
```

### 6. Catch an invalid value

```kotlin
import io.publicprojects.republica_dominicana_cedula_de_identidad_y_electoral.RepublicaDominicanaCedulaDeIdentidadYElectoral
import io.publicprojects.republica_dominicana_cedula_de_identidad_y_electoral.ErrorKind
import io.publicprojects.republica_dominicana_cedula_de_identidad_y_electoral.IdentifierException
import kotlin.test.*

val thrown = assertFailsWith<IdentifierException> { RepublicaDominicanaCedulaDeIdentidadYElectoral.parse("\u00a701-1391820-5") }
assertEquals(ErrorKind.CHARACTERS, thrown.kind)
assertNull(RepublicaDominicanaCedulaDeIdentidadYElectoral.parseOrNull("\u00a701-1391820-5"))
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `001-1391820-5` | `null` |
| `001-1391820-4` | `null` |
| `0011391820` | `ErrorKind.LENGTH` |
| `§01-1391820-5` | `ErrorKind.CHARACTERS` |

## Format

Eleven digits, usually written 3-7-1 (001-1391820-5): a three-digit issuing office, a seven-digit sequence and a check digit computed with the Luhn algorithm over all eleven digits. A few early numbers fail the check and are still valid, so treat a Luhn failure as a warning, not a rejection.

## Validation rules

Eleven digits: a three-digit issuing office, a seven-digit sequence and a check digit. The check is a Luhn check over all eleven digits, but a few early numbers fail it and are still valid, so `validate` checks only the characters and the length; call `luhnCheckPasses` to apply the check as a warning.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind.CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§01-1391820-5` |
| `ErrorKind.LENGTH` | too few or too many characters once separators are removed | `0011391820` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `RepublicaDominicanaCedulaDeIdentidadYElectoral.validate(value: String): ErrorKind?` | Check a value; on failure, name the rule it broke (`null` means valid). |
| `RepublicaDominicanaCedulaDeIdentidadYElectoral.isValid(value: String): Boolean` | Check a value when only yes or no matters. |
| `RepublicaDominicanaCedulaDeIdentidadYElectoral.compact(value: String): String` | The normalized form that is validated and stored. |
| `RepublicaDominicanaCedulaDeIdentidadYElectoral` | A validated value: `parse` (throws), `parseOrNull`, `value`, `toString`, `equals`, `hashCode`, `compareTo`. |
| `ErrorKind` | `CHARACTERS`, `LENGTH`, `CHECKSUM`, `DATE`, `STRUCTURE`; `description` gives a fixed description. |
| `IdentifierException` | Thrown by `parse`; `kind` names the rule. Extends `IllegalArgumentException`. |
| `RepublicaDominicanaCedulaDeIdentidadYElectoral.luhnCheckPasses(value: String): Boolean` | Advisory Luhn check; a failure does not make the value invalid. |

Parameters are non-null `String`s; a Java caller passing null gets a `NullPointerException`, a programming error rather than invalid data. Full documentation is in the KDoc.

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the KDoc and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** Compiled with all warnings as errors; `RepublicaDominicanaCedulaDeIdentidadYElectoral` is a final, immutable class (a plain class rather than a value class, so that Java callers see ordinary, unmangled method names).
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
mvn verify        # compile with all warnings (and -Wextra checks) as errors, then run the tests
```

## References

- [Junta Central Electoral (República Dominicana)](https://es.wikipedia.org/wiki/Junta_Central_Electoral_(Rep%C3%BAblica_Dominicana))
- [Specification](spec/index.md)
- Lily Design System `republica-dominicana-cedula-de-identidad-y-electoral-input` and `republica-dominicana-cedula-de-identidad-y-electoral-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
