# How many copies can padding add?

One regional indicator can join the previous one to form a flag.
A body ending in one indicator can need two more indicators to gain
a single grapheme. The renderer measures the whole result after each
append. It has a budget of two copies for each grapheme initially
missing. It raises if the next append would exceed that budget.

[Sequent](https://github.com/futhr/sequent) compiles the production
[decision functions](../lib/exk_passwd/padding.ex) with
[five laws](lib/padding_laws.ex). For nonnegative integer inputs they check
the following properties.

- A step finishes exactly when the measured count reaches the minimum.
- Each append spends a positive number of copies, leaves a smaller
  nonnegative budget and covers at least the current shortfall in copies.
- For a single regional indicator, the first append asks for one fewer
  than twice the shortfall. This fills the gap unless the first indicator
  joins the preceding word. For other tokens it asks for the shortfall.
- The initial budget is twice the shortfall, or zero for a long enough body.
- If the suffix has added at least one grapheme per complete pair of
  copies so far, the next request fits the remaining budget.

The last property has a premise. The proof does not implement Unicode
segmentation. The [renderer tests](../test/exk_passwd/minimum_padding_test.exs)
exercise flags, combining marks, emoji sequences, digits and empty pools.
These checks cover formatting only. They say nothing about the choice
of symbols or password strength.

## Run locally

Use Elixir 1.20 from this directory. The setup command installs cvc5 and
Ethos. The solver and this project stay out of the Hex package.

```sh
export MIX_ENV=test
mix deps.get --check-locked
mix hex.audit
mix format --check-formatted
mix compile --warnings-as-errors
mix sequent.setup
mix test --seed 23
```
