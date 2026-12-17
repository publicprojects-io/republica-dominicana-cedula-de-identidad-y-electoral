# republica-dominicana-cedula-de-identidad-y-electoral-with-c

Validate the **Identity and Electoral Card** of **Dominican Republic** — Cédula de Identidad y Electoral (República Dominicana) — in C.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C twin of the Rust crate [`republica-dominicana-cedula-de-identidad-y-electoral`](https://github.com/publicprojects-io/republica-dominicana-cedula-de-identidad-y-electoral/tree/main/implementations/rust): same rules, same results.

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

Copy `include/republica_dominicana_cedula_de_identidad_y_electoral.h` and `src/republica_dominicana_cedula_de_identidad_y_electoral.c` into your project, or build the static library:

```sh
make            # build/librepublica_dominicana_cedula_de_identidad_y_electoral.a
make test       # unit tests, worked examples, README examples, and a sanitizer run
```

or with CMake:

```sh
cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
```

The library needs a C11 compiler and nothing else: no allocation in the common case, no global state, no locale. Include it as `#include "republica_dominicana_cedula_de_identidad_y_electoral.h"`.

## Quick start

```c
#include "republica_dominicana_cedula_de_identidad_y_electoral.h"

/* A well-formed value passes. */
republica_dominicana_cedula_de_identidad_y_electoral_validate("001-1391820-5"); /* REPUBLICA_DOMINICANA_CEDULA_DE_IDENTIDAD_Y_ELECTORAL_OK */
republica_dominicana_cedula_de_identidad_y_electoral_is_valid("001-1391820-5"); /* true */

/* A malformed value fails with the rule it broke. */
republica_dominicana_cedula_de_identidad_y_electoral_validate("§01-1391820-5"); /* REPUBLICA_DOMINICANA_CEDULA_DE_IDENTIDAD_Y_ELECTORAL_CHARACTERS */
```

## Tutorial

### 1. Validate what the user typed

```c
#include <assert.h>
#include "republica_dominicana_cedula_de_identidad_y_electoral.h"

void example_validate(void) {
    const char *typed = "001-1391820-5";
    if (republica_dominicana_cedula_de_identidad_y_electoral_validate(typed) == REPUBLICA_DOMINICANA_CEDULA_DE_IDENTIDAD_Y_ELECTORAL_OK) {
        /* Accept the value. */
    }
    assert(republica_dominicana_cedula_de_identidad_y_electoral_is_valid(typed));
}
```

### 2. Tell the user what is wrong

```c
#include <assert.h>
#include <string.h>
#include "republica_dominicana_cedula_de_identidad_y_electoral.h"

static const char *message(republica_dominicana_cedula_de_identidad_y_electoral_result result) {
    switch (result) {
    case REPUBLICA_DOMINICANA_CEDULA_DE_IDENTIDAD_Y_ELECTORAL_OK:
        return "";
    case REPUBLICA_DOMINICANA_CEDULA_DE_IDENTIDAD_Y_ELECTORAL_CHARACTERS:
        return "This number contains characters that are not allowed.";
    case REPUBLICA_DOMINICANA_CEDULA_DE_IDENTIDAD_Y_ELECTORAL_LENGTH:
        return "This number has the wrong number of characters.";
    case REPUBLICA_DOMINICANA_CEDULA_DE_IDENTIDAD_Y_ELECTORAL_CHECKSUM:
        return "This number looks mistyped: its check digit does not match.";
    case REPUBLICA_DOMINICANA_CEDULA_DE_IDENTIDAD_Y_ELECTORAL_DATE:
        return "The date of birth in this number is not a real date.";
    case REPUBLICA_DOMINICANA_CEDULA_DE_IDENTIDAD_Y_ELECTORAL_STRUCTURE:
        return "This number does not follow the issuing rules.";
    }
    return "This number is not valid.";
}

void example_message(void) {
    assert(strcmp(message(republica_dominicana_cedula_de_identidad_y_electoral_validate("§01-1391820-5")), "This number contains characters that are not allowed.") == 0);
}
```

### 3. Keep the validated value

```c
#include <assert.h>
#include <string.h>
#include "republica_dominicana_cedula_de_identidad_y_electoral.h"

void example_parse(void) {
    republica_dominicana_cedula_de_identidad_y_electoral_value id;
    if (republica_dominicana_cedula_de_identidad_y_electoral_parse("001-1391820-5", &id) == REPUBLICA_DOMINICANA_CEDULA_DE_IDENTIDAD_Y_ELECTORAL_OK) {
        /* id.compact holds the compact form, ready to store. */
        assert(strcmp(id.compact, "00113918205") == 0);
    }
}
```

### 4. Normalize before storing

```c
#include <assert.h>
#include <string.h>
#include "republica_dominicana_cedula_de_identidad_y_electoral.h"

void example_compact(void) {
    char out[64];
    /* Returns the length the compact form needs, like snprintf. */
    size_t needed = republica_dominicana_cedula_de_identidad_y_electoral_compact("001-1391820-5", out, sizeof out);
    assert(needed < sizeof out);
    assert(strcmp(out, "00113918205") == 0);
}
```

### 5. Check many values at once

```c
#include <assert.h>
#include "republica_dominicana_cedula_de_identidad_y_electoral.h"

void example_many(void) {
    const char *inputs[] = {"001-1391820-5", "§01-1391820-5", ""};
    size_t accepted = 0;
    size_t problems = 0;
    for (size_t i = 0; i < sizeof inputs / sizeof inputs[0]; i++) {
        if (republica_dominicana_cedula_de_identidad_y_electoral_is_valid(inputs[i])) {
            accepted++;
        } else {
            problems++;
        }
    }
    assert(accepted == 1 && problems == 2);
}
```

### 6. Describe an invalid value

```c
#include <assert.h>
#include <string.h>
#include "republica_dominicana_cedula_de_identidad_y_electoral.h"

void example_describe(void) {
    republica_dominicana_cedula_de_identidad_y_electoral_result result = republica_dominicana_cedula_de_identidad_y_electoral_validate("§01-1391820-5");
    assert(result == REPUBLICA_DOMINICANA_CEDULA_DE_IDENTIDAD_Y_ELECTORAL_CHARACTERS);
    /* The description names the rule; it never contains any part of the input. */
    assert(strcmp(republica_dominicana_cedula_de_identidad_y_electoral_describe(result), "characters that cannot appear in this identifier") == 0);
}
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `001-1391820-5` | `REPUBLICA_DOMINICANA_CEDULA_DE_IDENTIDAD_Y_ELECTORAL_OK` |
| `001-1391820-4` | `REPUBLICA_DOMINICANA_CEDULA_DE_IDENTIDAD_Y_ELECTORAL_OK` |
| `0011391820` | `REPUBLICA_DOMINICANA_CEDULA_DE_IDENTIDAD_Y_ELECTORAL_LENGTH` |
| `§01-1391820-5` | `REPUBLICA_DOMINICANA_CEDULA_DE_IDENTIDAD_Y_ELECTORAL_CHARACTERS` |

## Format

Eleven digits, usually written 3-7-1 (001-1391820-5): a three-digit issuing office, a seven-digit sequence and a check digit computed with the Luhn algorithm over all eleven digits. A few early numbers fail the check and are still valid, so treat a Luhn failure as a warning, not a rejection.

## Validation rules

Eleven digits: a three-digit issuing office, a seven-digit sequence and a check digit. The check is a Luhn check over all eleven digits, but a few early numbers fail it and are still valid, so `validate` checks only the characters and the length; call `republica_dominicana_cedula_de_identidad_y_electoral_luhn_check_passes` to apply the check as a warning.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `REPUBLICA_DOMINICANA_CEDULA_DE_IDENTIDAD_Y_ELECTORAL_CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§01-1391820-5` |
| `REPUBLICA_DOMINICANA_CEDULA_DE_IDENTIDAD_Y_ELECTORAL_LENGTH` | too few or too many characters once separators are removed | `0011391820` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `republica_dominicana_cedula_de_identidad_y_electoral_result republica_dominicana_cedula_de_identidad_y_electoral_validate(const char *value)` | Check a value: `REPUBLICA_DOMINICANA_CEDULA_DE_IDENTIDAD_Y_ELECTORAL_OK`, or the kind of the first rule it broke. |
| `bool republica_dominicana_cedula_de_identidad_y_electoral_is_valid(const char *value)` | Check a value when only yes or no matters. |
| `size_t republica_dominicana_cedula_de_identidad_y_electoral_compact(const char *value, char *out, size_t out_size)` | Write the normalized form that is validated and stored; returns the length it needs, like `snprintf`. |
| `republica_dominicana_cedula_de_identidad_y_electoral_validate_n`, `republica_dominicana_cedula_de_identidad_y_electoral_is_valid_n`, `republica_dominicana_cedula_de_identidad_y_electoral_compact_n` | The same, for a string given by pointer and length (which may hold NUL bytes). |
| `republica_dominicana_cedula_de_identidad_y_electoral_result republica_dominicana_cedula_de_identidad_y_electoral_parse(const char *value, republica_dominicana_cedula_de_identidad_y_electoral_value *out)` | Validate and keep the compact form in a `republica_dominicana_cedula_de_identidad_y_electoral_value`. |
| `const char *republica_dominicana_cedula_de_identidad_y_electoral_describe(republica_dominicana_cedula_de_identidad_y_electoral_result result)` | A short description of the rule, which never contains any part of the input. |
| `republica_dominicana_cedula_de_identidad_y_electoral_result` | `REPUBLICA_DOMINICANA_CEDULA_DE_IDENTIDAD_Y_ELECTORAL_OK` (0), `REPUBLICA_DOMINICANA_CEDULA_DE_IDENTIDAD_Y_ELECTORAL_CHARACTERS`, `REPUBLICA_DOMINICANA_CEDULA_DE_IDENTIDAD_Y_ELECTORAL_LENGTH`, `REPUBLICA_DOMINICANA_CEDULA_DE_IDENTIDAD_Y_ELECTORAL_CHECKSUM`, `REPUBLICA_DOMINICANA_CEDULA_DE_IDENTIDAD_Y_ELECTORAL_DATE`, `REPUBLICA_DOMINICANA_CEDULA_DE_IDENTIDAD_Y_ELECTORAL_STRUCTURE`. |
| `bool republica_dominicana_cedula_de_identidad_y_electoral_luhn_check_passes_n(const char *value, size_t length)` | See its documentation in the header. |
| `bool republica_dominicana_cedula_de_identidad_y_electoral_luhn_check_passes(const char *value)` | See its documentation in the header. |

Every function is total over NUL-terminated strings, of any length and any bytes, and never reads or writes out of bounds. A `NULL` value is rejected as `REPUBLICA_DOMINICANA_CEDULA_DE_IDENTIDAD_Y_ELECTORAL_CHARACTERS` (and compacts to the empty string). Every public symbol starts with `republica_dominicana_cedula_de_identidad_y_electoral_` or `REPUBLICA_DOMINICANA_CEDULA_DE_IDENTIDAD_Y_ELECTORAL_`, so this library links together with the other libraries of its family. Full documentation is in the Doxygen comments of `include/republica_dominicana_cedula_de_identidad_y_electoral.h`.

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the Doxygen comments and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** Built with `-std=c11 -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion`, and tested under AddressSanitizer and UndefinedBehaviorSanitizer; byte-level ASCII tests, as the Rust crate's.
- **No allocation in the common case.** The compact form is built in a 256-byte stack buffer; only a compact form longer than that (far beyond any identifier) is built on the heap, so even a very long string gets exactly the Rust crate's answer.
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
make test    # unit tests, worked examples, README examples, sanitizer run
make clean
```

## References

- [Junta Central Electoral (República Dominicana)](https://es.wikipedia.org/wiki/Junta_Central_Electoral_(Rep%C3%BAblica_Dominicana))
- [Specification](spec/index.md)
- Lily Design System `republica-dominicana-cedula-de-identidad-y-electoral-input` and `republica-dominicana-cedula-de-identidad-y-electoral-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
