---
title: "Algorithm: Identity and Electoral Card (Dominican Republic)"
identifier: republica-dominicana-cedula-de-identidad-y-electoral
version: 0.1.0
status: accepted
---

# Algorithm: Identity and Electoral Card (Dominican Republic)

This document defines `validate` and `compact` exactly. It is written from the reference
implementation, the Rust crate [`republica-dominicana-cedula-de-identidad-y-electoral`](https://github.com/publicprojects-io/republica-dominicana-cedula-de-identidad-y-electoral/tree/main/implementations/rust) (validator `republica-dominicana-cedula-de-identidad-y-electoral`), and
its comments; an implementation that follows it gives the same result as the Rust crate for every
input ([REQ-11](requirements.md#req-11)).

## Conventions

- Strings are sequences of characters (Unicode scalar values). `len(s)` is the number of
  **bytes** of the UTF-8 encoding of `s`; once a step has established that `s` is all ASCII,
  bytes and characters coincide. Where a length is measured before the ASCII check, the steps
  say so.
- Positions are 0-based. `s[i]` is the character at position `i`; `s[a..b]` is the characters
  at positions `a` to `b - 1`; `s[a..]` runs to the end.
- `report K` stops and returns the error kind `K`; `accept` stops and returns success. `x mod n`
  is the non-negative remainder. Integer arithmetic is exact unless a step says otherwise.
- `code(c)` is the code point of a character; `utf8(s)` is the sequence of bytes of the UTF-8
  encoding of `s`. Character tests are ASCII-only: a digit is `0`-`9`,
  an upper-case letter is `A`-`Z`, and no other Unicode digit or letter qualifies.
- Helpers called by name are defined in [Helpers](#helpers) at the end.

## Overview

```text
function validate(value):
    return validate_compact(compact(value))

function is_valid(value):
    return validate(value) is success
```

Normalization: `compact(value) = strip_separators(value)`: every space, full stop `.`, hyphen-minus `-` and solidus `/` is removed; nothing else is touched. See [strip_separators](#strip_separators).

Summary of the rules: Eleven digits: a three-digit issuing office, a seven-digit sequence and a check digit. The check is a Luhn check over all eleven digits, but a few early numbers fail it and are still valid, so `validate` checks only the characters and the length; call `luhn_check_passes` to apply the check as a warning.

The error kinds this identifier can report, in the order its rules first reach them:

1. `Characters`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `Length`: too few or too many characters once separators are removed.

## Steps

The input `s` is the compact form of the value (see [Normalization](format.md#normalization)).

`validate` checks the format only. The cédula's check digit is a Luhn check over all eleven
digits, but a few early numbers fail it and are still valid, so it is not enforced here; it is
offered as the advisory `luhn_check_passes` below.

1. **Characters and length.** Every character of `s` must be an ASCII digit, else report
   `Characters`; `len(s)` must be 11, else report `Length`. This is `check_digits(s, [11])`.
2. Accept.

## Pseudocode

```text
function validate_compact(s):
    check_digits(s, [11])                                      # Characters, Length
    accept
```

## Advisory check

`luhn_check_passes(value)` returns true when the value, normalized with the default rule
(`strip_separators`: remove spaces, dots, dashes and slashes), passes `luhn_valid`. It is a
warning only: it never affects `validate`, which accepts a number whether or not this check
passes. It takes the raw value, not the compact form, and does not check the length: it is
false for an empty or non-digit compact form, and may be true for digits of any length.

```text
function luhn_check_passes(value):
    return luhn_valid(strip_separators(value))
```

## Notes

- `001-1391820-5` passes both; `001-1391820-4` is accepted by `validate`, but
  `luhn_check_passes` returns false for it.
- Non-ASCII input fails step 1, so it is always `Characters`; so is the empty string.

## Helpers

The shared helpers this algorithm uses, with the same names and meaning as in the reference
implementation.

### strip_separators

`strip_separators(value) -> string`

The value with every space (U+0020), full stop `.`, hyphen-minus `-` and solidus `/` removed. Every
other character, including other whitespace and non-ASCII characters, is kept in order.

```text
function strip_separators(value):
    out = ""
    for each character c of value:
        if c is not one of ' ', '.', '-', '/':
            out = out + c
    return out
```

### is_digits

`is_digits(s) -> boolean`

True when `s` is non-empty and every character is an ASCII digit `0`-`9`.

```text
function is_digits(s):
    return len(s) > 0 and every character of s is in '0'..'9'
```

### check_digits

`check_digits(s, lengths) -> success or error`

Reports `Characters` unless `is_digits(s)` (so the empty string and any non-ASCII character
report `Characters`), then `Length` unless `len(s)` is one of `lengths`. Because the character
test comes first, the length is only ever measured on an all-ASCII string.

```text
function check_digits(s, lengths):
    if not is_digits(s):
        report Characters
    if len(s) is not in lengths:
        report Length
    succeed
```

### luhn_valid

`luhn_valid(digits) -> boolean`

True when `digits` (check digit last) passes the Luhn check (ISO/IEC 7812-1). False when
`digits` is not all ASCII digits or is empty.

```text
function luhn_valid(digits):
    if not is_digits(digits):
        return false
    sum = 0
    for i, c in enumerate(reverse(digits)):       # i = 0 for the last (check) digit
        d = code(c) - code('0')
        if i is odd:
            d = d * 2
            if d > 9: d = d - 9
        sum = sum + d
    return sum mod 10 == 0
```

## Source

The reference implementation is section `republica-dominicana-cedula-de-identidad-y-electoral` of `generator/defs/republica-dominicana-cedula-de-identidad-y-electoral/defs/rust.rs` in the Rust
generator, emitted as the crate [`republica-dominicana-cedula-de-identidad-y-electoral`](https://github.com/publicprojects-io/republica-dominicana-cedula-de-identidad-y-electoral/tree/main/implementations/rust).
