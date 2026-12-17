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
