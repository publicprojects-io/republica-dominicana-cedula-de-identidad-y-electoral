// ==== republica-dominicana-cedula-de-identidad-y-electoral
// EXAMPLE: "001-1391820-5"
/// Eleven digits: a three-digit issuing office, a seven-digit sequence and a check digit. The
/// check is a Luhn check over all eleven digits, but a few early numbers fail it and are still
/// valid, so `validate` checks only the characters and the length; call [`luhn_check_passes`]
/// to apply the check as a warning.
fn validate_compact(s: &str) -> Result<(), E> {
    // Format only: eleven digits. The Luhn check is not enforced here because some valid early
    // cédulas fail it; luhn_check_passes exposes it as an advisory check instead.
    check_digits(s, &[11])
}
/// True when the cédula, separators ignored, passes the Luhn check. A failure is a warning,
/// not a rejection: a few early numbers fail it and are still valid.
///
/// ```
/// assert!(republica_dominicana_cedula_de_identidad_y_electoral::luhn_check_passes("001-1391820-5"));
/// ```
#[must_use]
pub fn luhn_check_passes(value: &str) -> bool {
    // Strip the dashes, then run the standard Luhn check over all eleven digits.
    luhn_valid(&compact(value))
}
// TESTS
#[test]
fn luhn_is_advisory() {
    // A number failing Luhn is still accepted by validate.
    assert_eq!(validate("001-1391820-4"), Ok(()));
    // The advisory check reports the Luhn failure.
    assert!(!luhn_check_passes("001-1391820-4"));
}

#[test]
fn covers_worked_cases() {
    assert_eq!(validate("0011391820"), Err(E::Length));
}
