defmodule Aletopelta.Year2026.Day10 do
  @moduledoc """
  Day 10 of Year 2026
  """
  defmodule Common do
    @moduledoc """
    Common part for Day 10
    """

    @type input() :: list(binary())
    @type output() :: non_neg_integer()
    @type coord() :: {non_neg_integer(), non_neg_integer()}
    @type region() :: %{coord() => binary()}

    @spec parse_input(input()) :: list(region())
    def parse_input(input) do
      input
      |> Enum.chunk_by(&(&1 == ""))
      |> Enum.reject(&(&1 == [""]))
      |> Enum.map(&parse_region/1)
    end

    defp parse_region(region),
      do:
        region
        |> Enum.with_index(fn line, y ->
          line
          |> String.graphemes()
          |> Enum.with_index(fn symbol, x -> {{x, y}, symbol} end)
        end)
        |> Enum.flat_map(& &1)
        |> Map.new()

    @spec do_score(region(), output(), :p1 | :p2) :: output()
    def do_score(region, accum, part), do: score(region, accum, part == :p2)

    defp score(region, accum, group?), do: score(region, group?) * accum
    defp score(region, group?), do: traverse(region, group?)

    defp traverse(region, false),
      do:
        region
        |> Enum.filter(fn {_, symbol} -> symbol == "@" end)
        |> Enum.sum_by(&fewest([elem(&1, 0)], region))

    defp traverse(region, true),
      do:
        region
        |> Enum.filter(&(elem(&1, 1) == "@"))
        |> Enum.map(&elem(&1, 0))
        |> fewest(region)

    defp fewest(positions, region) do
      start_key = key(positions)
      dists = shelter_distances(region)
      h0 = heuristic(start_key, dists)
      buckets = %{h0 => [start_key]}
      best_g = %{start_key => 0}

      astar(buckets, best_g, dists, region, h0)
    end

    defp heuristic(points, dists),
      do:
        points
        |> Enum.map(&Map.get(dists, &1, 1_000_000))
        |> Enum.max(fn -> 0 end)

    defp astar(buckets, best_g, dists, region, f) do
      case Map.get(buckets, f) do
        nil ->
          next_f =
            buckets
            |> Map.keys()
            |> Enum.filter(&(&1 > f))
            |> Enum.min(fn -> nil end)

          if next_f, do: astar(buckets, best_g, dists, region, next_f), else: 0

        [] ->
          astar(Map.delete(buckets, f), best_g, dists, region, f)

        [points | rest] ->
          buckets = if rest == [], do: Map.delete(buckets, f), else: Map.put(buckets, f, rest)

          g = Map.get(best_g, points)
          h = heuristic(points, dists)

          dispatch_astar(g, h, f, buckets, best_g, dists, region, points)
      end
    end

    defp dispatch_astar(g, h, f, buckets, best_g, dists, region, points) do
      cond do
        g + h != f ->
          astar(buckets, best_g, dists, region, f)

        h == 0 and allin?(points, region) ->
          g

        true ->
          next_g = g + 1

          {next_buckets, next_best_g} =
            Enum.reduce(
              [{-1, 0}, {0, -1}, {0, 1}, {1, 0}],
              {buckets, best_g},
              &reduce_astar(&1, &2, points, region, dists, next_g)
            )

          astar(next_buckets, next_best_g, dists, region, f)
      end
    end

    defp reduce_astar(dir, {b_acc, g_acc}, points, region, dists, next_g) do
      nxt = move(dir, points, region)
      prev_g = Map.get(g_acc, nxt)

      if is_nil(prev_g) or next_g < prev_g do
        nh = heuristic(nxt, dists)
        nf = next_g + nh
        b_updated = Map.update(b_acc, nf, [nxt], &[nxt | &1])
        {b_updated, Map.put(g_acc, nxt, next_g)}
      else
        {b_acc, g_acc}
      end
    end

    defp shelter_distances(region) do
      shelterslist = for {coord, "S"} <- region, do: coord
      shelters = MapSet.new(shelterslist)

      initial_queue = Enum.map(shelters, &{&1, 0})
      initial_dist = Map.new(shelters, &{&1, 0})

      reverse_bfs(initial_queue, initial_dist, region)
    end

    defp reverse_bfs([], dist, _), do: dist

    defp reverse_bfs([{coord, d} | rest], dist, region) do
      sides = sides(coord, region, dist)

      next_distsmap = Map.new(sides, &{&1, d + 1})
      next_dist = Map.merge(dist, next_distsmap)
      next_queue = rest ++ Enum.map(sides, &{&1, d + 1})
      reverse_bfs(next_queue, next_dist, region)
    end

    defp sides(coord, region, dist) do
      for {dx, dy} <- [{-1, 0}, {0, -1}, {0, 1}, {1, 0}],
          next = {elem(coord, 0) + dx, elem(coord, 1) + dy},
          Map.get(region, next, "#") != "#",
          not is_map_key(dist, next),
          do: next
    end

    defp move({dx, dy}, points, region),
      do:
        points
        |> Enum.map(fn {px, py} = point ->
          new_point = {px + dx, py + dy}

          case Map.get(region, new_point, "#") do
            "#" -> point
            _ -> new_point
          end
        end)
        |> key()

    defp key(positions), do: Enum.sort(positions)

    defp allin?(points, region),
      do:
        Enum.all?(points, &(Map.get(region, &1, "#") == "S")) and
          length(Enum.uniq(points)) == length(points)
  end

  defmodule Part1 do
    @moduledoc """
    Part 1 of Day 10
    """
    @spec execute(Common.input(), []) :: Common.output()
    def execute(input, _) do
      input
      |> Common.parse_input()
      |> Enum.reduce(1, &Common.do_score(&1, &2, :p1))
    end
  end

  defmodule Part2 do
    @moduledoc """
    Part 2 of Day 10
    """
    @spec execute(Common.input(), []) :: Common.output()
    def execute(input, _) do
      input
      |> Common.parse_input()
      |> Enum.reduce(1, &Common.do_score(&1, &2, :p2))
    end
  end
end
