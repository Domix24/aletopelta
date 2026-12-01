defmodule AletopeltaTest.Year2026.Day01 do
  use ExUnit.Case, async: true
  alias Aletopelta.Year2026.Day01, as: Solution

  test "is part1 working" do
    assert Belodon.solve(Solution, :part1) == 609_261_609
  end

  test "is part2 working" do
    assert Belodon.solve(Solution, :part2) == 136_550_880
  end
end
