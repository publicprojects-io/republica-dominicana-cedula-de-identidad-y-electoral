# ==== republica-dominicana-cedula-de-identidad-y-electoral
defp validate_compact(s) do
  # Format only: eleven digits. The Luhn check is not enforced here because some valid early
  # cédulas fail it; luhn_check_passes exposes it as an advisory check instead.
  check_digits(s, [11])
end

@doc ~S"""
True when the cédula, separators ignored, passes the Luhn check. A failure is a warning,
not a rejection: a few early numbers fail it and are still valid.

## Examples

    iex> PublicProjects.RepublicaDominicanaCedulaDeIdentidadYElectoral.luhn_check_passes("001-1391820-5")
    true
"""
@spec luhn_check_passes(String.t()) :: boolean()
def luhn_check_passes(value) when is_binary(value) do
  # Strip the dashes, then run the standard Luhn check over all eleven digits.
  luhn_valid(compact_unchecked(value))
end
# TESTS
test "luhn is advisory" do
  # A number failing Luhn is still accepted by validate.
  expect("001-1391820-4", :ok)
  # The advisory check reports the Luhn failure.
  refute luhn_check_passes("001-1391820-4")
  # The documented example passes, while empty or non-digit strings fail.
  assert luhn_check_passes("001-1391820-5")
  refute luhn_check_passes("")
  refute luhn_check_passes("001-1391820-A")
end

test "covers worked cases" do
  expect("0011391820", :length)
end
