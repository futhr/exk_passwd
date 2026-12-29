alias ExkPasswd.{Config, Dictionary, Password}

# Keep the body at four graphemes so every call has the same shortfall.
Dictionary.load_custom(:padding_example, ["lime"])

jobs =
  for {name, token, target} <- [
        {"ASCII to 63", "!", 63},
        {"ASCII to 999", "!", 999},
        {"Emoji to 63", "🌿", 63},
        {"Regional indicator to 63", "🇸", 63}
      ],
      into: %{} do
    config =
      Config.new!(
        dictionary: :padding_example,
        word_length: 4..4,
        num_words: 1,
        case_transform: :lower,
        digits: {0, 0},
        padding: %{char: token, to_length: target}
      )

    ^target = String.length(Password.create(config))
    {name, fn -> Password.create(config) end}
  end

File.mkdir_p!("bench/output")

Benchee.run(jobs,
  time: 5,
  warmup: 2,
  memory_time: 2,
  formatters: [
    Benchee.Formatters.Console,
    {Benchee.Formatters.Markdown, file: "bench/output/padding.md"}
  ]
)
