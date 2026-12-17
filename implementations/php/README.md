# republica-dominicana-cedula-de-identidad-y-electoral-with-php

Validate the **Identity and Electoral Card** of **Dominican Republic** — Cédula de Identidad y Electoral (República Dominicana) — in PHP.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The PHP twin of the Rust crate [`republica-dominicana-cedula-de-identidad-y-electoral`](https://github.com/publicprojects-io/republica-dominicana-cedula-de-identidad-y-electoral/tree/main/implementations/rust): same rules, same results.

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

```sh
composer require publicprojects/republica-dominicana-cedula-de-identidad-y-electoral-with-php
```

The package needs PHP 8.1 or later and no extension beyond the core. Its namespace is `PublicProjects\RepublicaDominicanaCedulaDeIdentidadYElectoral`, so it can be used alongside the other identifier packages of this family.

## Quick start

```php
use PublicProjects\RepublicaDominicanaCedulaDeIdentidadYElectoral\RepublicaDominicanaCedulaDeIdentidadYElectoral;

// A well-formed value passes.
RepublicaDominicanaCedulaDeIdentidadYElectoral::validate('001-1391820-5'); // null
RepublicaDominicanaCedulaDeIdentidadYElectoral::isValid('001-1391820-5'); // true

// A malformed value fails with the rule it broke.
RepublicaDominicanaCedulaDeIdentidadYElectoral::validate('§01-1391820-5'); // ErrorKind::Characters
```

## Tutorial

### 1. Validate what the user typed

```php
use PublicProjects\RepublicaDominicanaCedulaDeIdentidadYElectoral\RepublicaDominicanaCedulaDeIdentidadYElectoral;

$typed = '001-1391820-5';
if (RepublicaDominicanaCedulaDeIdentidadYElectoral::validate($typed) === null) {
    // Accept the value.
    echo "accepted\n";
}

// Prints:
// accepted
```

### 2. Tell the user what is wrong

```php
use PublicProjects\RepublicaDominicanaCedulaDeIdentidadYElectoral\RepublicaDominicanaCedulaDeIdentidadYElectoral;
use PublicProjects\RepublicaDominicanaCedulaDeIdentidadYElectoral\ErrorKind;

$message = fn (ErrorKind $error): string => match ($error) {
    ErrorKind::Characters => 'This number contains characters that are not allowed.',
    ErrorKind::Length => 'This number has the wrong number of characters.',
    ErrorKind::Checksum => 'This number looks mistyped: its check digit does not match.',
    ErrorKind::Date => 'The date of birth in this number is not a real date.',
    ErrorKind::Structure => 'This number does not follow the issuing rules.',
};

$error = RepublicaDominicanaCedulaDeIdentidadYElectoral::validate('§01-1391820-5');
if ($error !== null) {
    echo $message($error), "\n";
}

// Prints:
// This number contains characters that are not allowed.
```

### 3. Keep the validated value

```php
use PublicProjects\RepublicaDominicanaCedulaDeIdentidadYElectoral\RepublicaDominicanaCedulaDeIdentidadYElectoral;

$id = RepublicaDominicanaCedulaDeIdentidadYElectoral::parse('001-1391820-5');
echo $id, "\n";
echo 'stored ', strlen($id->value()), " characters\n";

// Prints:
// 00113918205
// stored 11 characters
```

### 4. Normalize before storing

```php
use PublicProjects\RepublicaDominicanaCedulaDeIdentidadYElectoral\RepublicaDominicanaCedulaDeIdentidadYElectoral;

echo RepublicaDominicanaCedulaDeIdentidadYElectoral::compact('001-1391820-5'), "\n";

// Prints:
// 00113918205
```

### 5. Check many values at once

```php
use PublicProjects\RepublicaDominicanaCedulaDeIdentidadYElectoral\RepublicaDominicanaCedulaDeIdentidadYElectoral;

$inputs = ['001-1391820-5', '§01-1391820-5', ''];
$accepted = array_values(array_filter($inputs, RepublicaDominicanaCedulaDeIdentidadYElectoral::isValid(...)));
$problems = count($inputs) - count($accepted);
echo count($accepted), ' ', $problems, "\n";

// Prints:
// 1 2
```

### 6. Catch an invalid value

```php
use PublicProjects\RepublicaDominicanaCedulaDeIdentidadYElectoral\RepublicaDominicanaCedulaDeIdentidadYElectoral;
use PublicProjects\RepublicaDominicanaCedulaDeIdentidadYElectoral\IdentifierException;

try {
    RepublicaDominicanaCedulaDeIdentidadYElectoral::parse('§01-1391820-5');
} catch (IdentifierException $e) {
    echo $e->kind()->name, "\n";
    echo $e->getMessage(), "\n";
}
echo RepublicaDominicanaCedulaDeIdentidadYElectoral::tryParse('§01-1391820-5') === null ? 'null' : 'parsed', "\n";

// Prints:
// Characters
// characters that cannot appear in this identifier
// null
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `001-1391820-5` | `null` |
| `001-1391820-4` | `null` |
| `0011391820` | `ErrorKind::Length` |
| `§01-1391820-5` | `ErrorKind::Characters` |

## Format

Eleven digits, usually written 3-7-1 (001-1391820-5): a three-digit issuing office, a seven-digit sequence and a check digit computed with the Luhn algorithm over all eleven digits. A few early numbers fail the check and are still valid, so treat a Luhn failure as a warning, not a rejection.

## Validation rules

Eleven digits: a three-digit issuing office, a seven-digit sequence and a check digit. The check is a Luhn check over all eleven digits, but a few early numbers fail it and are still valid, so `validate` checks only the characters and the length; call `luhnCheckPasses` to apply the check as a warning.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind::Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§01-1391820-5` |
| `ErrorKind::Length` | too few or too many characters once separators are removed | `0011391820` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `RepublicaDominicanaCedulaDeIdentidadYElectoral::validate(string $value): ?ErrorKind` | Check a value; on failure, name the rule it broke. |
| `RepublicaDominicanaCedulaDeIdentidadYElectoral::isValid(string $value): bool` | Check a value when only yes or no matters. |
| `RepublicaDominicanaCedulaDeIdentidadYElectoral::compact(string $value): string` | The normalized form that is validated and stored. |
| `RepublicaDominicanaCedulaDeIdentidadYElectoral` | A validated value: `parse` (throws), `tryParse` (returns `null`), `value`, `__toString`, `equals`, `jsonSerialize`. |
| `ErrorKind` | A string-backed enum: `Characters`, `Length`, `Checksum`, `Date`, `Structure`; `description()` gives a fixed description. |
| `IdentifierException` | Thrown by `parse`; `kind()` names the rule. Extends `InvalidArgumentException`. |
| `RepublicaDominicanaCedulaDeIdentidadYElectoral::luhnCheckPasses(string $value): bool` | Advisory Luhn check; a failure does not make the value invalid. |

Every method takes a `string` under `declare(strict_types=1)`; a non-string is a `TypeError`, not invalid data. Full documentation is in the PHPDoc comments.

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the PHPDoc and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** `declare(strict_types=1)` in every file; checked by PHPStan at its highest level; the class is final and immutable.
- **Bytes, like Rust.** PHP strings are bytes, as Rust's are, so the validator reads them byte by byte with ASCII-only tests; no `mbstring` needed.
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
composer install
vendor/bin/phpunit   # unit tests, worked examples and the README examples
```

## References

- [Junta Central Electoral (República Dominicana)](https://es.wikipedia.org/wiki/Junta_Central_Electoral_(Rep%C3%BAblica_Dominicana))
- [Specification](spec/index.md)
- Lily Design System `republica-dominicana-cedula-de-identidad-y-electoral-input` and `republica-dominicana-cedula-de-identidad-y-electoral-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
