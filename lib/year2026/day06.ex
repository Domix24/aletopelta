defmodule Aletopelta.Year2026.Day06 do
  @moduledoc """
  Day 6 of Year 2026
  """
  defmodule Common do
    @moduledoc """
    Common part for Day 6
    """

    @type input() :: list(binary())
    @type output() :: none()
    @type coord() :: {non_neg_integer(), non_neg_integer()}
    @type id() :: non_neg_integer()
    @type grid() :: %{id() => coord()}

    @spec parse_input(input()) :: grid()
    def parse_input(input) do
      adjacents =
        Enum.reduce(input, Map.new(), fn line, adjacents ->
          [light | lights] =
            line
            |> String.split(["-", ","])
            |> Enum.map(&String.to_integer/1)

          Enum.reduce(lights, adjacents, &fill_initial(&1, &2, light))
        end)

      {corner, _} = Enum.find(adjacents, &(MapSet.size(elem(&1, 1)) == 2))

      do_build_grid(adjacents, 0, [corner], Map.new())
    end

    defp fill_initial(sublight, adjacents, light),
      do:
        adjacents
        |> Map.update(light, MapSet.new([sublight]), &MapSet.put(&1, sublight))
        |> Map.update(sublight, MapSet.new([light]), &MapSet.put(&1, light))

    defp do_build_grid(_, _, [], grid), do: grid

    defp do_build_grid(adjacents, 0, [corner], grid) do
      grid = Map.put(grid, corner, {0, 0})
      lights = Map.fetch!(adjacents, corner)
      do_build_grid(adjacents, 1, lights, grid)
    end

    defp do_build_grid(adjacents, 1, lights, grid) do
      grid =
        grid
        |> Map.put(Enum.at(lights, 0), {1, 0})
        |> Map.put(Enum.at(lights, 1), {0, 1})

      lights =
        lights
        |> Enum.map(&adjacents[&1])
        |> Enum.reduce(&MapSet.union/2)
        |> Enum.reject(&grid[&1])

      do_build_grid(adjacents, 2, lights, grid)
    end

    defp do_build_grid(adjacents, distance, lights, grid) do
      grid = Enum.reduce(lights, grid, &build_grid(&1, &2, adjacents))

      lights =
        lights
        |> Enum.map(&adjacents[&1])
        |> Enum.reduce(&MapSet.union/2)
        |> Enum.reject(&grid[&1])

      do_build_grid(adjacents, distance + 1, lights, grid)
    end

    defp build_grid(light, grid, adjacents) do
      points =
        adjacents
        |> Map.fetch!(light)
        |> Enum.map(&grid[&1])
        |> Enum.reject(&is_nil/1)
        |> Enum.sort()

      case points do
        [{x, 0}] -> Map.put(grid, light, {x + 1, 0})
        [{0, y}] -> Map.put(grid, light, {0, y + 1})
        [{_, y1}, {x2, _}] -> Map.put(grid, light, {x2, y1})
      end
    end
  end

  defmodule Part1 do
    @moduledoc """
    Part 1 of Day 6
    """
    @spec execute(Common.input(), []) :: Common.id()
    def execute(input, _) do
      grid = Common.parse_input(input)

      {x, y} =
        grid
        |> Map.values()
        |> Enum.max()

      grid
      |> Enum.find(fn {_, v} -> v === {div(x, 2), div(y, 2)} end)
      |> elem(0)
    end
  end

  defmodule Part2 do
    @moduledoc """
    Part 2 of Day 6
    """
    @spec execute(Common.input(), []) :: Common.coord()
    def execute(input, _) do
      new_grid =
        input
        |> Common.parse_input()
        |> transforms()
        |> Enum.find(
          &(substract(&1[2], &1[1]) === {29 - 47, 59 - 30} and
              substract(&1[3], &1[2]) === {56 - 29, 35 - 59})
        )

      {47, 30}
      |> substract(new_grid[1])
      |> add(new_grid[2026])
    end

    defp transforms(grid) do
      rotations =
        grid
        |> Stream.iterate(&rotate/1)
        |> Stream.take(4)

      grid
      |> flip()
      |> Stream.iterate(&rotate/1)
      |> Stream.take(4)
      |> Stream.concat(rotations)
    end

    defp add({x1, y1}, {x2, y2}), do: {x1 + x2, y1 + y2}
    defp substract({x1, y1}, {x2, y2}), do: {x1 - x2, y1 - y2}

    defp rotate(grid), do: Map.new(grid, fn {light, {x, y}} -> {light, {y, -x}} end)
    defp flip(grid), do: Map.new(grid, fn {light, {x, y}} -> {light, {x, -y}} end)
  end
end
