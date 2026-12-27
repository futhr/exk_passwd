defmodule ExkPasswd.PasswordTest do
  @moduledoc false

  use ExUnit.Case, async: false
  doctest ExkPasswd.Password

  alias ExkPasswd.{Buffer, Config, Password}

  describe "create/0" do
    test "creates password with default config" do
      password = Password.create()
      assert password != ""
    end

    test "generates different passwords each time" do
      passwords = for _ <- 1..10, do: Password.create()
      unique = Enum.uniq(passwords)
      assert length(unique) > 1
    end
  end

  describe "create/1 with case transforms" do
    test "creates password with :none case" do
      config = Config.new!(case_transform: :none, num_words: 3)
      password = Password.create(config)
      assert is_binary(password)
    end

    test "creates password with :lower case" do
      config =
        Config.new!(
          case_transform: :lower,
          num_words: 3,
          separator: "-",
          digits: {0, 0},
          padding: %{char: "", before: 0, after: 0, to_length: 0}
        )

      password = Password.create(config)
      words = String.split(password, "-")
      assert Enum.all?(words, fn word -> word == String.downcase(word) end)
    end

    test "creates password with :upper case" do
      config =
        Config.new!(
          case_transform: :upper,
          num_words: 3,
          separator: "-",
          digits: {0, 0},
          padding: %{char: "", before: 0, after: 0, to_length: 0}
        )

      password = Password.create(config)
      words = String.split(password, "-")
      assert Enum.all?(words, fn word -> word == String.upcase(word) end)
    end

    test "creates password with :capitalize case" do
      config =
        Config.new!(
          case_transform: :capitalize,
          num_words: 3,
          separator: "-",
          digits: {0, 0},
          padding: %{char: "", before: 0, after: 0, to_length: 0}
        )

      password = Password.create(config)
      words = String.split(password, "-")

      assert Enum.all?(words, fn word ->
               first = String.first(word)
               first == String.upcase(first)
             end)
    end

    test "creates password with :alternate case" do
      config =
        Config.new!(
          case_transform: :alternate,
          num_words: 4,
          separator: "-",
          digits: {0, 0},
          padding: %{char: "", before: 0, after: 0, to_length: 0}
        )

      password = Password.create(config)
      words = String.split(password, "-")
      assert length(words) == 4
    end

    test "creates password with :random case" do
      config = Config.new!(case_transform: :random, num_words: 3)
      password = Password.create(config)
      assert is_binary(password)
    end

    test "creates password with :invert case" do
      config =
        Config.new!(
          case_transform: :invert,
          num_words: 3,
          separator: "-",
          digits: {0, 0},
          padding: %{char: "", before: 0, after: 0, to_length: 0}
        )

      password = Password.create(config)
      words = String.split(password, "-")
      # Check first character is lowercase in inverted case
      assert Enum.all?(words, fn word ->
               if String.length(word) > 0 do
                 first = String.first(word)
                 first == String.downcase(first)
               else
                 true
               end
             end)
    end
  end

  describe "create/1 with separators" do
    test "uses specified separator" do
      config = Config.new!(separator: "|", num_words: 3)
      password = Password.create(config)
      assert password =~ "|"
    end

    test "uses empty separator" do
      config =
        Config.new!(
          separator: "",
          num_words: 3,
          digits: {0, 0},
          padding: %{char: "", before: 0, after: 0, to_length: 0},
          case_transform: :none
        )

      password = Password.create(config)
      # With empty separator, no digits, no padding, and no case transform,
      # password should just be 3 concatenated words
      # We can't assert specific characters are absent since dictionary words
      # like "yo-yo" contain hyphens naturally
      assert password != ""

      # Verify no extra separators were added by checking that the password
      # only contains characters that could come from dictionary words
      # (letters, and potentially hyphens/apostrophes that are in some words)
      assert String.match?(password, ~r/^[a-z'-]+$/i)
    end

    test "single character separator is respected" do
      # Test that separator: "_" actually uses underscore, not randomly selected
      config =
        Config.new!(
          separator: "_",
          num_words: 4,
          digits: {0, 0},
          padding: %{char: "", before: 0, after: 0, to_length: 0}
        )

      password = Password.create(config)

      # Should contain underscores
      assert password =~ "_",
             "Expected separator '_' to appear in password: #{password}"

      # Should have 3 separators for 4 words
      separator_count = password |> String.graphemes() |> Enum.count(&(&1 == "_"))

      assert separator_count == 3,
             "Expected 3 underscores for 4 words, got #{separator_count} in: #{password}"
    end

    test "separator string selects one character randomly" do
      # When separator is a string of multiple chars, one should be chosen
      config =
        Config.new!(
          separator: "!@#",
          num_words: 3,
          digits: {0, 0},
          padding: %{char: "", before: 0, after: 0, to_length: 0}
        )

      # Generate multiple passwords to verify random selection
      passwords = for _ <- 1..20, do: Password.create(config)

      # At least one should contain each possible separator
      # (with 20 attempts, very likely to see variety)
      separators_seen =
        passwords
        |> Enum.flat_map(&String.graphemes/1)
        |> Enum.filter(&(&1 in ["!", "@", "#"]))
        |> Enum.uniq()

      # Should see at least 2 different separators in 20 tries
      assert length(separators_seen) >= 2,
             "Expected variety in separator selection, only saw: #{inspect(separators_seen)}"
    end
  end

  describe "create/1 with digits" do
    test "adds digits before words" do
      config =
        Config.new!(
          digits: {3, 0},
          separator: "-",
          num_words: 2,
          padding: %{char: "", before: 0, after: 0, to_length: 0}
        )

      password = Password.create(config)
      # Should start with 3 digits
      assert String.match?(password, ~r/^\d{3}/)
    end

    test "adds digits after words" do
      config =
        Config.new!(
          digits: {0, 3},
          separator: "-",
          num_words: 2,
          padding: %{char: "", before: 0, after: 0, to_length: 0}
        )

      password = Password.create(config)
      # Should end with 3 digits
      assert String.match?(password, ~r/\d{3}$/)
    end

    test "adds digits before and after words" do
      config =
        Config.new!(
          digits: {2, 2},
          separator: "-",
          num_words: 2,
          padding: %{char: "", before: 0, after: 0, to_length: 0}
        )

      password = Password.create(config)
      assert String.match?(password, ~r/^\d{2}/)
      assert String.match?(password, ~r/\d{2}$/)
    end

    test "handles zero digits" do
      config =
        Config.new!(
          digits: {0, 0},
          separator: "-",
          num_words: 2,
          padding: %{char: "", before: 0, after: 0, to_length: 0}
        )

      password = Password.create(config)
      # Should not start or end with digits
      refute String.match?(password, ~r/^\d/)
      refute String.match?(password, ~r/\d$/)
    end
  end

  describe "create/1 with padding" do
    test "adds padding before" do
      config =
        Config.new!(
          padding: %{char: "!", before: 2, after: 0, to_length: 0},
          num_words: 2,
          digits: {0, 0}
        )

      password = Password.create(config)
      assert String.starts_with?(password, "!!")
    end

    test "adds padding after" do
      config =
        Config.new!(
          padding: %{char: "!", before: 0, after: 2, to_length: 0},
          num_words: 2,
          digits: {0, 0}
        )

      password = Password.create(config)
      assert String.ends_with?(password, "!!")
    end

    test "adds padding before and after" do
      config =
        Config.new!(
          padding: %{char: "@", before: 1, after: 1, to_length: 0},
          num_words: 2,
          digits: {0, 0}
        )

      password = Password.create(config)
      assert String.starts_with?(password, "@")
      assert String.ends_with?(password, "@")
    end

    test "pads to exact length" do
      config =
        Config.new!(
          padding: %{char: "=", before: 0, after: 0, to_length: 50},
          num_words: 2,
          separator: "-",
          digits: {0, 0}
        )

      password = Password.create(config)
      assert String.length(password) == 50
      assert String.ends_with?(password, "=")
    end

    test "does not truncate when the requested minimum is shorter" do
      config =
        Config.new!(padding: %{char: "=", before: 0, after: 0, to_length: 10}, num_words: 5)

      password = Password.create(config)
      assert String.length(password) > 10
    end

    test "fixed padding with explicit digits configuration" do
      # Test that explicit padding configuration is respected, not overridden by defaults
      config =
        Config.new!(
          num_words: 4,
          separator: "~",
          case_transform: :alternate,
          # Request 3 digits before and after
          digits: {3, 3},
          padding: %{char: "+", before: 2, after: 2, to_length: 0}
        )

      password = Password.create(config)

      # Should have padding symbols before and after
      assert String.starts_with?(password, "++")
      assert String.ends_with?(password, "++")

      # Should have digits near the start and end (after/before padding)
      # Extract first few chars after padding and last few chars before padding
      chars_after_start = String.slice(password, 2, 5)
      chars_before_end = String.slice(password, -7, 5)

      # At least one should contain 3 digits
      assert String.match?(chars_after_start, ~r/\d{3}/) or
               String.match?(chars_before_end, ~r/\d{3}/),
             "Expected 3 digits before or after words, got: #{password}"
    end

    test "no padding configuration is respected" do
      config =
        Config.new!(
          num_words: 4,
          separator: "_",
          # No digits
          digits: {0, 0},
          # No padding
          padding: %{char: "", before: 0, after: 0, to_length: 0}
        )

      password = Password.create(config)

      # Should only contain words and separators, no extra chars
      # Pattern: word_word_word_word
      assert password =~ ~r/^\w+_\w+_\w+_\w+$/,
             "Expected only words and separators, got: #{password}"

      # Should NOT start/end with special chars
      refute String.match?(password, ~r/^[^a-zA-Z]/)
      refute String.match?(password, ~r/[^a-zA-Z]$/)
    end
  end

  describe "create/1 with word length ranges" do
    test "respects word length minimum" do
      config =
        Config.new!(
          word_length: 5..5,
          num_words: 3,
          separator: "|",
          digits: {0, 0},
          padding: %{char: "", before: 0, after: 0, to_length: 0},
          case_transform: :lower
        )

      # Run multiple times to ensure consistency
      for _ <- 1..10 do
        password = Password.create(config)
        # Use | as separator to avoid conflicts with words like "yo-yo"
        words = String.split(password, "|", trim: true)

        # Verify we got the right number of words
        assert length(words) == 3,
               "Expected 3 words, got #{length(words)}: #{inspect(words)}"

        # Verify all words are the correct length
        assert Enum.all?(words, fn word -> String.length(word) == 5 end),
               "Expected all words to be length 5, got: #{inspect(words)}"
      end
    end

    test "respects word length range" do
      config =
        Config.new!(
          word_length: 4..8,
          num_words: 3,
          separator: "|",
          digits: {0, 0},
          padding: %{char: "", before: 0, after: 0, to_length: 0},
          case_transform: :lower
        )

      # Run multiple times to ensure consistency
      for _ <- 1..10 do
        password = Password.create(config)
        # Use | as separator to avoid conflicts with words like "yo-yo"
        words = String.split(password, "|", trim: true)

        # Verify we got the right number of words
        assert length(words) == 3,
               "Expected 3 words, got #{length(words)}: #{inspect(words)}"

        # Verify all words are within the correct length range
        assert Enum.all?(words, fn word ->
                 len = String.length(word)
                 len >= 4 and len <= 8
               end),
               "Expected all words to be length 4-8, got: #{inspect(words)}"
      end
    end
  end

  describe "create_with_state/2" do
    test "creates password with buffer state" do
      config = Config.new!(num_words: 3)
      state = Buffer.new(500)

      {password, new_state} = Password.create_with_state(config, state)

      assert is_binary(password)
      assert %Buffer{} = new_state
    end

    test "reuses buffer state across multiple calls" do
      config = Config.new!(num_words: 2)
      state = Buffer.new(1000)

      {pass1, state2} = Password.create_with_state(config, state)
      {pass2, _} = Password.create_with_state(config, state2)

      assert is_binary(pass1)
      assert is_binary(pass2)
      assert pass1 != pass2
    end

    test "works with different case transforms" do
      state = Buffer.new(1000)

      for case_transform <- [:none, :lower, :upper, :capitalize, :alternate, :random, :invert] do
        config = Config.new!(case_transform: case_transform, num_words: 2)
        {password, _} = Password.create_with_state(config, state)
        assert is_binary(password)
      end
    end

    test "handles digits with state" do
      config =
        Config.new!(
          digits: {3, 3},
          num_words: 2,
          padding: %{char: "", before: 0, after: 0, to_length: 0}
        )

      state = Buffer.new(500)

      {password, _} = Password.create_with_state(config, state)

      assert String.match?(password, ~r/^\d{3}/)
      assert String.match?(password, ~r/\d{3}$/)
    end

    test "handles padding with state" do
      config =
        Config.new!(
          padding: %{char: "*", before: 2, after: 2, to_length: 0},
          num_words: 2,
          digits: {0, 0}
        )

      state = Buffer.new(500)

      {password, _} = Password.create_with_state(config, state)

      assert String.starts_with?(password, "**")
      assert String.ends_with?(password, "**")
    end
  end

  describe "create/1 with transforms" do
    test "applies custom transforms" do
      transform = %ExkPasswd.Transform.Substitution{
        map: %{"e" => "3"},
        mode: :always
      }

      config =
        Config.new!(
          num_words: 2,
          meta: %{transforms: [transform]}
        )

      password = Password.create(config)
      assert is_binary(password)
    end

    test "applies multiple transforms in order" do
      transform1 = %ExkPasswd.Transform.CaseTransform{mode: :upper}

      transform2 = %ExkPasswd.Transform.Substitution{
        map: %{"E" => "3"},
        mode: :always
      }

      config =
        Config.new!(
          num_words: 2,
          meta: %{transforms: [transform1, transform2]}
        )

      password = Password.create(config)
      assert is_binary(password)
    end

    test "handles empty transforms list" do
      config =
        Config.new!(
          num_words: 2,
          meta: %{transforms: []}
        )

      password = Password.create(config)
      assert is_binary(password)
    end
  end

  describe "create/1 with various configurations" do
    test "creates minimal password" do
      config =
        Config.new!(
          num_words: 1,
          separator: "",
          digits: {0, 0},
          padding: %{char: "", before: 0, after: 0, to_length: 0}
        )

      password = Password.create(config)
      assert password != ""
    end

    test "creates maximal password" do
      config =
        Config.new!(
          num_words: 10,
          separator: "-",
          digits: {5, 5},
          padding: %{char: "!", before: 5, after: 5, to_length: 0}
        )

      password = Password.create(config)
      assert is_binary(password)
      assert String.length(password) > 50
    end

    test "handles all configuration options simultaneously" do
      config =
        Config.new!(
          num_words: 4,
          word_length: 5..7,
          case_transform: :capitalize,
          separator: "_",
          digits: {2, 2},
          padding: %{char: "@", before: 1, after: 1, to_length: 0}
        )

      password = Password.create(config)
      assert is_binary(password)
      assert password =~ "_"
      assert String.starts_with?(password, "@")
      assert String.ends_with?(password, "@")
    end
  end

  describe "create/1 with invert case edge cases" do
    test "handles short words with invert" do
      ExkPasswd.Dictionary.load_custom(:short_words, ["test", "word", "here", "four"])

      config =
        Config.new!(
          case_transform: :invert,
          dictionary: :short_words,
          num_words: 2,
          separator: "-",
          word_length: 4..4
        )

      password = Password.create(config)
      assert is_binary(password)
      # Should have alternating case since it's invert
      assert String.length(password) >= 4
    end

    test "invert works with standard dictionary" do
      config =
        Config.new!(
          case_transform: :invert,
          num_words: 2,
          separator: "-"
        )

      password = Password.create(config)
      assert is_binary(password)
    end
  end

  describe "create/1 with padding.to_length edge cases" do
    test "pads password when to_length > current length" do
      config =
        Config.new!(
          padding: %{char: "=", before: 0, after: 0, to_length: 100},
          num_words: 2,
          separator: "-",
          digits: {0, 0}
        )

      password = Password.create(config)
      assert String.length(password) == 100
      assert String.ends_with?(password, "=")
    end

    test "preserves password when to_length is below its current length" do
      config =
        Config.new!(
          padding: %{char: "=", before: 0, after: 0, to_length: 10},
          num_words: 5,
          separator: "-",
          word_length: 8..10,
          digits: {3, 3}
        )

      password = Password.create(config)
      assert String.length(password) > 10
    end

    test "leaves password unchanged when to_length == current length" do
      # Create a config that produces roughly 20 chars, then set to_length to exactly that
      config1 =
        Config.new!(
          padding: %{char: "=", before: 0, after: 0, to_length: 0},
          num_words: 2,
          separator: "-",
          digits: {2, 2},
          word_length: 5..5
        )

      password1 = Password.create(config1)
      len = String.length(password1)

      # Now create config with to_length set to that exact length
      config2 =
        Config.new!(
          padding: %{char: "=", before: 0, after: 0, to_length: len},
          num_words: 2,
          separator: "-",
          digits: {2, 2},
          word_length: 5..5
        )

      password2 = Password.create(config2)
      # Length should be maintained
      assert String.length(password2) == len
    end
  end

  describe "helper function edge cases" do
    test "join with empty prefix" do
      config =
        Config.new!(
          num_words: 2,
          separator: "-",
          digits: {0, 2},
          padding: %{char: "", before: 0, after: 0, to_length: 0}
        )

      password = Password.create(config)
      # Should not start with separator
      refute String.starts_with?(password, "-")
    end

    test "join with empty suffix" do
      config =
        Config.new!(
          num_words: 2,
          separator: "-",
          digits: {2, 0},
          padding: %{char: "", before: 0, after: 0, to_length: 0}
        )

      password = Password.create(config)
      # Should not end with separator
      refute String.ends_with?(password, "-")
    end

    test "append with empty values" do
      config =
        Config.new!(
          num_words: 2,
          separator: "-",
          digits: {0, 0},
          padding: %{char: "", before: 0, after: 0, to_length: 0}
        )

      password = Password.create(config)
      # Should work without padding
      assert password != ""
    end
  end

  describe "edge case: invert case never sees an empty word" do
    test "select_words_optimized with :invert produces a binary password" do
      config =
        Config.new!(
          case_transform: :invert,
          num_words: 1,
          word_length: 4..10
        )

      password = Password.create(config)
      assert is_binary(password)
    end

    test "select_words_with_state_by_case with :invert produces a binary password" do
      config =
        Config.new!(
          case_transform: :invert,
          num_words: 1,
          word_length: 4..8
        )

      state = Buffer.new(500)
      {password, _} = Password.create_with_state(config, state)
      assert is_binary(password)
    end
  end

  describe "configuration validation" do
    test "rejects invalid directly constructed configs at generation boundaries" do
      invalid = %Config{num_words: 0}

      assert_raise ArgumentError, ~r/num_words/, fn -> Password.create(invalid) end

      assert_raise ArgumentError, ~r/num_words/, fn ->
        Password.create_with_state(invalid, Buffer.new(100))
      end
    end
  end

  test "padding counts the rendered words and separators and never truncates" do
    on_exit(fn -> ExkPasswd.Dictionary.delete_custom(:format_example) end)
    ExkPasswd.Dictionary.load_custom(:format_example, ["lime"])

    for count <- 2..5,
        separator <- ["-", "."],
        {transform, word} <- [lower: "lime", upper: "LIME"] do
      body = Enum.join(List.duplicate(word, count), separator)
      size = String.length(body)

      for target <- [size - 1, size, size + 1, size + 4] do
        config =
          Config.new!(
            dictionary: :format_example,
            num_words: count,
            word_length: 4..4,
            case_transform: transform,
            separator: separator,
            digits: {0, 0},
            padding: %{char: "=", before: 0, after: 0, to_length: target}
          )

        expected = String.pad_trailing(body, target, "=")
        assert Password.create(config) == expected
        assert {^expected, _} = Password.create_with_state(config, Buffer.new(100))
      end
    end
  end

  describe "configured substitutions" do
    test "applies the top-level substitution fields" do
      ExkPasswd.Dictionary.load_custom(:configured_substitutions, ["aaaa"])

      config =
        Config.new!(
          num_words: 2,
          dictionary: :configured_substitutions,
          word_length: 4..4,
          case_transform: :none,
          separator: "-",
          digits: {0, 0},
          padding: %{char: "", before: 0, after: 0, to_length: 0},
          substitutions: %{"a" => "@"},
          substitution_mode: :always
        )

      assert Password.create(config) == "@@@@-@@@@"
      assert {"@@@@-@@@@", _} = Password.create_with_state(config, Buffer.new(100))
    end
  end

  describe "unsatisfiable dictionary configurations" do
    test "create/1 raises ArgumentError for an unknown custom dictionary" do
      config =
        Config.new!(
          num_words: 2,
          dictionary: :never_loaded_dict,
          word_length: 4..8,
          word_length_bounds: 1..10
        )

      assert_raise ArgumentError, ~r/never_loaded_dict.*load_custom/s, fn ->
        Password.create(config)
      end
    end

    test "create/1 raises ArgumentError when no words exist in the requested range" do
      ExkPasswd.Dictionary.load_custom(:gappy_dict, ["abc", "abcdefgh"])

      config =
        Config.new!(
          num_words: 2,
          dictionary: :gappy_dict,
          word_length: 4..5,
          word_length_bounds: 1..10
        )

      assert_raise ArgumentError, ~r/gappy_dict.*word_length 4\.\.5/s, fn ->
        Password.create(config)
      end
    end

    test "create_with_state/2 raises ArgumentError when no words exist in the requested range" do
      ExkPasswd.Dictionary.load_custom(:gappy_dict_state, ["abc", "abcdefgh"])

      config =
        Config.new!(
          num_words: 2,
          dictionary: :gappy_dict_state,
          word_length: 4..5,
          word_length_bounds: 1..10
        )

      state = Buffer.new(500)

      assert_raise ArgumentError, ~r/gappy_dict_state.*word_length 4\.\.5/s, fn ->
        Password.create_with_state(config, state)
      end
    end
  end
end
