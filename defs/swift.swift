// ==== republica-dominicana-cedula-de-identidad-y-electoral
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // Format only: eleven digits. The Luhn check is not enforced here because some valid early
    // cédulas fail it; luhnCheckPasses exposes it as an advisory check instead.
    checkDigits(s, 11)
}
extension __TYPE__ {
    /// Whether the cédula, separators ignored, passes the Luhn check. A failure is a warning,
    /// not a rejection: a few early numbers fail it and are still valid.
    ///
    /// ```swift
    /// __TYPE__.luhnCheckPasses("001-1391820-5") // true
    /// ```
    ///
    /// - Parameter value: The cédula as typed, with or without separators.
    /// - Returns: `true` when its compact form is all digits and passes the Luhn check.
    public static func luhnCheckPasses(_ value: String) -> Bool {
        // Strip the dashes, then run the standard Luhn check over all eleven digits.
        luhnValid(compactUnchecked(Array(value.utf8)))
    }
}
// TESTS
func testLuhnIsAdvisory() {
    // A number failing Luhn is still accepted by validate.
    expect("001-1391820-4", nil)
    // The advisory check reports the Luhn failure.
    XCTAssertFalse(__TYPE__.luhnCheckPasses("001-1391820-4"))
    // The documented example passes, while empty or non-digit strings fail.
    XCTAssertTrue(__TYPE__.luhnCheckPasses("001-1391820-5"))
    XCTAssertFalse(__TYPE__.luhnCheckPasses(""))
    XCTAssertFalse(__TYPE__.luhnCheckPasses("001-1391820-A"))
}

func testCoversWorkedCases() {
    expect("0011391820", .length)
}
