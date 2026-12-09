defmodule AletopeltaTest.Year2026.Day08 do
  use ExUnit.Case, async: true
  alias Aletopelta.Year2026.Day08, as: Solution

  test "is part1 working" do
    assert Belodon.solve(Solution, :part1) == "mfbscpmknbskmfbs"
  end

  test "is part2 working" do
    assert Belodon.solve(Solution, :part2) == "kcpmmksbnkcpbfmb"
  end
end
