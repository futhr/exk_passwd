defmodule ExkPasswd.Password do
  @moduledoc """
  Selects words and applies case changes, substitutions and custom transforms.
  Both generation paths join the words and optional digit groups before
  measuring the result for padding.

  Fixed padding repeats the same symbol on both sides. A positive
  `padding.to_length` adds symbols on the right until the result has at
  least that many graphemes. Generation raises `ArgumentError` if the
  configuration is invalid or the selected symbol cannot reach the target
  within twice the initial shortfall in copies.

  ## Examples

      iex> password = ExkPasswd.Password.create()
      ...> is_binary(password) and String.length(password) > 0
      true

      iex> config = ExkPasswd.Config.new!(num_words: 2, separator: "-")
      ...> password = ExkPasswd.Password.create(config)
      ...> String.contains?(password, "-")
      true
  """

  alias ExkPasswd.{Buffer, Config, Dictionary, Padding, Random, Token, Transform}
  alias ExkPasswd.Transform.Substitution

  @doc """
  Create a password based on the config either passed in or the default config.

  Validates the config and uses cryptographically secure random generation for
  every random choice made by the built-in pipeline.

  ## Parameters

  - `config` - A `ExkPasswd.Config` struct. Defaults to the default preset.

  ## Returns

  A randomly generated password string.

  ## Examples

      iex> password = ExkPasswd.Password.create()
      ...> is_binary(password) and String.length(password) > 0
      true

      iex> config = ExkPasswd.Config.new!(num_words: 2, separator: "-")
      ...> password = ExkPasswd.Password.create(config)
      ...> String.contains?(password, "-")
      true
  """
  @spec create(Config.t()) :: String.t()
  def create(config \\ Config.new!()) do
    config = Config.validate!(config)
    separator = Token.get_token(config.separator)

    # Select words with optimized O(1) lookup and pre-transformed cases
    words = select_words_optimized(config)

    # Apply custom transforms if configured (extensibility via Transform protocol)
    words = apply_custom_transforms(words, config)

    words
    |> Enum.join(separator)
    |> add_digits(config, separator)
    |> add_padding(config)
  end

  @doc """
  Create a password using a stateful Buffer generator.

  This is an optimized version for batch generation that accepts and returns
  a Buffer state, reducing the number of `:crypto.strong_rand_bytes/1`
  syscalls.

  ## Parameters

  - `config` - A `ExkPasswd.Config` struct
  - `random_state` - A `Buffer.t()` state

  ## Returns

  A tuple of {password, new_random_state}

  ## Examples

      iex> state = ExkPasswd.Buffer.new(1000)
      ...>
      ...> {password, _new_state} =
      ...>   ExkPasswd.Password.create_with_state(ExkPasswd.Config.new!(), state)
      ...>
      ...> is_binary(password) and String.length(password) > 0
      true
  """
  @spec create_with_state(Config.t(), Buffer.t()) :: {String.t(), Buffer.t()}
  def create_with_state(config, random_state) do
    config = Config.validate!(config)
    separator = Token.get_token(config.separator)

    # Select words using the buffered random state
    {words, random_state} = select_words_with_state(config, random_state)

    # Apply custom transforms
    words = apply_custom_transforms(words, config)

    # Generate digits using the buffered random state
    {digits_before, digits_after} = config.digits

    {digits_before_str, random_state} =
      Token.get_number_with_state(digits_before, random_state)

    {digits_after_str, random_state} =
      Token.get_number_with_state(digits_after, random_state)

    # Join words and add digits
    word_string = Enum.join(words, separator)

    password =
      join(digits_before_str, word_string, separator)
      |> join(digits_after_str, separator)
      |> add_padding(config)

    {password, random_state}
  end

  # Stateful word selection using Buffer
  defp select_words_with_state(config, random_state) do
    select_words_with_state_by_case(
      config.case_transform,
      config,
      random_state,
      config.num_words,
      []
    )
  end

  defp select_words_with_state_by_case(_, _, random_state, 0, acc) do
    {Enum.reverse(acc), random_state}
  end

  defp select_words_with_state_by_case(:alternate, config, random_state, remaining, acc) do
    index = config.num_words - remaining
    case_variant = if rem(index, 2) == 0, do: :lower, else: :upper

    {word, random_state} = fetch_word_with_state(config, case_variant, random_state)

    select_words_with_state_by_case(:alternate, config, random_state, remaining - 1, [
      word | acc
    ])
  end

  defp select_words_with_state_by_case(:random, config, random_state, remaining, acc) do
    {is_upper, random_state} = Buffer.random_boolean(random_state)
    case_variant = if is_upper, do: :upper, else: :lower

    {word, random_state} = fetch_word_with_state(config, case_variant, random_state)

    select_words_with_state_by_case(:random, config, random_state, remaining - 1, [word | acc])
  end

  # Handle :invert case separately as it requires post-processing
  defp select_words_with_state_by_case(:invert, config, random_state, remaining, acc) do
    {word, random_state} = fetch_word_with_state(config, :none, random_state)

    select_words_with_state_by_case(:invert, config, random_state, remaining - 1, [
      invert_case(word) | acc
    ])
  end

  # Consolidated handler for simple case transforms that map directly to dictionary variants
  defp select_words_with_state_by_case(case_transform, config, random_state, remaining, acc)
       when case_transform in [:capitalize, :upper, :lower, :none] do
    {word, random_state} = fetch_word_with_state(config, case_transform, random_state)

    select_words_with_state_by_case(case_transform, config, random_state, remaining - 1, [
      word | acc
    ])
  end

  # Optimized word selection using pre-transformed dictionaries
  # This eliminates the need for runtime case transformation
  defp select_words_optimized(%Config{case_transform: :alternate} = config) do
    # Alternate between lower and upper case words
    for i <- 0..(config.num_words - 1) do
      case_variant = if rem(i, 2) == 0, do: :lower, else: :upper
      fetch_word(config, case_variant)
    end
  end

  defp select_words_optimized(%Config{case_transform: :random} = config) do
    # Each word randomly upper or lower
    for _ <- 1..config.num_words do
      case_variant = if Random.boolean(), do: :upper, else: :lower
      fetch_word(config, case_variant)
    end
  end

  # Handle :invert case separately as it requires post-processing
  defp select_words_optimized(%Config{case_transform: :invert} = config) do
    for _ <- 1..config.num_words do
      invert_case(fetch_word(config, :none))
    end
  end

  # Consolidated handler for simple case transforms that map directly to dictionary variants
  defp select_words_optimized(%Config{case_transform: case_transform} = config)
       when case_transform in [:capitalize, :upper, :lower, :none] do
    for _ <- 1..config.num_words do
      fetch_word(config, case_transform)
    end
  end

  # Fetch a word and fail loudly when the dictionary cannot satisfy the config,
  # instead of letting a nil word crash later with an unrelated error.
  defp fetch_word(config, case_variant) do
    Dictionary.random_word_between(
      config.word_length.first,
      config.word_length.last,
      case_variant,
      config.dictionary
    )
    |> validate_word!(config)
  end

  defp fetch_word_with_state(config, case_variant, random_state) do
    {word, new_state} =
      Dictionary.random_word_between_with_state(
        config.word_length.first,
        config.word_length.last,
        case_variant,
        config.dictionary,
        random_state
      )

    {validate_word!(word, config), new_state}
  end

  defp validate_word!(nil, config) do
    raise ArgumentError,
          "no words available in dictionary #{inspect(config.dictionary)} for word_length " <>
            "#{config.word_length.first}..#{config.word_length.last}. Load the dictionary " <>
            "with ExkPasswd.Dictionary.load_custom/2 or adjust word_length."
  end

  defp validate_word!(word, _), do: word

  # Invert case: first letter lowercase, rest uppercase.
  # Dictionary words are validated non-empty, so next_codepoint always succeeds.
  defp invert_case(word) do
    {head, rest} = String.next_codepoint(word)
    String.downcase(head) <> String.upcase(rest)
  end

  defp add_digits(password, config, separator) do
    {digits_before, digits_after} = config.digits

    join(Token.get_number(digits_before), password, separator)
    |> join(Token.get_number(digits_after), separator)
  end

  defp add_padding(password, %{padding: %{to_length: target, char: pool}}) when target > 0 do
    size = String.length(password)

    if size >= target do
      password
    else
      pad_until(password, Token.get_token(pool), target, size, Padding.budget(target, size))
    end
  end

  defp add_padding(password, config) do
    padding_character = Token.get_token(config.padding.char)

    append(Token.get_n_of(padding_character, config.padding.before), password)
    |> append(Token.get_n_of(padding_character, config.padding.after))
  end

  defp pad_until(password, token, target, size, remaining) do
    case Padding.step(target, size, remaining, indicator?(token)) do
      :done ->
        password

      :exhausted ->
        raise ArgumentError, "padding.char cannot reach padding.to_length within the copy limit"

      {:append, count, left} ->
        padded = password <> String.duplicate(token, count)
        pad_until(padded, token, target, String.length(padded), left)
    end
  end

  defp indicator?(<<cp::utf8>>), do: cp in 0x1F1E6..0x1F1FF
  defp indicator?(_), do: false

  # Apply custom transforms using the Transform protocol
  defp apply_custom_transforms(words, config) do
    words
    |> apply_configured_substitutions(config)
    |> apply_meta_transforms(config)
  end

  defp apply_configured_substitutions(words, %{substitution_mode: :none}), do: words

  defp apply_configured_substitutions(words, %{substitutions: substitutions})
       when map_size(substitutions) == 0,
       do: words

  defp apply_configured_substitutions(words, config) do
    transform = %Substitution{map: config.substitutions, mode: config.substitution_mode}
    Enum.map(words, &Transform.apply(transform, &1, config))
  end

  defp apply_meta_transforms(words, config) do
    case Config.get_meta(config, :transforms, []) do
      [] ->
        words

      transforms ->
        Enum.map(words, fn word ->
          Enum.reduce(transforms, word, fn transform, acc ->
            Transform.apply(transform, acc, config)
          end)
        end)
    end
  end

  # Only join words with separator when prefix or suffix is not an empty string.
  defp join("", suffix, _), do: suffix
  defp join(prefix, "", _), do: prefix

  defp join(prefix, suffix, separator) do
    prefix <> separator <> suffix
  end

  # Only join two values when prefix or suffix is not an empty string.
  defp append("", suffix), do: suffix
  defp append(prefix, ""), do: prefix
  defp append(prefix, suffix), do: prefix <> suffix
end
