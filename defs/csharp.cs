// ==== republica-dominicana-cedula-de-identidad-y-electoral
private static E? ValidateCompact(string s)
{
    // Format only: eleven digits. The Luhn check is not enforced here because some valid early
    // cédulas fail it; LuhnCheckPasses exposes it as an advisory check instead.
    return CheckDigits(s, 11);
}
/// <summary>
/// True when the cédula, separators ignored, passes the Luhn check. A failure is a warning,
/// not a rejection: a few early numbers fail it and are still valid.
/// </summary>
/// <param name="value">The cédula as written, with or without dashes.</param>
/// <returns><c>true</c> when the eleven digits pass the Luhn check.</returns>
/// <exception cref="ArgumentNullException"><paramref name="value"/> is null.</exception>
/// <example>
/// <code>
/// RepublicaDominicanaCedulaDeIdentidadYElectoral.LuhnCheckPasses("001-1391820-5"); // true
/// </code>
/// </example>
public static bool LuhnCheckPasses(string value)
{
    // Strip the dashes, then run the standard Luhn check over all eleven digits.
    return LuhnValid(Compact(value));
}
// TESTS
/// <summary>The Luhn check is advisory.</summary>
[Fact]
public void LuhnIsAdvisory()
{
    // A number failing Luhn is still accepted by validate.
    Assert.Null(Id.Validate("001-1391820-4"));
    // The advisory check reports the Luhn failure.
    Assert.False(Id.LuhnCheckPasses("001-1391820-4"));
    // The documented example passes, while empty or non-digit strings fail.
    Assert.True(Id.LuhnCheckPasses("001-1391820-5"));
    Assert.False(Id.LuhnCheckPasses(""));
    Assert.False(Id.LuhnCheckPasses("001-1391820-A"));
    Assert.Throws<ArgumentNullException>(() => Id.LuhnCheckPasses(null!));
}

/// <summary>Covers worked cases.</summary>
[Fact]
public void CoversWorkedCases()
{
    Assert.Equal(E.Length, Id.Validate("0011391820"));
}
