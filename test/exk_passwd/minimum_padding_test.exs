defmodule ExkPasswd.MinimumPaddingTest do
  use ExUnit.Case, async: false

  alias ExkPasswd.{Buffer, Config, Dictionary, Password}

  doctest ExkPasswd.Padding

  setup_all do
    on_exit(fn -> Dictionary.delete_custom(:length_sample) end)
    Dictionary.load_custom(:length_sample, ["lime"])
    :ok
  end

  test "counts complete graphemes when indicators pair up" do
    for target <- [8, 9, 12, 63, 999] do
      config = minimum("🇸", target)
      assert_rendered(config, "lime" <> String.duplicate("🇸", 2 * (target - 4) - 1))
    end
  end

  test "measures the boundary with the last word" do
    on_exit(fn -> Dictionary.delete_custom(:indicator_end) end)
    Dictionary.load_custom(:indicator_end, ["abc🇸"])
    config = %{minimum("🇪", 8) | dictionary: :indicator_end}
    assert_rendered(config, "abc🇸" <> String.duplicate("🇪", 8))
  end

  test "a newline joins a trailing carriage return" do
    on_exit(fn -> Dictionary.delete_custom(:carriage_return) end)
    Dictionary.load_custom(:carriage_return, ["abc\r"])
    config = %{minimum("\n", 8) | dictionary: :carriage_return}
    assert_rendered(config, "abc\r" <> String.duplicate("\n", 5))
  end

  test "rejects an empty or non-growing choice, even inside a mixed pool" do
    for char <- ["", "\u0301", "\u0301!", "👩‍"] do
      assert {:error, reason} = Config.new(padding: %{char: char, to_length: 12})
      assert reason =~ "padding.char"

      forged = put_in(minimum("!", 12).padding.char, char)
      assert_raise ArgumentError, ~r/padding.char/, fn -> ExkPasswd.generate(forged) end

      assert_raise ArgumentError, ~r/padding.char/, fn ->
        Password.create_with_state(forged, Buffer.new(100))
      end

      assert_raise ArgumentError, ~r/padding.char/, fn -> ExkPasswd.generate_batch(2, forged) end
    end
  end

  test "preserves whole symbols, ordered digit groups and fixed padding" do
    for char <- ["🌿", "🇸🇪", "👩‍💻", "!\u0301"] do
      config = %{minimum(char, 15) | digits: {2, 1}}

      for value <- render(config) do
        assert String.length(value) == 15
        assert Regex.match?(~r/^[0-9]{2}-lime-[0-9]$/, String.slice(value, 0, 9))
        assert String.ends_with?(value, String.duplicate(char, 6))
      end
    end

    assert_rendered(minimum("", 0), "lime")
    assert_rendered(minimum("!", 0), "!lime!!")
  end

  defp minimum(char, target) do
    Config.new!(
      dictionary: :length_sample,
      num_words: 1,
      word_length: 4..4,
      digits: {0, 0},
      separator: "-",
      case_transform: :lower,
      padding: %{char: char, before: 1, after: 2, to_length: target}
    )
  end

  defp render(config) do
    {buffered, _} = Password.create_with_state(config, Buffer.new(100))
    [ExkPasswd.generate(config), buffered | ExkPasswd.generate_batch(2, config)]
  end

  defp assert_rendered(config, expected) do
    for value <- render(config) do
      assert String.length(value) == String.length(expected)
      assert value == expected
    end
  end
end
