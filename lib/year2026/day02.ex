defmodule Aletopelta.Year2026.Day02 do
  @moduledoc """
  Day 2 of Year 2026
  """
  defmodule Common do
    @moduledoc """
    Common part for Day 2
    """

    @type input() :: list(binary())
    @type output() :: none()

    @spec parse_input(input()) :: list(atom())
    def parse_input(input) do
      input
      |> Enum.at(0)
      |> String.split("", trim: true)
      |> Enum.map(fn letter ->
        [letter]
        |> Enum.flat_map(&~w"#{&1}"a)
        |> Enum.at(0)
      end)
    end

    defp idx(:r), do: 1
    defp idx(:o), do: 2
    defp idx(:y), do: 3
    defp idx(:g), do: 4
    defp idx(:b), do: 5
    defp idx(:v), do: 6

    @spec follow_distance(list(atom())) :: number()
    def follow_distance(program) do
      program
      |> Enum.reduce({:r, 0}, fn
        actual, {actual, distance} -> {actual, distance + 6}
        actual, {last, distance} -> {actual, distance + rem(idx(actual) - idx(last) + 6, 6)}
      end)
      |> elem(1)
    end
  end

  defmodule Part1 do
    @moduledoc """
    Part 1 of Day 2
    """
    @spec execute(Common.input(), []) :: Common.output()
    def execute(input, _) do
      input
      |> Common.parse_input()
      |> Common.follow_distance()
    end
  end

  defmodule Part2 do
    @moduledoc """
    Part 2 of Day 2
    """
    @spec execute(Common.input(), []) :: Common.output()
    def execute(input, _) do
      input
      |> Common.parse_input()
      |> Enum.sort_by(&idx/1)
      |> Common.follow_distance()
    end

    defp idx(:r), do: 1
    defp idx(:v), do: 2
    defp idx(:b), do: 3
    defp idx(:g), do: 4
    defp idx(:y), do: 5
    defp idx(:o), do: 6
  end
end
