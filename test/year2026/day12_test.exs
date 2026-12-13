defmodule AletopeltaTest.Year2026.Day12 do
  use ExUnit.Case, async: true
  alias Aletopelta.Year2026.Day12, as: Solution

  test "is part1 working" do
    assert Belodon.solve(Solution, :part1) == 848_803_100_893_292
  end

  test "is part2 working" do
    assert Belodon.solve(Solution, :part2) == 0
  end
end
