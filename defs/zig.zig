// ==== republica-dominicana-cedula-de-identidad-y-electoral
/// The longest compact form a valid value can have.
const max_compact_length: usize = 11;

fn validateCompact(s: []const u8) ?ErrorKind {
    // Format only: eleven digits. The Luhn check is not enforced here because some valid early
    // cédulas fail it; luhnCheckPasses exposes it as an advisory check instead.
    return checkDigits(s, &.{11});
}
// PUBLIC
/// True when the cédula, separators ignored, passes the Luhn check. A failure is a warning,
/// not a rejection: a few early numbers fail it and are still valid.
///
/// ```zig
/// try std.testing.expect(luhnCheckPasses("001-1391820-5"));
/// ```
pub fn luhnCheckPasses(value: []const u8) bool {
    // Strip the dashes, then run the standard Luhn check over all eleven digits.
    return withCompact(value, bool, {}, struct {
        fn f(_: void, s: []const u8) bool {
            return luhnValid(s);
        }
    }.f);
}

test luhnCheckPasses {
    try std.testing.expect(luhnCheckPasses("001-1391820-5"));
}
// TESTS
test "luhn_is_advisory" {
    // A number failing Luhn is still accepted by validate.
    try expect("001-1391820-4", null);
    // The advisory check reports the Luhn failure.
    try std.testing.expect(!luhnCheckPasses("001-1391820-4"));
}

test "covers_worked_cases" {
    try expect("0011391820", .length);
}
