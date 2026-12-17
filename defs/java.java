// ==== republica-dominicana-cedula-de-identidad-y-electoral
private static ErrorKind validateCompact(String s) {
    // Format only: eleven digits. The Luhn check is not enforced here because some valid early
    // cédulas fail it; luhnCheckPasses exposes it as an advisory check instead.
    return checkDigits(s, 11);
}
/**
 * True when the cédula, separators ignored, passes the Luhn check. A failure is a warning,
 * not a rejection: a few early numbers fail it and are still valid.
 *
 * <pre>{@code
 * boolean passes = luhnCheckPasses("001-1391820-5"); // true
 * }</pre>
 *
 * @param value the cédula, with or without separators
 * @return true when the eleven digits pass the Luhn check
 */
public static boolean luhnCheckPasses(String value) {
    // Strip the dashes, then run the standard Luhn check over all eleven digits.
    return luhnValid(compact(value));
}
// TESTS
@Test
void luhnIsAdvisory() {
    // A number failing Luhn is still accepted by validate.
    expect("001-1391820-4", null);
    // The advisory check reports the Luhn failure.
    assertFalse(luhnCheckPasses("001-1391820-4"));
    // The documented example passes, while empty or non-digit strings fail.
    assertTrue(luhnCheckPasses("001-1391820-5"));
    assertFalse(luhnCheckPasses(""));
    assertFalse(luhnCheckPasses("001-1391820-A"));
    assertThrows(NullPointerException.class, () -> luhnCheckPasses(null));
}

@Test
void coversWorkedCases() {
    expect("0011391820", ErrorKind.LENGTH);
}
