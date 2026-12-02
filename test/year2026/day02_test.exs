defmodule AletopeltaTest.Year2026.Day02 do
  use ExUnit.Case, async: true
  alias Aletopelta.Year2026.Day02, as: Solution

  test "is part1 working" do
    assert Belodon.solve(Solution, :part1) == 3341
  end

  test "is part2 working" do
    assert Belodon.solve(Solution, :part2) == 5497
  end
end
