defmodule AletopeltaTest.Year2026.Day06 do
  use ExUnit.Case, async: true
  alias Aletopelta.Year2026.Day06, as: Solution

  test "is part1 working" do
    assert Belodon.solve(Solution, :part1) == 513
  end

  test "is part2 working" do
    assert Belodon.solve(Solution, :part2) == {45, 36}
  end
end
