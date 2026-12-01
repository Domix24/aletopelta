defmodule Aletopelta.Year2026.Day01 do
  @moduledoc """
  Day 1 of Year 2026
  """
  defmodule Common do
    @moduledoc """
    Common part for Day 1
    """

    @type input() :: list(binary())
    @type output() :: number()
    @type numberlist() :: list({number(), number()})

    @spec parse_input(input()) :: numberlist()
    def parse_input(input) do
      input
      |> Enum.map(&String.to_integer/1)
      |> Enum.frequencies()
      |> Enum.group_by(&elem(&1, 1), &elem(&1, 0))
      |> Enum.flat_map(fn {freq, nums} -> Enum.map(nums, &{freq, &1}) end)
    end

    @spec multiply(numberlist()) :: output()
    def multiply(numberlist),
      do:
        numberlist
        |> Enum.take(3)
        |> Enum.map(&elem(&1, 1))
        |> Enum.reduce(&Kernel.*/2)
  end

  defmodule Part1 do
    @moduledoc """
    Part 1 of Day 1
    """
    @spec execute(Common.input(), []) :: Common.output()
    def execute(input, _) do
      input
      |> Common.parse_input()
      |> Enum.sort(fn {freq1, _}, {freq2, _} -> freq1 > freq2 end)
      |> Common.multiply()
    end
  end

  defmodule Part2 do
    @moduledoc """
    Part 2 of Day 1
    """
    @spec execute(Common.input(), []) :: Common.output()
    def execute(input, _) do
      input
      |> Common.parse_input()
      |> Enum.sort(fn {freq1, _}, {freq2, _} -> freq1 < freq2 end)
      |> Common.multiply()
    end
  end
end
