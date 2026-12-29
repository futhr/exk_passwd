defmodule ExkPasswd.Verification.PaddingLaws do
  @moduledoc false
  use Sequent, check: :contracts

  alias ExkPasswd.Padding

  law stopping(
        target :: non_neg_integer(),
        size :: non_neg_integer(),
        left :: non_neg_integer(),
        paired :: boolean()
      ) do
    complete = size >= target
    complete == (Padding.step(target, size, left, paired) == :done)
  end

  law progress(
        target :: non_neg_integer(),
        size :: non_neg_integer(),
        left :: non_neg_integer(),
        paired :: boolean()
      ) do
    case Padding.step(target, size, left, paired) do
      {:append, copies, next} ->
        size + copies >= target and copies > 0 and next >= 0 and next < left and
          copies + next == left

      :exhausted ->
        size + left < target

      :done ->
        true
    end
  end

  law first(target :: non_neg_integer(), size :: non_neg_integer(), paired :: boolean()) do
    limit = Padding.budget(target, size)
    missing = target - size

    case Padding.step(target, size, limit, paired) do
      {:append, copies, _} ->
        if paired, do: copies + 1 == 2 * missing, else: copies == missing

      other ->
        other == :done and target <= size
    end
  end

  law initial(target :: non_neg_integer(), size :: non_neg_integer()) do
    limit = Padding.budget(target, size)

    limit >= 0 and (target <= size or limit == 2 * (target - size)) and
      (target > size or limit == 0)
  end

  # If the suffix adds at least one grapheme per pair of copies so far,
  # the remaining budget can always cover the next request.
  law pairs(
        target :: non_neg_integer(),
        original :: non_neg_integer(),
        size :: non_neg_integer(),
        used :: non_neg_integer(),
        paired :: boolean()
      ) do
    remaining = Padding.budget(target, original) - used

    remaining < 0 or 2 * (size - original) < used - 1 or
      Padding.step(target, size, remaining, paired) != :exhausted
  end
end
