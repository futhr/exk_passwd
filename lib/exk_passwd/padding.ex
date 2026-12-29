defmodule ExkPasswd.Padding do
  @moduledoc false

  @doc """
  Limits the number of copies for a target and the initial grapheme count.

  A regional indicator can pair with the last character of the body.
  Allow two copies per missing grapheme, even across that boundary.

      iex> ExkPasswd.Padding.budget(12, 8)
      8
  """
  @spec budget(non_neg_integer(), non_neg_integer()) :: non_neg_integer()
  def budget(target, size), do: 2 * max(target - size, 0)

  @doc """
  Decides whether to finish, append more copies or reject a short result.

  Set `paired` for a single regional indicator. An odd run of indicators
  can fill the gap in one append. If it joins a preceding indicator, one
  further copy fits the budget.

  Measure the entire string after appending and pass the new count and
  remaining budget to the next call.

      iex> ExkPasswd.Padding.step(12, 8, 8, false)
      {:append, 4, 4}
      iex> ExkPasswd.Padding.step(12, 8, 8, true)
      {:append, 7, 1}
      iex> ExkPasswd.Padding.step(12, 12, 0, false)
      :done
      iex> ExkPasswd.Padding.step(12, 11, 0, false)
      :exhausted
  """
  @spec step(non_neg_integer(), non_neg_integer(), non_neg_integer(), boolean()) ::
          :done | :exhausted | {:append, pos_integer(), non_neg_integer()}
  def step(target, size, remaining, paired) do
    missing = target - size

    cond do
      missing <= 0 ->
        :done

      missing > remaining ->
        :exhausted

      true ->
        copies = if paired, do: min(remaining, 2 * missing - 1), else: missing
        {:append, copies, remaining - copies}
    end
  end
end
