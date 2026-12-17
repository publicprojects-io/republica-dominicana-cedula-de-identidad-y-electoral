// ==== republica-dominicana-cedula-de-identidad-y-electoral
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Format only: eleven digits. The Luhn check is not enforced here because some valid early
    // cédulas fail it; luhn_check_passes exposes it as an advisory check instead.
    return check_digits(s, {11});
}
// PUBLIC
/// @brief True when the cédula, separators ignored, passes the Luhn check.
///
/// A failure is a warning, not a rejection: a few early numbers fail it and are still valid,
/// so validate() checks only the characters and the length.
///
/// @code
/// luhn_check_passes("001-1391820-5");  // true
/// @endcode
///
/// @param value the cédula as typed or stored, with or without separators
/// @return whether the digits pass the Luhn check
[[nodiscard]] inline bool luhn_check_passes(std::string_view value) {
    // Strip the dashes, then run the standard Luhn check over all eleven digits.
    return detail::luhn_valid(detail::compact_unchecked(value));
}
// TESTS
void test_luhn_is_advisory() {
    // A number failing Luhn is still accepted by validate.
    expect("001-1391820-4", std::nullopt);
    // The advisory check reports the Luhn failure.
    CHECK(!luhn_check_passes("001-1391820-4"));
    // The documented example passes.
    CHECK(luhn_check_passes("001-1391820-5"));
}

void test_covers_worked_cases() {
    expect("0011391820", error_kind::length);
}
