defmodule PublicProjects.RepublicaDominicanaCedulaDeIdentidadYElectoralTest do
  use ExUnit.Case, async: true

  import PublicProjects.RepublicaDominicanaCedulaDeIdentidadYElectoral
  alias PublicProjects.RepublicaDominicanaCedulaDeIdentidadYElectoral

  doctest RepublicaDominicanaCedulaDeIdentidadYElectoral

  # The README's examples, run as doctests so that the README cannot drift from the code.
  doctest_file(Path.expand("../README.md", __DIR__))

  # Every worked example in spec/index.md, with its documented result.
  @worked [
    {"001-1391820-5", :ok},
    {"001-1391820-4", :ok},
    {"0011391820", :length},
    {"§01-1391820-5", :characters}
  ]

  # Asserts the result of validate/1 for one value; :ok means valid, otherwise the kind.
  defp expect(value, :ok), do: assert(validate(value) == :ok)
  defp expect(value, kind), do: assert(validate(value) == {:error, kind})

  test "example is valid and every constructor agrees" do
    expect("001-1391820-5", :ok)
    assert valid?("001-1391820-5")
    assert {:ok, id} = parse("001-1391820-5")
    assert to_string(id) == compact("001-1391820-5")
    assert to_string(id) == "00113918205"
    assert "#{id}" == "00113918205"
    assert parse(compact("001-1391820-5")) == {:ok, id}
    assert parse!("001-1391820-5") == id
  end

  test "worked examples" do
    for {value, want} <- @worked do
      expect(value, want)
      assert valid?(value) == (want == :ok)

      case want do
        :ok ->
          assert parse(value) ==
                   {:ok, %RepublicaDominicanaCedulaDeIdentidadYElectoral{value: compact(value)}}

        kind ->
          assert parse(value) == {:error, kind}
      end
    end
  end

  test "compact is idempotent" do
    for {value, want} <- @worked do
      once = compact(value)
      assert compact(once) == once
      expect(once, want)
    end
  end

  test "validation is total" do
    chars = String.codepoints("001-1391820-5")

    for i <- 0..(length(chars) - 1), r <- ["é", "€", "𝟘", <<0>>, "a", "Z", "-", " "] do
      value = chars |> List.replace_at(i, r) |> Enum.join()
      assert validate(value) == :ok or match?({:error, _}, validate(value))
      assert is_binary(compact(value))
    end

    for i <- 0..(length(chars) - 2)//1, r <- ["é", "ß", "Ñ", "𝟘"] do
      value = Enum.join(Enum.take(chars, i)) <> r <> Enum.join(Enum.drop(chars, i + 2))
      assert validate(value) == :ok or match?({:error, _}, validate(value))
    end

    for n <- 0..39, c <- ["0", "9", "A", "é", "€", "§"] do
      value = String.duplicate(c, n)
      assert validate(value) == :ok or match?({:error, _}, validate(value))
    end

    # An invalid UTF-8 binary is a binary too.
    assert match?({:error, _}, validate(<<0xFF, 0xFE>>))
  end

  test "a non-binary argument is a FunctionClauseError" do
    assert_raise FunctionClauseError, fn ->
      apply(RepublicaDominicanaCedulaDeIdentidadYElectoral, :validate, [nil])
    end

    assert_raise FunctionClauseError, fn ->
      apply(RepublicaDominicanaCedulaDeIdentidadYElectoral, :compact, [123])
    end
  end

  test "errors name the rule and never echo the input" do
    assert validate("§01-1391820-5") == {:error, :characters}

    error =
      assert_raise RepublicaDominicanaCedulaDeIdentidadYElectoral.Error, fn ->
        parse!("§01-1391820-5")
      end

    assert error.kind == :characters
    assert Exception.message(error) == "characters that cannot appear in this identifier"
    refute String.contains?(Exception.message(error), "§")
    assert describe(:checksum) == "the check digit or check letter does not match"

    for kind <- [:characters, :length, :checksum, :date, :structure] do
      assert is_binary(describe(kind))
    end
  end

  # Scheme-specific cases, ported from the Rust crate's tests.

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
end
