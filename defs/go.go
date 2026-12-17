// ==== republica-dominicana-cedula-de-identidad-y-electoral
func validateCompact(s string) ErrorKind {
	// Format only: eleven digits. The Luhn check is not enforced here because some valid early
	// cédulas fail it; LuhnCheckPasses exposes it as an advisory check instead.
	return checkDigits(s, 11)
}

// LuhnCheckPasses reports whether the cédula, separators ignored, passes the Luhn check. A
// failure is a warning, not a rejection: a few early numbers fail it and are still valid.
//
//	LuhnCheckPasses("001-1391820-5") // true
func LuhnCheckPasses(value string) bool {
	// Strip the dashes, then run the standard Luhn check over all eleven digits.
	return luhnValid(compactUnchecked(value))
}
// TESTS
func TestLuhnIsAdvisory(t *testing.T) {
	// A number failing Luhn is still accepted by validate.
	expect(t, "001-1391820-4", none)
	// The advisory check reports the Luhn failure.
	if LuhnCheckPasses("001-1391820-4") {
		t.Errorf("LuhnCheckPasses accepted 001-1391820-4")
	}
	// The documented example passes.
	if !LuhnCheckPasses("001-1391820-5") {
		t.Errorf("LuhnCheckPasses rejected 001-1391820-5")
	}
}

func TestCoversWorkedCases(t *testing.T) {
	expect(t, "0011391820", Length)
}
