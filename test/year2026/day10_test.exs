defmodule AletopeltaTest.Year2026.Day10 do
  use ExUnit.Case, async: true
  alias Aletopelta.Year2026.Day10, as: Solution

  test "is part1 working" do
    assert Belodon.solve(Solution, :part1) == 53_528_903_680
  end

  test "is part2 working" do
    assert Belodon.solve(Solution, :part2) == 1_182_799_800
  end
end
