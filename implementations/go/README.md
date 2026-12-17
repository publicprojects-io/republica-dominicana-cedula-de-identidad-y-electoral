# republica-dominicana-cedula-de-identidad-y-electoral-with-go

Validate the **Identity and Electoral Card** of **Dominican Republic** — Cédula de Identidad y Electoral (República Dominicana) — in Go.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Go twin of the Rust crate [`republica-dominicana-cedula-de-identidad-y-electoral`](https://github.com/publicprojects-io/republica-dominicana-cedula-de-identidad-y-electoral/tree/main/implementations/rust): same rules, same results.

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
go get github.com/publicprojects-io/republica-dominicana-cedula-de-identidad-y-electoral/implementations/go
```

The module needs Go 1.22 or later. Import it as `republica_dominicana_cedula_de_identidad_y_electoral "github.com/publicprojects-io/republica-dominicana-cedula-de-identidad-y-electoral/implementations/go"`.

## Quick start

```go
// A well-formed value passes.
republica_dominicana_cedula_de_identidad_y_electoral.Validate("001-1391820-5") // nil
republica_dominicana_cedula_de_identidad_y_electoral.IsValid("001-1391820-5") // true

// A malformed value fails with the rule it broke.
errors.Is(republica_dominicana_cedula_de_identidad_y_electoral.Validate("§01-1391820-5"), republica_dominicana_cedula_de_identidad_y_electoral.Characters) // true
```

## Tutorial

### 1. Validate what the user typed

```go
package main

import (
	"fmt"

	republica_dominicana_cedula_de_identidad_y_electoral "github.com/publicprojects-io/republica-dominicana-cedula-de-identidad-y-electoral/implementations/go"
)

func main() {
	typed := "001-1391820-5"
	if err := republica_dominicana_cedula_de_identidad_y_electoral.Validate(typed); err == nil {
		// Accept the value.
		fmt.Println("accepted")
	}
	// Output:
	// accepted
}
```

### 2. Tell the user what is wrong

```go
package main

import (
	"errors"
	"fmt"

	republica_dominicana_cedula_de_identidad_y_electoral "github.com/publicprojects-io/republica-dominicana-cedula-de-identidad-y-electoral/implementations/go"
)

func main() {
	message := func(err error) string {
		switch {
		case errors.Is(err, republica_dominicana_cedula_de_identidad_y_electoral.Characters):
			return "This number contains characters that are not allowed."
		case errors.Is(err, republica_dominicana_cedula_de_identidad_y_electoral.Length):
			return "This number has the wrong number of characters."
		case errors.Is(err, republica_dominicana_cedula_de_identidad_y_electoral.Checksum):
			return "This number looks mistyped: its check digit does not match."
		case errors.Is(err, republica_dominicana_cedula_de_identidad_y_electoral.Date):
			return "The date of birth in this number is not a real date."
		case errors.Is(err, republica_dominicana_cedula_de_identidad_y_electoral.Structure):
			return "This number does not follow the issuing rules."
		}
		return "This number is not valid."
	}

	fmt.Println(message(republica_dominicana_cedula_de_identidad_y_electoral.Validate("§01-1391820-5")))
	// Output:
	// This number contains characters that are not allowed.
}
```

### 3. Keep the validated value

```go
package main

import (
	"fmt"

	republica_dominicana_cedula_de_identidad_y_electoral "github.com/publicprojects-io/republica-dominicana-cedula-de-identidad-y-electoral/implementations/go"
)

func main() {
	id, err := republica_dominicana_cedula_de_identidad_y_electoral.Parse("001-1391820-5")
	if err != nil {
		panic(err)
	}
	fmt.Println(id)
	fmt.Printf("stored %d characters\n", len(id.String()))
	// Output:
	// 00113918205
	// stored 11 characters
}
```

### 4. Normalize before storing

```go
package main

import (
	"fmt"

	republica_dominicana_cedula_de_identidad_y_electoral "github.com/publicprojects-io/republica-dominicana-cedula-de-identidad-y-electoral/implementations/go"
)

func main() {
	fmt.Println(republica_dominicana_cedula_de_identidad_y_electoral.Compact("001-1391820-5"))
	// Output:
	// 00113918205
}
```

### 5. Check many values at once

```go
package main

import (
	"fmt"

	republica_dominicana_cedula_de_identidad_y_electoral "github.com/publicprojects-io/republica-dominicana-cedula-de-identidad-y-electoral/implementations/go"
)

func main() {
	inputs := []string{"001-1391820-5", "§01-1391820-5", ""}
	var accepted []string
	problems := 0
	for _, value := range inputs {
		if republica_dominicana_cedula_de_identidad_y_electoral.IsValid(value) {
			accepted = append(accepted, value)
		} else {
			problems++
		}
	}
	fmt.Println(len(accepted), problems)
	// Output:
	// 1 2
}
```

### 6. Catch an invalid value

```go
package main

import (
	"errors"
	"fmt"

	republica_dominicana_cedula_de_identidad_y_electoral "github.com/publicprojects-io/republica-dominicana-cedula-de-identidad-y-electoral/implementations/go"
)

func main() {
	_, err := republica_dominicana_cedula_de_identidad_y_electoral.Parse("§01-1391820-5")
	var kind republica_dominicana_cedula_de_identidad_y_electoral.ErrorKind
	fmt.Println(errors.As(err, &kind), kind == republica_dominicana_cedula_de_identidad_y_electoral.Characters)
	fmt.Println(err)
	// Output:
	// true true
	// characters that cannot appear in this identifier
}
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `001-1391820-5` | `nil` |
| `001-1391820-4` | `nil` |
| `0011391820` | `republica_dominicana_cedula_de_identidad_y_electoral.Length` |
| `§01-1391820-5` | `republica_dominicana_cedula_de_identidad_y_electoral.Characters` |

## Format

Eleven digits, usually written 3-7-1 (001-1391820-5): a three-digit issuing office, a seven-digit sequence and a check digit computed with the Luhn algorithm over all eleven digits. A few early numbers fail the check and are still valid, so treat a Luhn failure as a warning, not a rejection.

## Validation rules

Eleven digits: a three-digit issuing office, a seven-digit sequence and a check digit. The check is a Luhn check over all eleven digits, but a few early numbers fail it and are still valid, so `validate` checks only the characters and the length; call `LuhnCheckPasses` to apply the check as a warning.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§01-1391820-5` |
| `Length` | too few or too many characters once separators are removed | `0011391820` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `Validate(value string) error` | Check a value; on failure, return the `ErrorKind` of the rule it broke. |
| `IsValid(value string) bool` | Check a value when only yes or no matters. |
| `Compact(value string) string` | The normalized form that is validated and stored. |
| `RepublicaDominicanaCedulaDeIdentidadYElectoral` | A validated value: `Parse` (returns an error), `String`, `MarshalText`, `UnmarshalText`; comparable with `==`. |
| `ErrorKind` | `Characters`, `Length`, `Checksum`, `Date`, `Structure`; implements `error`, so `errors.Is` and `errors.As` work. |
| `LuhnCheckPasses(value string) bool` | Advisory Luhn check; a failure does not make the value invalid. |

Every exported function is total over strings: none panics. Full documentation is in the Go doc comments (`go doc`).

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the Go doc comments and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** `go vet` clean; byte-level ASCII tests, as the Rust crate's.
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
go test ./...   # unit tests, worked examples and the README examples
go vet ./...
```

## References

- [Junta Central Electoral (República Dominicana)](https://es.wikipedia.org/wiki/Junta_Central_Electoral_(Rep%C3%BAblica_Dominicana))
- [Specification](spec/index.md)
- Lily Design System `republica-dominicana-cedula-de-identidad-y-electoral-input` and `republica-dominicana-cedula-de-identidad-y-electoral-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
