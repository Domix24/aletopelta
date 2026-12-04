defmodule Aletopelta.Year2026.Day03 do
  @moduledoc """
  Day 3 of Year 2026
  """
  defmodule Common do
    @moduledoc """
    Common part for Day 3
    """

    @type input() :: list(binary())
    @type output() :: non_neg_integer()

    @spec parse_input(input()) :: %{{non_neg_integer(), non_neg_integer()} => :tree}
    def parse_input(input) do
      input
      |> Enum.with_index()
      |> Enum.flat_map(fn {line, index} ->
        line
        |> String.graphemes()
        |> Enum.with_index()
        |> Enum.map(fn {sign, column} -> {{column, index}, to_atom(sign)} end)
      end)
      |> Map.new()
      |> Map.filter(fn {_, value} -> value === :tree end)
    end

    @spec to_atom(binary()) :: :ground | :tree
    defp to_atom("."), do: :ground
    defp to_atom("#"), do: :tree
  end

  defmodule Part1 do
    @moduledoc """
    Part 1 of Day 3
    """
    @spec execute(Common.input(), []) :: Common.output()
    def execute(input, _) do
      input
      |> Common.parse_input()
      |> process()
    end

    defp process(map) do
      Enum.sum_by(map, fn {{kx, ky}, _} ->
        map
        |> Enum.filter(fn {{x, y}, _} -> x > kx and y > ky and x - kx === y - ky end)
        |> Enum.count(&count(&1, map, kx, ky))
      end)
    end

    defp count({{x, _}, _}, map, kx, ky), do: count(x, map, {kx, ky}, x - kx)

    defp count(x, map, {kx, ky}, delta),
      do:
        Enum.count([{0, delta}, {delta, 0}], fn {dx, dy} ->
          Map.get(map, {kx + dx, ky + dy}) === :tree
        end) === 2
  end

  defmodule Part2 do
    @moduledoc """
    Part 2 of Day 3
    """
    @spec execute(Common.input(), []) :: Common.output()
    def execute(input, _) do
      input
      |> Common.parse_input()
      |> process()
    end

    defp process(map) do
      Enum.sum_by(map, fn {key, _} ->
        Enum.count(map, &count(&1, key, map))
      end)
    end

    defp count({{x, y} = position, _}, {kx, ky} = key_position, map),
      do: count(position, key_position, {x - kx, y - ky}, map)

    defp count({x, y}, {kx, ky} = key, {dx, dy} = delta, map),
      do: x >= kx and y > ky and dx + dy > 0 and tree?(map, key, delta)

    defp tree?(map, {kx, ky}, {dx, dy}),
      do:
        Map.get(map, {kx + dx - dy, ky + dx + dy}) === :tree and
          Map.get(map, {kx - dy, ky + dx}) == :tree
  end
end
