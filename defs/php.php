// ==== republica-dominicana-cedula-de-identidad-y-electoral
private static function validateCompact(string $s): ?ErrorKind
{
    // Format only: eleven digits. The Luhn check is not enforced here because some valid early
    // cédulas fail it; luhnCheckPasses exposes it as an advisory check instead.
    return self::checkDigits($s, [11]);
}

/**
 * True when the cédula, separators ignored, passes the Luhn check. A failure is a warning, not
 * a rejection: a few early numbers fail it and are still valid.
 *
 * ```php
 * RepublicaDominicanaCedulaDeIdentidadYElectoral::luhnCheckPasses('001-1391820-5'); // true
 * ```
 *
 * @param string $value the cédula as typed or stored, with or without separators
 */
public static function luhnCheckPasses(string $value): bool
{
    // Strip the dashes, then run the standard Luhn check over all eleven digits.
    return self::luhnValid(self::compactUnchecked($value));
}
// TESTS
public function testLuhnIsAdvisory(): void
{
    // A number failing Luhn is still accepted by validate.
    $this->expect('001-1391820-4', null);
    // The advisory check reports the Luhn failure.
    self::assertFalse(Identifier::luhnCheckPasses('001-1391820-4'));
    // The documented example passes, while empty or non-digit strings fail.
    self::assertTrue(Identifier::luhnCheckPasses('001-1391820-5'));
    self::assertFalse(Identifier::luhnCheckPasses(''));
    self::assertFalse(Identifier::luhnCheckPasses('001-1391820-A'));
}

public function testCoversWorkedCases(): void
{
    $this->expect('0011391820', ErrorKind::Length);
}
