defmodule ExkPasswdTest do
  @moduledoc false

  use ExUnit.Case, async: true

  doctest ExkPasswd

  describe "generate/1" do
    test "accepts the xkcd preset as an atom or string" do
      for name <- [:xkcd, "xkcd"] do
        parts = ExkPasswd.generate(name) |> String.split("-")
        assert length(parts) == 5
        assert Enum.all?(parts, &(String.length(&1) in 4..8))
      end
    end

    test "generates password with keyword list" do
      password = ExkPasswd.generate(num_words: 3, separator: "_")
      assert is_binary(password)
      assert password =~ "_"
    end

    test "generates password with Config struct" do
      config = ExkPasswd.Config.new!(num_words: 2, separator: "-", case_transform: :lower)
      password = ExkPasswd.generate(config)
      assert is_binary(password)
      assert password =~ "-"
    end

    test "raises for unknown preset" do
      assert_raise ArgumentError, ~r/Unknown preset/, fn ->
        ExkPasswd.generate(:nonexistent)
      end

      assert_raise ArgumentError, ~r/Unknown preset/, fn ->
        ExkPasswd.generate("nonexistent")
      end
    end
  end

  describe "generate/2" do
    test "generates password with preset and overrides" do
      password = ExkPasswd.generate(:xkcd, num_words: 3)
      assert is_binary(password)
      parts = String.split(password, "-")
      assert length(parts) == 3
    end

    test "accepts a string preset with overrides" do
      password = ExkPasswd.generate("xkcd", num_words: 3)
      assert length(String.split(password, "-")) == 3
    end
  end

  describe "Config.Presets" do
    test "returns list of all presets" do
      presets = ExkPasswd.Config.Presets.all()
      assert length(presets) == 7
      assert Enum.all?(presets, &match?(%ExkPasswd.Config{}, &1))
    end

    test "returns preset by atom" do
      preset = ExkPasswd.Config.Presets.get(:xkcd)
      assert %ExkPasswd.Config{} = preset
    end

    test "returns nil for unknown preset" do
      assert nil == ExkPasswd.Config.Presets.get(:nonexistent)
    end
  end

  describe "generate_batch/2" do
    test "generates specified number of passwords" do
      passwords = ExkPasswd.generate_batch(5)
      assert length(passwords) == 5
      assert Enum.all?(passwords, &is_binary/1)
    end

    test "generates with custom config" do
      config = ExkPasswd.Config.new!(num_words: 2)
      passwords = ExkPasswd.generate_batch(3, config)
      assert length(passwords) == 3
    end
  end

  describe "generate_unique_batch/2" do
    test "generates unique passwords" do
      passwords = ExkPasswd.generate_unique_batch(10)
      assert length(passwords) == 10
      assert length(Enum.uniq(passwords)) == 10
    end
  end

  describe "generate_parallel/2" do
    test "generates passwords in parallel" do
      passwords = ExkPasswd.generate_parallel(20)
      assert length(passwords) == 20
      assert Enum.all?(passwords, &is_binary/1)
    end
  end

  describe "calculate_entropy/2" do
    test "calculates entropy for generated password" do
      config = ExkPasswd.Config.new!(num_words: 3)
      password = ExkPasswd.generate(config)
      result = ExkPasswd.calculate_entropy(password, config)

      assert is_float(result.blind)
      assert is_float(result.seen)
      assert result.status in [:excellent, :good, :fair, :weak]
    end
  end

  describe "analyze_strength/2" do
    test "analyzes password strength" do
      config = ExkPasswd.Config.new!(num_words: 4)
      password = ExkPasswd.generate(config)
      result = ExkPasswd.analyze_strength(password, config)

      assert result.rating in [:excellent, :good, :fair, :weak]
      assert is_integer(result.score)
      assert result.score in 0..100
    end
  end

  describe "strength_rating/2" do
    test "returns rating atom" do
      config = ExkPasswd.Config.new!(num_words: 4)
      password = ExkPasswd.generate(config)
      rating = ExkPasswd.strength_rating(password, config)

      assert rating in [:excellent, :good, :fair, :weak]
    end
  end

  describe "generate/1 error handling" do
    test "raises ArgumentError for invalid keyword list format" do
      assert_raise ArgumentError, ~r/Expected keyword list/, fn ->
        ExkPasswd.generate([:not, :a, :keyword, :list])
      end
    end
  end

  describe "generate/2 error handling" do
    test "raises ArgumentError for unknown preset in generate/2" do
      assert_raise ArgumentError, ~r/Unknown preset/, fn ->
        ExkPasswd.generate(:nonexistent_preset, num_words: 3)
      end
    end
  end

  describe "version/0" do
    test "returns version string" do
      version = ExkPasswd.version()
      assert is_binary(version)
      assert String.match?(version, ~r/^\d+\.\d+\.\d+/)
    end
  end
end
