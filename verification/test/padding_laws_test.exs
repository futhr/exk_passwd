defmodule ExkPasswd.Verification.PaddingLawsTest do
  use ExUnit.Case

  alias ExkPasswd.Padding
  alias ExkPasswd.Verification.PaddingLaws

  test "all five arithmetic laws hold without assumptions about a custom model" do
    program = Sequent.Program.new(own: [Padding, PaddingLaws])
    assert {:ok, answers} = Sequent.Check.run(program, [PaddingLaws], jobs: 1)
    assert length(answers) == 5
    for answer <- answers, do: assert(answer.verdict == :proved, inspect(answer))
  end
end
