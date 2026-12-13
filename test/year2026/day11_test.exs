defmodule AletopeltaTest.Year2026.Day11 do
  use ExUnit.Case, async: true
  alias Aletopelta.Year2026.Day11, as: Solution

  test "is part1 working" do
    assert Belodon.solve(Solution, :part1) == 1_475_537_180
  end

  test "is part2 working" do
    assert Belodon.solve(Solution, :part2) == 126_348_086_870_458
  end
end
