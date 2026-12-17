# ==== republica-dominicana-cedula-de-identidad-y-electoral
def _validate_compact(s: str) -> ErrorKind | None:
    # Format only: eleven digits. The Luhn check is not enforced here because some valid early
    # cédulas fail it; luhn_check_passes exposes it as an advisory check instead.
    return _check_digits(s, 11)


def luhn_check_passes(value: str) -> bool:
    """True when the cédula, separators ignored, passes the Luhn check. A failure is a warning,
    not a rejection: a few early numbers fail it and are still valid."""
    # Strip the dashes, then run the standard Luhn check over all eleven digits.
    return _luhn_valid(compact(value))
# TESTS
def test_luhn_is_advisory() -> None:
    # A number failing Luhn is still accepted by validate.
    expect("001-1391820-4", None)
    # The advisory check reports the Luhn failure.
    assert not luhn_check_passes("001-1391820-4")
    # The documented example passes, while empty or non-digit strings fail.
    assert luhn_check_passes("001-1391820-5")
    assert not luhn_check_passes("")
    assert not luhn_check_passes("001-1391820-A")


def test_covers_worked_cases() -> None:
    expect("0011391820", ErrorKind.LENGTH)
