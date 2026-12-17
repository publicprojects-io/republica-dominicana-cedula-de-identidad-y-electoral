# republica-dominicana-cedula-de-identidad-y-electoral-with-elixir

Validate the **Identity and Electoral Card** of **Dominican Republic** — Cédula de Identidad y Electoral (República Dominicana) — in Elixir.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Elixir twin of the Rust crate [`republica-dominicana-cedula-de-identidad-y-electoral`](https://github.com/publicprojects-io/republica-dominicana-cedula-de-identidad-y-electoral/tree/main/implementations/rust): same rules, same results.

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

Add the package to the dependencies in `mix.exs`:

```elixir
def deps do
  [
    {:republica_dominicana_cedula_de_identidad_y_electoral, "~> 0.1.0"}
  ]
end
```

The package needs Elixir 1.15 or later and has no dependencies. Its module is `PublicProjects.RepublicaDominicanaCedulaDeIdentidadYElectoral`.

## Quick start

```elixir
iex> alias PublicProjects.RepublicaDominicanaCedulaDeIdentidadYElectoral
iex> RepublicaDominicanaCedulaDeIdentidadYElectoral.validate("001-1391820-5")
:ok
iex> RepublicaDominicanaCedulaDeIdentidadYElectoral.valid?("001-1391820-5")
true
iex> RepublicaDominicanaCedulaDeIdentidadYElectoral.validate("§01-1391820-5")
{:error, :characters}
```

## Tutorial

### 1. Validate what the user typed

```elixir
iex> alias PublicProjects.RepublicaDominicanaCedulaDeIdentidadYElectoral
iex> typed = "001-1391820-5"
iex> RepublicaDominicanaCedulaDeIdentidadYElectoral.validate(typed)
:ok
iex> RepublicaDominicanaCedulaDeIdentidadYElectoral.valid?(typed)
true
```

### 2. Tell the user what is wrong

```elixir
iex> alias PublicProjects.RepublicaDominicanaCedulaDeIdentidadYElectoral
iex> message = fn
...>   :ok -> nil
...>   {:error, :characters} -> "This number contains characters that are not allowed."
...>   {:error, :length} -> "This number has the wrong number of characters."
...>   {:error, :checksum} -> "This number looks mistyped: its check digit does not match."
...>   {:error, :date} -> "The date of birth in this number is not a real date."
...>   {:error, :structure} -> "This number does not follow the issuing rules."
...> end
iex> message.(RepublicaDominicanaCedulaDeIdentidadYElectoral.validate("§01-1391820-5"))
"This number contains characters that are not allowed."
```

### 3. Keep the validated value

```elixir
iex> alias PublicProjects.RepublicaDominicanaCedulaDeIdentidadYElectoral
iex> {:ok, id} = RepublicaDominicanaCedulaDeIdentidadYElectoral.parse("001-1391820-5")
iex> to_string(id)
"00113918205"
iex> byte_size(to_string(id))
11
```

### 4. Normalize before storing

```elixir
iex> alias PublicProjects.RepublicaDominicanaCedulaDeIdentidadYElectoral
iex> RepublicaDominicanaCedulaDeIdentidadYElectoral.compact("001-1391820-5")
"00113918205"
```

### 5. Check many values at once

```elixir
iex> alias PublicProjects.RepublicaDominicanaCedulaDeIdentidadYElectoral
iex> Enum.split_with(["001-1391820-5", "§01-1391820-5", ""], &RepublicaDominicanaCedulaDeIdentidadYElectoral.valid?/1)
{["001-1391820-5"], ["§01-1391820-5", ""]}
```

### 6. Catch an invalid value

```elixir
iex> alias PublicProjects.RepublicaDominicanaCedulaDeIdentidadYElectoral
iex> RepublicaDominicanaCedulaDeIdentidadYElectoral.parse("§01-1391820-5")
{:error, :characters}
iex> RepublicaDominicanaCedulaDeIdentidadYElectoral.parse!("§01-1391820-5")
** (PublicProjects.RepublicaDominicanaCedulaDeIdentidadYElectoral.Error) characters that cannot appear in this identifier
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `001-1391820-5` | `:ok` |
| `001-1391820-4` | `:ok` |
| `0011391820` | `{:error, :length}` |
| `§01-1391820-5` | `{:error, :characters}` |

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
| `validate(value)` | Check a value: `:ok`, or `{:error, kind}` naming the rule it broke. |
| `valid?(value)` | Check a value when only yes or no matters. |
| `compact(value)` | The normalized form that is validated and stored. |
| `parse(value)` | `{:ok, %PublicProjects.RepublicaDominicanaCedulaDeIdentidadYElectoral{value: compact}}` or `{:error, kind}`. |
| `parse!(value)` | The validated `%PublicProjects.RepublicaDominicanaCedulaDeIdentidadYElectoral{}`, or raises `PublicProjects.RepublicaDominicanaCedulaDeIdentidadYElectoral.Error`. |
| `describe(kind)` | The fixed description of an error kind; it never contains any part of the input. |
| `%PublicProjects.RepublicaDominicanaCedulaDeIdentidadYElectoral{}` | A validated value in its compact form; `to_string/1` gives the compact form; two spellings of one identifier give equal structs. |
| `PublicProjects.RepublicaDominicanaCedulaDeIdentidadYElectoral.Error` | The exception raised by `parse!/1`; its `:kind` field is the rule broken. |
| kinds | `:characters`, `:length`, `:checksum`, `:date`, `:structure`. |
| `luhn_check_passes(value)` | Advisory Luhn check; a failure does not make the value invalid. |

Every public function accepts any binary and never raises for one (except `parse!/1`, on purpose); a non-binary argument is a `FunctionClauseError`. Full documentation is in the module's `@doc` attributes (`h PublicProjects.RepublicaDominicanaCedulaDeIdentidadYElectoral` in IEx).

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the `@doc` documentation and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** Compiles with `--warnings-as-errors` and is `mix format` clean; byte-level ASCII tests, as the Rust crate's.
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
mix test                          # unit tests, doctests, worked examples and the README examples
mix compile --warnings-as-errors
mix format --check-formatted
```

## References

- [Junta Central Electoral (República Dominicana)](https://es.wikipedia.org/wiki/Junta_Central_Electoral_(Rep%C3%BAblica_Dominicana))
- [Specification](spec/index.md)
- Lily Design System `republica-dominicana-cedula-de-identidad-y-electoral-input` and `republica-dominicana-cedula-de-identidad-y-electoral-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
