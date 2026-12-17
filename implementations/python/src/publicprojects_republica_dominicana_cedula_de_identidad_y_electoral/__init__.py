"""
Validate the Identity and Electoral Card of Dominican Republic (Cédula de Identidad y Electoral).

Eleven digits, usually written 3-7-1 (001-1391820-5): a three-digit issuing office, a seven-digit
sequence and a check digit computed with the Luhn algorithm over all eleven digits. A few early
numbers fail the check and are still valid, so treat a Luhn failure as a warning, not a rejection.

Eleven digits: a three-digit issuing office, a seven-digit sequence and a check digit. The check is
a Luhn check over all eleven digits, but a few early numbers fail it and are still valid, so
`validate` checks only the characters and the length; call `luhn_check_passes` to apply the check as
a warning.

The rules are tried in order and the first one broken is reported:

- ``CHARACTERS``: a character outside the identifier's alphabet, such as a letter where only digits
  belong, a lower-case letter, or a symbol.
- ``LENGTH``: too few or too many characters once separators are removed.

Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
that passes is well formed; it does not prove that the identifier was issued.

Example::

    from publicprojects_republica_dominicana_cedula_de_identidad_y_electoral import (
        RepublicaDominicanaCedulaDeIdentidadYElectoral,
        validate,
    )

    validate("001-1391820-5")  # None
    number = RepublicaDominicanaCedulaDeIdentidadYElectoral.parse("001-1391820-5")
    number.value  # "00113918205"

This package is the Python twin of the Rust crate
republica-dominicana-cedula-de-identidad-y-electoral: same rules, same error kinds, same worked
examples. The contract is in spec/index.md.
"""

from __future__ import annotations

import enum
import functools
from typing import final

__all__ = [
    "ErrorKind",
    "IdentifierError",
    "RepublicaDominicanaCedulaDeIdentidadYElectoral",
    "compact",
    "is_valid",
    "luhn_check_passes",
    "validate",
]

__version__ = "0.1.0"


class ErrorKind(enum.Enum):
    """
    Why an identifier failed validation: which rule it broke.

    :func:`validate` reports the first rule broken. The members are the same in every
    identifier package of this family, and match the Rust crates' ``Error`` variants; a
    member's value is the Rust variant name. A member carries no part of the rejected input,
    so it is safe to log.
    """

    #: Characters that cannot appear in this identifier. For this identifier: a character outside
    #: the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or
    #: a symbol.
    CHARACTERS = "Characters"

    #: The wrong number of characters. For this identifier: too few or too many characters once
    #: separators are removed.
    LENGTH = "Length"

    #: The check digit or check letter does not match. Never reported by this identifier; it exists
    #: so that every identifier package has the same error kinds.
    CHECKSUM = "Checksum"

    #: An embedded date of birth that is not a real calendar date. Never reported by this
    #: identifier; it exists so that every identifier package has the same error kinds.
    DATE = "Date"

    #: Another structural rule of the scheme (an unassigned prefix, a reserved block, an impossible
    #: serial). Never reported by this identifier; it exists so that every identifier package has
    #: the same error kinds.
    STRUCTURE = "Structure"

    @property
    def description(self) -> str:
        """
        A short lower-case description of the rule, the same text as the Rust crate's
        ``Display``. It never contains any part of the input.
        """
        return _DESCRIPTIONS[self]


_DESCRIPTIONS: dict[ErrorKind, str] = {
    ErrorKind.CHARACTERS: "characters that cannot appear in this identifier",
    ErrorKind.LENGTH: "the wrong number of characters",
    ErrorKind.CHECKSUM: "the check digit or check letter does not match",
    ErrorKind.DATE: "an embedded date that is not a real calendar date",
    ErrorKind.STRUCTURE: "a structural rule of the scheme is broken",
}


class IdentifierError(ValueError):
    """
    Raised by :meth:`RepublicaDominicanaCedulaDeIdentidadYElectoral.parse` for a value that
    :func:`validate` rejects.

    Its :attr:`kind` names the rule broken and its message is that rule's
    :attr:`ErrorKind.description`; neither contains any part of the input, so it is safe to log.
    """

    kind: ErrorKind
    """The rule the value broke."""

    def __init__(self, kind: ErrorKind) -> None:
        super().__init__(kind.description)
        self.kind = kind

    def __reduce__(self) -> tuple[type[IdentifierError], tuple[ErrorKind]]:
        return (IdentifierError, (self.kind,))


def _require_str(value: object) -> None:
    """Raise TypeError for a value that is not a string, without echoing the value."""
    if not isinstance(value, str):
        raise TypeError(f"expected str, got {type(value).__name__}")


def validate(value: str) -> ErrorKind | None:
    """
    Validate a Identity and Electoral Card (Dominican Republic). The value is first reduced to its
    compact form; the rules then run in order and the first one broken is returned.

    Returns None when every rule passes. A passing value is well formed; it is not proof that
    the identifier was issued.

    :raises TypeError: if ``value`` is not a ``str``.
    """
    _require_str(value)
    # Separators are removed first, then the identifier's own rules run on what remains.
    return _validate_compact(_compact_unchecked(value))


def is_valid(value: str) -> bool:
    """
    True when :func:`validate` accepts the identifier.

    :raises TypeError: if ``value`` is not a ``str``.
    """
    return validate(value) is None


def compact(value: str) -> str:
    """
    The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.

    :func:`validate` calls this first, and :class:`RepublicaDominicanaCedulaDeIdentidadYElectoral`
    stores its result. It never fails on a string: validation, not normalization, decides whether a
    value is acceptable. Applying it twice gives the same result as applying it once.

    :raises TypeError: if ``value`` is not a ``str``.
    """
    _require_str(value)
    return _compact_unchecked(value)


@final
@functools.total_ordering
class RepublicaDominicanaCedulaDeIdentidadYElectoral:
    """
    A Identity and Electoral Card (Dominican Republic) that has passed validate, held in its compact
    form.

    Eleven digits: a three-digit issuing office, a seven-digit sequence and a check digit. The check
    is a Luhn check over all eleven digits, but a few early numbers fail it and are still valid, so
    `validate` checks only the characters and the length; call `luhn_check_passes` to apply the
    check as a warning.

    Constructing one validates first (``RepublicaDominicanaCedulaDeIdentidadYElectoral(value)`` and
    :meth:`parse` raise :class:`IdentifierError`; :meth:`try_parse` returns None), so holding one
    proves the value is well formed. Instances are immutable. Equality, hashing and ordering use the
    compact form, so two spellings of the same identifier are equal.
    """

    __slots__ = ("_value",)

    _value: str

    def __init__(self, value: str) -> None:
        """
        Validate ``value`` and keep its compact form.

        :raises IdentifierError: naming the first rule broken.
        :raises TypeError: if ``value`` is not a ``str``.
        """
        kind = validate(value)
        if kind is not None:
            raise IdentifierError(kind)
        object.__setattr__(self, "_value", _compact_unchecked(value))

    @classmethod
    def parse(cls, value: str) -> RepublicaDominicanaCedulaDeIdentidadYElectoral:
        """
        Validate the identifier and keep its compact form.

        :raises IdentifierError: naming the first rule broken.
        :raises TypeError: if ``value`` is not a ``str``.
        """
        return cls(value)

    @classmethod
    def try_parse(cls, value: str) -> RepublicaDominicanaCedulaDeIdentidadYElectoral | None:
        """
        Like :meth:`parse`, but return None instead of raising for an invalid value.

        :raises TypeError: if ``value`` is not a ``str``.
        """
        return cls(value) if is_valid(value) else None

    @property
    def value(self) -> str:
        """The identifier in its compact form."""
        return self._value

    def __str__(self) -> str:
        """The compact form, without separators."""
        return self._value

    def __repr__(self) -> str:
        return f"RepublicaDominicanaCedulaDeIdentidadYElectoral({self._value!r})"

    def __eq__(self, other: object) -> bool:
        """True when both hold the same compact form."""
        if not isinstance(other, RepublicaDominicanaCedulaDeIdentidadYElectoral):
            return NotImplemented
        return self._value == other._value

    def __lt__(self, other: object) -> bool:
        """Orders by the compact form."""
        if not isinstance(other, RepublicaDominicanaCedulaDeIdentidadYElectoral):
            return NotImplemented
        return self._value < other._value

    def __hash__(self) -> int:
        return hash(self._value)

    def __setattr__(self, name: str, value: object) -> None:
        raise AttributeError("RepublicaDominicanaCedulaDeIdentidadYElectoral is immutable")

    def __delattr__(self, name: str) -> None:
        raise AttributeError("RepublicaDominicanaCedulaDeIdentidadYElectoral is immutable")

    def __reduce__(self) -> tuple[type[RepublicaDominicanaCedulaDeIdentidadYElectoral], tuple[str]]:
        return (RepublicaDominicanaCedulaDeIdentidadYElectoral, (self._value,))


# ---------------------------------------------------------------------------------------------
# The validator. It receives the compact form and applies the scheme's rules in order,
# returning the first rule broken, or None when every rule passes. It returns exactly what the
# Rust crate's validator returns for the same input.


def _validate_compact(s: str) -> ErrorKind | None:
    # Format only: eleven digits. The Luhn check is not enforced here because some valid early
    # cédulas fail it; luhn_check_passes exposes it as an advisory check instead.
    return _check_digits(s, 11)


def luhn_check_passes(value: str) -> bool:
    """True when the cédula, separators ignored, passes the Luhn check. A failure is a warning,
    not a rejection: a few early numbers fail it and are still valid."""
    # Strip the dashes, then run the standard Luhn check over all eleven digits.
    return _luhn_valid(compact(value))


def _compact_unchecked(value: str) -> str:
    """Separators removed; see compact."""
    return _strip_separators(value)


# ---------------------------------------------------------------------------------------------
# Private helpers. Each identifier package carries its own copy of the helpers it uses, so the
# packages share no code and have no dependencies.


def _strip_separators(value: str) -> str:
    """The identifier with its separators (space, dot, dash, slash) removed; nothing else is
    touched."""
    return "".join(c for c in value if c not in " .-/")


def _is_digits(s: str) -> bool:
    """True when ``s`` is non-empty and every character is an ASCII digit."""
    return s != "" and all("0" <= c <= "9" for c in s)


def _check_digits(s: str, *lengths: int) -> ErrorKind | None:
    """Every character a digit (else ``CHARACTERS``), and one of the allowed lengths (else
    ``LENGTH``); None when both hold."""
    if not _is_digits(s):
        return ErrorKind.CHARACTERS
    if len(s) not in lengths:
        return ErrorKind.LENGTH
    return None


def _luhn_valid(digits: str) -> bool:
    """True when ``digits`` (check digit last) passes the Luhn check (ISO/IEC 7812-1)."""
    if not _is_digits(digits):
        return False
    total = 0
    for i, c in enumerate(reversed(digits)):
        d = ord(c) - 48
        if i % 2 == 1:
            d *= 2
            if d > 9:
                d -= 9
        total += d
    return total % 10 == 0
