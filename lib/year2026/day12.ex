defmodule Aletopelta.Year2026.Day12 do
  @moduledoc """
  Day 12 of Year 2026
  """
  defmodule Common do
    @moduledoc """
    Common part for Day 12
    """

    @type input() :: list(binary())
    @type output() :: none()
    @type grid() :: %{coord() => binary()}
    @type coord() :: {non_neg_integer(), non_neg_integer()}
    @type rooms() :: %{binary() => %{size: non_neg_integer(), template: grid(), maze: grid()}}

    @spec parse_input(input()) :: rooms()
    def parse_input(input) do
      input
      |> Enum.reject(&(&1 == ""))
      |> split_room_blocks()
      |> Map.new(fn {name, grid_lines} -> {name, parse_room_grids(grid_lines)} end)
    end

    defp split_room_blocks(lines),
      do:
        Enum.chunk_while(lines, nil, &split_room/2, fn
          nil -> {:cont, nil}
          {name, buf} -> {:cont, {name, Enum.reverse(buf)}, nil}
        end)

    defp split_room(line, acc) do
      case Regex.run(~r"^Room \"(.+)\":\s*$", line) do
        [_, name] ->
          emit_and_start(acc, name)

        nil ->
          if acc == nil do
            {:cont, nil}
          else
            {name, buf} = acc
            {:cont, {name, [line | buf]}}
          end
      end
    end

    defp emit_and_start(nil, new_name), do: {:cont, {new_name, []}}

    defp emit_and_start({prev_name, buf}, new_name),
      do: {:cont, {prev_name, Enum.reverse(buf)}, {new_name, []}}

    defp parse_room_grids(grid_lines) do
      total = length(grid_lines)
      n = div(total, 2)

      {template_lines, maze_lines} = Enum.split(grid_lines, n)

      %{
        size: n,
        template: lines_to_grid(template_lines, &String.graphemes/1),
        maze: lines_to_grid(maze_lines, &String.graphemes/1)
      }
    end

    defp lines_to_grid(lines, to_cells) do
      for {line, r} <- Enum.with_index(lines),
          {cell, c} <- to_cells(line, to_cells),
          into: %{} do
        {{r, c}, cell}
      end
    end

    defp to_cells(line, to_cells),
      do:
        line
        |> to_cells.()
        |> Enum.with_index()

    @spec expand(rooms(), non_neg_integer()) :: %{
            binary() => %{{atom(), atom()} => non_neg_integer()}
          }
    def expand(rooms, iterations) do
      base = Map.new(rooms, fn {name, room} -> {name, maze_port_costs(room)} end)

      Enum.reduce(1..iterations//1, base, fn _, acc ->
        expand_level(rooms, acc)
      end)
    end

    defp expand_level(rooms, prev_costs) do
      Map.new(rooms, fn {name, room} ->
        {name, room_port_costs(room, prev_costs)}
      end)
    end

    defp room_port_costs(%{size: n, template: template}, prev_costs) do
      graph = build_port_graph(n, template, prev_costs)
      outer_ports = boundary_ports(n)

      for {side_a, cell_a} <- outer_ports,
          {side_b, cell_b} <- outer_ports,
          side_a != side_b,
          dist = dijkstra_distance(graph, {cell_a, side_a}, {cell_b, side_b}),
          is_integer(dist),
          into: %{} do
        {{side_a, side_b}, dist}
      end
    end

    defp dijkstra_distance(graph, start, goal) do
      pq = :gb_trees.insert({0, start}, true, :gb_trees.empty())
      best = %{start => 0}
      do_dijkstra(graph, pq, best, goal)
    end

    defp do_dijkstra(graph, pq, best, goal) do
      if :gb_trees.is_empty(pq) do
        nil
      else
        {{dist, node}, _, rest_pq} = :gb_trees.take_smallest(pq)

        cond do
          node == goal ->
            dist

          dist > Map.get(best, node, dist) ->
            do_dijkstra(graph, rest_pq, best, goal)

          true ->
            {next_pq, next_best} =
              graph
              |> Map.get(node, [])
              |> Enum.reduce({rest_pq, best}, &reduce_tree(&1, &2, dist))

            do_dijkstra(graph, next_pq, next_best, goal)
        end
      end
    end

    defp reduce_tree({next_node, weight}, {q, b}, dist) do
      new_dist = dist + weight

      if new_dist < Map.get(b, next_node, :infinity) do
        q_updated = :gb_trees.insert({new_dist, next_node}, true, q)
        {q_updated, Map.put(b, next_node, new_dist)}
      else
        {q, b}
      end
    end

    defp build_port_graph(n, template, prev_costs) do
      internal_edges = internal_edges(n, template, prev_costs)

      seam_list =
        (leftright_seams(n) ++ topdown_seams(n))
        |> List.flatten()
        |> Enum.map(fn {from, to_edge} -> {from, [to_edge]} end)

      Enum.reduce(internal_edges ++ seam_list, %{}, fn {from, edges}, acc ->
        Map.update(acc, from, edges, &(edges ++ &1))
      end)
    end

    defp topdown_seams(n) do
      for r <- 0..(n - 2), c <- 0..(n - 1) do
        [
          {{{r, c}, :bottom}, {{{r + 1, c}, :top}, 1}},
          {{{r + 1, c}, :top}, {{{r, c}, :bottom}, 1}}
        ]
      end
    end

    defp leftright_seams(n) do
      for r <- 0..(n - 1), c <- 0..(n - 2) do
        [
          {{{r, c}, :right}, {{{r, c + 1}, :left}, 1}},
          {{{r, c + 1}, :left}, {{{r, c}, :right}, 1}}
        ]
      end
    end

    defp internal_edges(n, template, prev_costs) do
      for r <- 0..(n - 1),
          c <- 0..(n - 1),
          sub_name = Map.fetch!(template, {r, c}),
          sub_costs = Map.get(prev_costs, sub_name, %{}),
          {{s_from, s_to}, cost} <- sub_costs do
        {{{r, c}, s_from}, [{{{r, c}, s_to}, cost}]}
      end
    end

    defp maze_port_costs(%{size: n, maze: maze}) do
      ports = boundary_ports(n)

      for {side_a, start} <- ports,
          {side_b, goal} <- ports,
          side_a != side_b,
          walkable?(maze, start) and walkable?(maze, goal),
          dist = bfs_distance(maze, start, goal),
          is_integer(dist),
          into: %{} do
        {{side_a, side_b}, dist}
      end
    end

    defp bfs_distance(grid, start, goal) do
      queue = :queue.from_list([{start, 0}])
      visited = MapSet.new([start])
      do_bfs(grid, queue, visited, goal)
    end

    defp do_bfs(grid, queue, visited, goal) do
      case :queue.out(queue) do
        {:empty, _} ->
          nil

        {{:value, {pos, dist}}, rest} ->
          if pos == goal do
            dist
          else
            {q2, vis2} =
              pos
              |> ortho_neighbors()
              |> Enum.reduce({rest, visited}, &reduce_bfs(&1, &2, grid, dist))

            do_bfs(grid, q2, vis2, goal)
          end
      end
    end

    defp reduce_bfs(next_pos, {q, vis}, grid, dist) do
      if not MapSet.member?(vis, next_pos) and walkable?(grid, next_pos) do
        {:queue.in({next_pos, dist + 1}, q), MapSet.put(vis, next_pos)}
      else
        {q, vis}
      end
    end

    defp ortho_neighbors({r, c}), do: [{r - 1, c}, {r + 1, c}, {r, c - 1}, {r, c + 1}]

    defp walkable?(grid, pos), do: Map.get(grid, pos, "#") != "#"

    defp boundary_ports(n) do
      mid = div(n, 2)

      [
        {:top, {0, mid}},
        {:right, {mid, n - 1}},
        {:bottom, {n - 1, mid}},
        {:left, {mid, 0}}
      ]
    end
  end

  defmodule Part1 do
    @moduledoc """
    Part 1 of Day 12
    """
    @spec execute(Common.input(), []) :: Common.output()
    def execute(input, _) do
      input
      |> Common.parse_input()
      |> Common.expand(8 + 1)
      |> Map.fetch!("T")
      |> Map.fetch!({:left, :right})
    end
  end

  defmodule Part2 do
    @moduledoc """
    Part 2 of Day 12
    """
    @spec execute(Common.input(), []) :: Common.output()
    def execute(_, _) do
      0
    end
  end
end
