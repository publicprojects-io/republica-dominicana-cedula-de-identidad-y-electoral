# ==== republica-dominicana-cedula-de-identidad-y-electoral
def validate_compact(s)
  # Format only: eleven digits. The Luhn check is not enforced here because some valid early
  # cédulas fail it; luhn_check_passes exposes it as an advisory check instead.
  check_digits(s, 11)
end

# True when the cédula, separators ignored, passes the Luhn check. A failure is a warning,
# not a rejection: a few early numbers fail it and are still valid.
#
# @example
#   PublicProjects::RepublicaDominicanaCedulaDeIdentidadYElectoral
#     .luhn_check_passes("001-1391820-5") # => true
#
# @param value [String]
# @return [Boolean]
# @raise [TypeError] if +value+ is not a String.
def luhn_check_passes(value)
  # Strip the dashes, then run the standard Luhn check over all eleven digits.
  luhn_valid(compact(value))
end
# TESTS
def test_luhn_is_advisory
  # A number failing Luhn is still accepted by validate.
  assert_kind "001-1391820-4", nil
  # The advisory check reports the Luhn failure.
  refute ID.luhn_check_passes("001-1391820-4")
  assert ID.luhn_check_passes("001-1391820-5")
  refute ID.luhn_check_passes("")
  assert_raises(TypeError) { ID.luhn_check_passes(nil) }
end

def test_covers_worked_cases
  assert_kind "0011391820", :length
end
