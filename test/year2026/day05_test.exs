defmodule AletopeltaTest.Year2026.Day05 do
  use ExUnit.Case, async: true
  alias Aletopelta.Year2026.Day05, as: Solution

  test "is part1 working" do
    assert Belodon.solve(Solution, :part1) == 19_096
  end

  test "is part2 working" do
    assert Belodon.solve(Solution, :part2) == 40_829_482
  end
end
