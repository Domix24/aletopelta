defmodule AletopeltaTest.Year2026.Day09 do
  use ExUnit.Case, async: true
  alias Aletopelta.Year2026.Day09, as: Solution

  test "is part1 working" do
    assert Belodon.solve(Solution, :part1) == 8_071_106_047
  end

  test "is part2 working" do
    assert Belodon.solve(Solution, :part2) == 8_727_748_322
  end
end
