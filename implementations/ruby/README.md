# republica-dominicana-cedula-de-identidad-y-electoral-with-ruby

Validate the **Identity and Electoral Card** of **Dominican Republic** — Cédula de Identidad y Electoral (República Dominicana) — in Ruby.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Ruby twin of the Rust crate [`republica-dominicana-cedula-de-identidad-y-electoral`](https://github.com/publicprojects-io/republica-dominicana-cedula-de-identidad-y-electoral/tree/main/implementations/rust): same rules, same results.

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
gem install publicprojects-republica-dominicana-cedula-de-identidad-y-electoral
```

Or in a Gemfile:

```ruby
gem "publicprojects-republica-dominicana-cedula-de-identidad-y-electoral"
```

The gem needs Ruby 3.0 or later and has no dependencies. Load it with `require "publicprojects/republica_dominicana_cedula_de_identidad_y_electoral"`; everything lives in the module `PublicProjects::RepublicaDominicanaCedulaDeIdentidadYElectoral`, so gems of this family can be loaded together.

## Quick start

```ruby
require "publicprojects/republica_dominicana_cedula_de_identidad_y_electoral"

# A well-formed value passes.
PublicProjects::RepublicaDominicanaCedulaDeIdentidadYElectoral.validate("001-1391820-5") # => nil
PublicProjects::RepublicaDominicanaCedulaDeIdentidadYElectoral.valid?("001-1391820-5") # => true

# A malformed value fails with the rule it broke.
PublicProjects::RepublicaDominicanaCedulaDeIdentidadYElectoral.validate("§01-1391820-5") # => :characters
```

## Tutorial

### 1. Validate what the user typed

```ruby
require "publicprojects/republica_dominicana_cedula_de_identidad_y_electoral"

typed = "001-1391820-5"
PublicProjects::RepublicaDominicanaCedulaDeIdentidadYElectoral.validate(typed) # => nil
PublicProjects::RepublicaDominicanaCedulaDeIdentidadYElectoral.valid?(typed) # => true
```

### 2. Tell the user what is wrong

```ruby
require "publicprojects/republica_dominicana_cedula_de_identidad_y_electoral"

messages = {
  characters: "This number contains characters that are not allowed.",
  length: "This number has the wrong number of characters.",
  checksum: "This number looks mistyped: its check digit does not match.",
  date: "The date of birth in this number is not a real date.",
  structure: "This number does not follow the issuing rules."
}

error = PublicProjects::RepublicaDominicanaCedulaDeIdentidadYElectoral.validate("§01-1391820-5")
error # => :characters
messages.fetch(error) # => "This number contains characters that are not allowed."
```

### 3. Keep the validated value

```ruby
require "publicprojects/republica_dominicana_cedula_de_identidad_y_electoral"

number = PublicProjects::RepublicaDominicanaCedulaDeIdentidadYElectoral::Identifier.parse("001-1391820-5")
number.value # => "00113918205"
number.to_s # => "00113918205"
"stored #{number.value.length} characters" # => "stored 11 characters"
```

### 4. Normalize before storing

```ruby
require "publicprojects/republica_dominicana_cedula_de_identidad_y_electoral"

PublicProjects::RepublicaDominicanaCedulaDeIdentidadYElectoral.compact("001-1391820-5") # => "00113918205"
```

### 5. Check many values at once

```ruby
require "publicprojects/republica_dominicana_cedula_de_identidad_y_electoral"

inputs = ["001-1391820-5", "§01-1391820-5", ""]
inputs.select { |value| PublicProjects::RepublicaDominicanaCedulaDeIdentidadYElectoral.valid?(value) } # => ["001-1391820-5"]
inputs.count { |value| PublicProjects::RepublicaDominicanaCedulaDeIdentidadYElectoral.validate(value) } # => 2
```

### 6. Catch an invalid value

```ruby
require "publicprojects/republica_dominicana_cedula_de_identidad_y_electoral"

error =
  begin
    PublicProjects::RepublicaDominicanaCedulaDeIdentidadYElectoral::Identifier.parse("§01-1391820-5")
  rescue PublicProjects::RepublicaDominicanaCedulaDeIdentidadYElectoral::Error => e
    e
  end
error.kind # => :characters
error.message # => "characters that cannot appear in this identifier"
PublicProjects::RepublicaDominicanaCedulaDeIdentidadYElectoral.describe(:characters) # => "characters that cannot appear in this identifier"

PublicProjects::RepublicaDominicanaCedulaDeIdentidadYElectoral::Identifier.try_parse("§01-1391820-5") # => nil
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `001-1391820-5` | `nil` |
| `001-1391820-4` | `nil` |
| `0011391820` | `:length` |
| `§01-1391820-5` | `:characters` |

## Format

Eleven digits, usually written 3-7-1 (001-1391820-5): a three-digit issuing office, a seven-digit sequence and a check digit computed with the Luhn algorithm over all eleven digits. A few early numbers fail the check and are still valid, so treat a Luhn failure as a warning, not a rejection.

## Validation rules

Eleven digits: a three-digit issuing office, a seven-digit sequence and a check digit. The check is a Luhn check over all eleven digits, but a few early numbers fail it and are still valid, so `validate` checks only the characters and the length; call `luhn_check_passes` to apply the check as a warning.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `:characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§01-1391820-5` |
| `:length` | too few or too many characters once separators are removed | `0011391820` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `PublicProjects::RepublicaDominicanaCedulaDeIdentidadYElectoral.validate(value) -> Symbol or nil` | Check a value; on failure, name the rule it broke. |
| `PublicProjects::RepublicaDominicanaCedulaDeIdentidadYElectoral.valid?(value) -> true or false` | Check a value when only yes or no matters. |
| `PublicProjects::RepublicaDominicanaCedulaDeIdentidadYElectoral.compact(value) -> String` | The normalized form that is validated and stored. |
| `PublicProjects::RepublicaDominicanaCedulaDeIdentidadYElectoral.describe(kind) -> String` | A fixed description of an error kind. |
| `PublicProjects::RepublicaDominicanaCedulaDeIdentidadYElectoral::Identifier` | A validated, frozen value: `.parse(value)` or `.new(value)` (raise `Error`), `.try_parse(value)` (returns `nil`), `#value`, `#to_s`; `==`, `eql?`, `hash` and `<=>` use the compact form. |
| `PublicProjects::RepublicaDominicanaCedulaDeIdentidadYElectoral::Error` | Raised by `parse`; `#kind` names the rule (`:characters`, `:length`, `:checksum`, `:date`, `:structure`). Subclass of `ArgumentError`. |
| `PublicProjects::RepublicaDominicanaCedulaDeIdentidadYElectoral::KINDS` | The five error kinds, in order. |
| `PublicProjects::RepublicaDominicanaCedulaDeIdentidadYElectoral.luhn_check_passes(value) -> true or false` | An extra check published by the scheme; see its documentation. |

A value that is not a `String` is a programming error, not invalid data: every function raises `TypeError` for it. Input is read as UTF-8: a string in another encoding is converted, and invalid bytes never raise (they are reported as `:characters` like any other character outside the scheme). Full documentation is in the YARD comments (`yard doc`).

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the YARD documentation comments and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** Warning-free under `ruby -w`; frozen string literals; ASCII-only character tests (explicit ranges such as `[0-9]`, never `[[:digit:]]`, which accepts other scripts), as the Rust crate's byte tests.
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
rake test               # unit tests, worked examples and the README examples
ruby -wc lib/**/*.rb     # syntax and warnings
gem build *.gemspec
```

## References

- [Junta Central Electoral (República Dominicana)](https://es.wikipedia.org/wiki/Junta_Central_Electoral_(Rep%C3%BAblica_Dominicana))
- [Specification](spec/index.md)
- Lily Design System `republica-dominicana-cedula-de-identidad-y-electoral-input` and `republica-dominicana-cedula-de-identidad-y-electoral-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
