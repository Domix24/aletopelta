defmodule AletopeltaTest.Year2026.Day07 do
  use ExUnit.Case, async: true
  alias Aletopelta.Year2026.Day07, as: Solution

  test "is part1 working" do
    assert Belodon.solve(Solution, :part1) == {19_385, 14_297}
  end

  test "is part2 working" do
    assert Belodon.solve(Solution, :part2) == {12_302, 19_857}
  end
end
