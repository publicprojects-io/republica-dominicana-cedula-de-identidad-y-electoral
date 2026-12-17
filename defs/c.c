// ==== republica-dominicana-cedula-de-identidad-y-electoral
static E validate_compact(const char *s, size_t n) {
    // Format only: eleven digits. The Luhn check is not enforced here because some valid early
    // cédulas fail it; luhn_check_passes exposes it as an advisory check instead.
    return check_digits(s, n, (const size_t[]){11}, 1);
}
/**
 * As luhn_check_passes(), for a string given by its bytes and length rather than NUL-terminated,
 * so embedded NUL bytes are checked rather than terminating early. False for NULL.
 */
PUBLIC bool luhn_check_passes_n(const char *value, size_t length) {
    if (value == NULL) {
        return false;
    }
    // Strip the dashes, then run the standard Luhn check over all eleven digits.
    char buf[COMPACT_STACK_BUFFER];
    size_t n;
    char *s = compact_view(value, length, buf, sizeof buf, &n);
    if (s == NULL) {
        return false;
    }
    bool ok = luhn_valid(s, n);
    if (s != buf) {
        free(s);
    }
    return ok;
}
/**
 * True when the cédula (a NUL-terminated string), separators ignored, passes the Luhn check. A
 * failure is a warning, not a rejection: a few early numbers fail it and are still valid. False
 * for NULL.
 */
PUBLIC bool luhn_check_passes(const char *value) {
    return value != NULL && luhn_check_passes_n(value, strlen(value));
}
// TESTS
static void test_luhn_is_advisory(void) {
    // A number failing Luhn is still accepted by validate.
    expect("001-1391820-4", E_OK);
    // The advisory check reports the Luhn failure.
    CHECK(!luhn_check_passes("001-1391820-4"));
    CHECK(luhn_check_passes("001-1391820-5"));
    CHECK(!luhn_check_passes(NULL));
    CHECK(!luhn_check_passes_n(NULL, 0));
    CHECK(luhn_check_passes_n("001-1391820-5", 13));
    CHECK(!luhn_check_passes_n("001-1391820-5\0x", 15));
}

static void test_covers_worked_cases(void) {
    expect("0011391820", E_LENGTH);
}
