"""The README's code examples, run as tests so that the README cannot drift from the code.

Generated from the same snippets as the README.
"""

from __future__ import annotations

from publicprojects_republica_dominicana_cedula_de_identidad_y_electoral import (
    ErrorKind,
    IdentifierError,
    RepublicaDominicanaCedulaDeIdentidadYElectoral,
    compact,
    is_valid,
    validate,
)


def test_tutorial_1() -> None:
    """README: 1. Validate what the user typed"""
    typed = "001-1391820-5"
    if validate(typed) is None:
        # Accept the value.
        pass
    assert is_valid(typed)


def test_tutorial_2() -> None:
    """README: 2. Tell the user what is wrong"""
    messages = {
        ErrorKind.CHARACTERS: "This number contains characters that are not allowed.",
        ErrorKind.LENGTH: "This number has the wrong number of characters.",
        ErrorKind.CHECKSUM: "This number looks mistyped: its check digit does not match.",
        ErrorKind.DATE: "The date of birth in this number is not a real date.",
        ErrorKind.STRUCTURE: "This number does not follow the issuing rules.",
    }

    error = validate("\u00a701-1391820-5")
    assert error is not None
    assert messages[error] == "This number contains characters that are not allowed."


def test_tutorial_3() -> None:
    """README: 3. Keep the validated value"""
    number = RepublicaDominicanaCedulaDeIdentidadYElectoral.parse("001-1391820-5")
    assert number.value == "00113918205"
    assert str(number) == "00113918205"
    assert f"stored {len(number.value)} characters" == "stored 11 characters"


def test_tutorial_4() -> None:
    """README: 4. Normalize before storing"""
    assert compact("001-1391820-5") == "00113918205"


def test_tutorial_5() -> None:
    """README: 5. Check many values at once"""
    inputs = ["001-1391820-5", "\u00a701-1391820-5", ""]
    accepted = [value for value in inputs if is_valid(value)]
    assert accepted == ["001-1391820-5"]

    problems = sum(1 for value in inputs if validate(value) is not None)
    assert problems == 2


def test_tutorial_6() -> None:
    """README: 6. Catch an invalid value"""
    try:
        RepublicaDominicanaCedulaDeIdentidadYElectoral.parse("\u00a701-1391820-5")
    except IdentifierError as error:
        assert error.kind is ErrorKind.CHARACTERS
        assert str(error) == ErrorKind.CHARACTERS.description
    else:
        raise AssertionError("expected IdentifierError")

    assert RepublicaDominicanaCedulaDeIdentidadYElectoral.try_parse("\u00a701-1391820-5") is None
