defmodule AletopeltaTest.Year2026.Day03 do
  use ExUnit.Case, async: true
  alias Aletopelta.Year2026.Day03, as: Solution

  test "is part1 working" do
    assert Belodon.solve(Solution, :part1) == 275
  end

  test "is part2 working" do
    assert Belodon.solve(Solution, :part2) == 906
  end
end
