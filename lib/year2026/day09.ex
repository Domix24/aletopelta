defmodule Aletopelta.Year2026.Day09 do
  @moduledoc """
  Day 9 of Year 2026
  """
  defmodule Common do
    @moduledoc """
    Common part for Day 9
    """

    @type input() :: list(binary())
    @type output() :: non_neg_integer()
    @type parse() :: %{
            edges: tuple(),
            cells: tuple(),
            rows: non_neg_integer(),
            cols: non_neg_integer(),
            total_traces: non_neg_integer()
          }

    @costs %{
      ?| => 2,
      ?- => 3,
      ?F => 5,
      ?7 => 7,
      ?L => 11,
      ?J => 13
    }

    @dirs_to_char %{
      {true, false, true, false} => ?|,
      {false, true, false, true} => ?-,
      {false, true, true, false} => ?F,
      {false, false, true, true} => ?7,
      {true, true, false, false} => ?L,
      {true, false, false, true} => ?J
    }

    @char_to_dirs %{
      ?| => {1, 0, 1, 0},
      ?- => {0, 1, 0, 1},
      ?F => {0, 1, 1, 0},
      ?7 => {0, 0, 1, 1},
      ?L => {1, 1, 0, 0},
      ?J => {1, 0, 0, 1},
      ?# => {0, 0, 0, 0}
    }

    @spec parse_input(input()) :: parse()
    def parse_input(input) do
      [head | _] = lines = input

      rows = length(lines)
      cols = String.length(head)
      n = rows * cols

      cells_list =
        for line <- lines, ch <- String.to_charlist(line) do
          ch
        end

      cells = List.to_tuple(cells_list)

      build_edges(n, cells, cols, rows, cells_list)
    end

    defp build_edges(n, cells, cols, rows, cells_list) do
      total_traces = Enum.count(cells_list, &(&1 != ?#))
      edges = Tuple.duplicate(2, 2 * n)

      new_edges = Enum.reduce(0..(n - 1), edges, &build_edge(&1, &2, cells, cols, rows))

      case new_edges do
        :conflict ->
          raise "Invalid puzzle input"

        valid_edges ->
          %{edges: valid_edges, cells: cells, rows: rows, cols: cols, total_traces: total_traces}
      end
    end

    defp build_edge(idx, acc, cells, cols, rows) do
      ch = elem(cells, idx)

      if ch == ?. do
        acc
      else
        r = div(idx, cols)
        c = rem(idx, cols)
        {u, rt, d, lt} = Map.fetch!(@char_to_dirs, ch)

        acc
        |> set_dir(r, c, :up, u, rows, cols)
        |> set_dir(r, c, :right, rt, rows, cols)
        |> set_dir(r, c, :down, d, rows, cols)
        |> set_dir(r, c, :left, lt, rows, cols)
      end
    end

    @spec process(parse(), atom()) :: output()
    def process(input, :part1), do: part1(input)
    def process(input, :part2), do: part2(input)

    defp part1(state) do
      {:ok, edges} = propagate_local(state.edges, state.cells, state.rows, state.cols)
      score(edges, state.cells, state.rows, state.cols)
    end

    defp part2(state) do
      {:ok, edges} = search(state.edges, state.cells, state.rows, state.cols, state.total_traces)
      score(edges, state.cells, state.rows, state.cols)
    end

    defp h_idx(r, c, cols), do: r * cols + c
    defp v_idx(r, c, rows, cols), do: rows * cols + r * cols + c

    defp get_dir(edges, r, c, :up, rows, cols),
      do: if(r == 0, do: 0, else: elem(edges, v_idx(r - 1, c, rows, cols)))

    defp get_dir(edges, r, c, :down, rows, cols),
      do: if(r + 1 == rows, do: 0, else: elem(edges, v_idx(r, c, rows, cols)))

    defp get_dir(edges, r, c, :left, _, cols),
      do: if(c == 0, do: 0, else: elem(edges, h_idx(r, c - 1, cols)))

    defp get_dir(edges, r, c, :right, _, cols),
      do: if(c + 1 == cols, do: 0, else: elem(edges, h_idx(r, c, cols)))

    defp set_dir(:conflict, _, _, _, _, _, _), do: :conflict

    defp set_dir(edges, r, c, :up, val, rows, cols) do
      if r == 0 do
        if val == 0, do: edges, else: :conflict
      else
        set_edge(edges, v_idx(r - 1, c, rows, cols), val)
      end
    end

    defp set_dir(edges, r, c, :down, val, rows, cols) do
      if r + 1 == rows do
        if val == 0, do: edges, else: :conflict
      else
        set_edge(edges, v_idx(r, c, rows, cols), val)
      end
    end

    defp set_dir(edges, r, c, :left, val, _, cols) do
      if c == 0 do
        if val == 0, do: edges, else: :conflict
      else
        set_edge(edges, h_idx(r, c - 1, cols), val)
      end
    end

    defp set_dir(edges, r, c, :right, val, _, cols) do
      if c + 1 == cols do
        if val == 0, do: edges, else: :conflict
      else
        set_edge(edges, h_idx(r, c, cols), val)
      end
    end

    defp set_edge(edges, eidx, val) do
      case elem(edges, eidx) do
        ^val -> edges
        2 -> put_elem(edges, eidx, val)
        _ -> :conflict
      end
    end

    defp propagate_local(:conflict, _, _, _), do: :conflict

    defp propagate_local(edges, cells, rows, cols) do
      n = rows * cols

      case pass_cells(edges, cells, 0, n, rows, cols, false) do
        :conflict -> :conflict
        {next_edges, true} -> propagate_local(next_edges, cells, rows, cols)
        {next_edges, false} -> {:ok, next_edges}
      end
    end

    defp pass_cells(edges, _, idx, n, _, _, changed?) when idx == n do
      {edges, changed?}
    end

    defp pass_cells(edges, cells, idx, n, rows, cols, changed?) do
      if elem(cells, idx) == ?# do
        pass_cells(edges, cells, idx + 1, n, rows, cols, changed?)
      else
        r = div(idx, cols)
        c = rem(idx, cols)

        u = get_dir(edges, r, c, :up, rows, cols)
        rt = get_dir(edges, r, c, :right, rows, cols)
        d = get_dir(edges, r, c, :down, rows, cols)
        lt = get_dir(edges, r, c, :left, rows, cols)

        yes =
          if(u == 1, do: 1, else: 0) + if(rt == 1, do: 1, else: 0) +
            if(d == 1, do: 1, else: 0) + if lt == 1, do: 1, else: 0

        unk =
          if(u == 2, do: 1, else: 0) + if(rt == 2, do: 1, else: 0) +
            if(d == 2, do: 1, else: 0) + if lt == 2, do: 1, else: 0

        dispatch_passcells(
          {yes, unk, r, c, u, rt, d, lt, rows, cols, idx, cells, edges, n, changed?}
        )
      end
    end

    defp dispatch_passcells({yes, unk, _, _, _, _, _, _, _, _, _, _, _, _, _})
         when yes > 2 or yes + unk < 2, do: :conflict

    defp dispatch_passcells(
           {yes, unk, _, _, _, _, _, _, rows, cols, idx, cells, edges, n, changed?} = info
         ) do
      cond do
        yes == 2 and unk > 0 ->
          yes_2_unk_0(info)

        yes + unk == 2 and unk > 0 ->
          yesunk_2_unk_0(info)

        true ->
          pass_cells(edges, cells, idx + 1, n, rows, cols, changed?)
      end
    end

    defp yesunk_2_unk_0({_, _, r, c, u, rt, d, lt, rows, cols, idx, cells, edges, n, _}) do
      next_edges =
        edges
        |> upright({r, c, u, rt, d, lt, rows, cols, 1})
        |> downleft({r, c, u, rt, d, lt, rows, cols, 1})

      conflict_pass({next_edges, cells, idx, n, rows, cols})
    end

    defp yes_2_unk_0({_, _, r, c, u, rt, d, lt, rows, cols, idx, cells, edges, n, _}) do
      next_edges =
        edges
        |> upright({r, c, u, rt, d, lt, rows, cols, 0})
        |> downleft({r, c, u, rt, d, lt, rows, cols, 0})

      conflict_pass({next_edges, cells, idx, n, rows, cols})
    end

    defp upright(edges, {r, c, u, rt, _, _, rows, cols, x}) do
      edges
      |> maybe_force(r, c, :up, u, x, rows, cols)
      |> maybe_force(r, c, :right, rt, x, rows, cols)
    end

    defp downleft(edges, {r, c, _, _, d, lt, rows, cols, x}) do
      edges
      |> maybe_force(r, c, :down, d, x, rows, cols)
      |> maybe_force(r, c, :left, lt, x, rows, cols)
    end

    defp conflict_pass({next_edges, cells, idx, n, rows, cols}) do
      if next_edges == :conflict do
        :conflict
      else
        pass_cells(next_edges, cells, idx + 1, n, rows, cols, true)
      end
    end

    defp maybe_force(edges, r, c, dir, 2, target, rows, cols),
      do: set_dir(edges, r, c, dir, target, rows, cols)

    defp maybe_force(edges, _, _, _, _, _, _, _), do: edges

    defp propagate_full(edges, cells, rows, cols, total_traces) do
      with {:ok, edges} <- propagate_local(edges, cells, rows, cols),
           {:ok, edges, loop_changed?} <- prune_subloops(edges, cells, rows, cols, total_traces) do
        if loop_changed? do
          propagate_full(edges, cells, rows, cols, total_traces)
        else
          handle_alltraces(edges, cells, rows, cols, total_traces)
        end
      end
    end

    defp handle_alltraces(edges, cells, rows, cols, total_traces) do
      if all_traces_connected?(edges, cells, rows, cols, total_traces) do
        {:ok, edges}
      else
        :conflict
      end
    end

    defp prune_subloops(edges, cells, rows, cols, total_traces) do
      n = rows * cols

      init_ends = init_ends(cells, n)

      merged =
        Enum.reduce_while(
          0..(n - 1),
          {:ok, init_ends},
          &reduce_merged(&1, &2, {cells, rows, cols, total_traces, edges})
        )

      case merged do
        :conflict ->
          :conflict

        {:ok, ends} ->
          {next_edges, changed?} =
            Enum.reduce(0..(n - 1), {edges, false}, fn idx, {acc_e, chg} ->
              reduce_merge({idx, acc_e, chg, cells, cols, rows, total_traces, ends})
            end)

          {:ok, next_edges, changed?}
      end
    end

    defp init_ends(cells, n) do
      for idx <- 0..(n - 1), elem(cells, idx) != ?#, into: %{} do
        {idx, {idx, 1}}
      end
    end

    defp reduce_merged(idx, {:ok, ends}, {cells, rows, cols, total_traces, edges}) do
      if elem(cells, idx) == ?# do
        {:cont, {:ok, ends}}
      else
        r = div(idx, cols)
        c = rem(idx, cols)

        res1 = merge_4x({c, r, cols, ends, idx, total_traces, edges})

        merge_merge_merge({r, c, rows, cols, edges, res1, idx, total_traces})
      end
    end

    defp merge_4x({c, r, cols, ends, idx, total_traces, edges}) do
      if c + 1 < cols and elem(edges, h_idx(r, c, cols)) == 1 do
        merge_yes_edge(ends, idx, idx + 1, total_traces)
      else
        {:ok, ends}
      end
    end

    defp merge_merge_merge({r, c, rows, cols, edges, res1, idx, total_traces}) do
      case res1 do
        :conflict ->
          {:halt, :conflict}

        {:ok, ends2} ->
          merge_merge({r, c, rows, cols, edges, ends2, idx, total_traces})
      end
    end

    defp reduce_merge({idx, acc_e, chg, cells, cols, rows, total_traces, ends}) do
      if elem(cells, idx) == ?# do
        {acc_e, chg}
      else
        r = div(idx, cols)
        c = rem(idx, cols)

        {acc_e, chg} = update_merged2({c, cols, acc_e, r, idx, rows, total_traces, chg, ends})

        update_merged1({r, c, rows, cols, acc_e, ends, chg, idx, total_traces})
      end
    end

    defp merge_merge({r, c, rows, cols, edges, ends2, idx, total_traces}) do
      if r + 1 < rows and elem(edges, v_idx(r, c, rows, cols)) == 1 do
        mergeyes_edges({ends2, idx, cols, total_traces})
      else
        {:cont, {:ok, ends2}}
      end
    end

    defp update_merged2({c, cols, acc_e, r, idx, rows, total_traces, chg, ends}) do
      if c + 1 < cols and elem(acc_e, h_idx(r, c, cols)) == 2 do
        u = idx
        v = idx + 1
        {end_u, len} = Map.fetch!(ends, u)

        update_edge({end_u, v, len, total_traces, chg}, acc_e, {r, c, rows, cols}, :one)
      else
        {acc_e, chg}
      end
    end

    defp update_merged1({r, c, rows, cols, acc_e, ends, chg, idx, total_traces}) do
      if r + 1 < rows and elem(acc_e, v_idx(r, c, rows, cols)) == 2 do
        u = idx
        v = idx + cols
        {end_u, len} = Map.fetch!(ends, u)

        update_edge({end_u, v, len, total_traces, chg}, acc_e, {r, c, rows, cols}, :two)
      else
        {acc_e, chg}
      end
    end

    defp mergeyes_edges({ends2, idx, cols, total_traces}) do
      case merge_yes_edge(ends2, idx, idx + cols, total_traces) do
        :conflict -> {:halt, :conflict}
        {:ok, ends3} -> {:cont, {:ok, ends3}}
      end
    end

    defp update_edge({end_u, v, len, total_traces, chg}, acc_e, {r, c, _, cols}, :one) do
      if end_u == v and len < total_traces do
        {put_elem(acc_e, h_idx(r, c, cols), 0), true}
      else
        {acc_e, chg}
      end
    end

    defp update_edge({end_u, v, len, total_traces, chg}, acc_e, {r, c, rows, cols}, :two) do
      if end_u == v and len < total_traces do
        {put_elem(acc_e, v_idx(r, c, rows, cols), 0), true}
      else
        {acc_e, chg}
      end
    end

    defp merge_yes_edge(ends, u, v, total_traces) do
      {end_u, len_u} = Map.fetch!(ends, u)
      {end_v, len_v} = Map.fetch!(ends, v)

      cond do
        end_u == v and len_u == total_traces ->
          {:ok, ends}

        end_u == v ->
          :conflict

        true ->
          new_len = len_u + len_v

          ends =
            ends
            |> Map.put(end_u, {end_v, new_len})
            |> Map.put(end_v, {end_u, new_len})

          {:ok, ends}
      end
    end

    defp all_traces_connected?(edges, cells, rows, cols, total_traces) do
      n = rows * cols
      start = Enum.find(0..(n - 1), &(elem(cells, &1) != ?#))

      if start == nil do
        true
      else
        vis = bfs_reachable(edges, cells, rows, cols, [start], MapSet.new([start]))
        MapSet.size(vis) == total_traces
      end
    end

    defp bfs_reachable(_, _, _, _, [], vis), do: vis

    defp bfs_reachable(edges, cells, rows, cols, [idx | rest], vis) do
      r = div(idx, cols)
      c = rem(idx, cols)

      nxts1 = add_ifs1(r, c, rows, cols, idx, vis, edges)
      nxts2 = add_ifs2(r, c, rows, cols, idx, vis, edges)

      bfs_reachable(
        edges,
        cells,
        rows,
        cols,
        rest ++ nxts1 ++ nxts2,
        Enum.into(nxts1 ++ nxts2, vis)
      )
    end

    defp add_ifs1(r, c, rows, cols, idx, vis, edges),
      do:
        []
        |> add_if(r > 0 and elem(edges, v_idx(r - 1, c, rows, cols)) != 0, idx - cols, vis)
        |> add_if(c + 1 < cols and elem(edges, h_idx(r, c, cols)) != 0, idx + 1, vis)

    defp add_ifs2(r, c, rows, cols, idx, vis, edges),
      do:
        []
        |> add_if(r + 1 < rows and elem(edges, v_idx(r, c, rows, cols)) != 0, idx + cols, vis)
        |> add_if(c > 0 and elem(edges, h_idx(r, c - 1, cols)) != 0, idx - 1, vis)

    defp add_if(acc, true, nidx, vis) do
      if MapSet.member?(vis, nidx), do: acc, else: [nidx | acc]
    end

    defp add_if(acc, false, _, _), do: acc

    defp search(edges, cells, rows, cols, total_traces) do
      case propagate_full(edges, cells, rows, cols, total_traces) do
        :conflict ->
          :conflict

        {:ok, prop_edges} ->
          case pick_unknown_edge(prop_edges, cells, rows, cols) do
            nil ->
              {:ok, prop_edges}

            eidx ->
              prop_edges
              |> put_elem(eidx, 1)
              |> search(cells, rows, cols, total_traces)
              |> dispatch_search({cells, rows, cols, total_traces, eidx, prop_edges})
          end
      end
    end

    defp dispatch_search({:ok, _} = final, _), do: final

    defp dispatch_search(:conflict, {cells, rows, cols, total_traces, eidx, prop_edges}) do
      prop_edges
      |> put_elem(eidx, 0)
      |> search(cells, rows, cols, total_traces)
    end

    defp pick_unknown_edge(edges, cells, rows, cols) do
      n = rows * cols

      Enum.find_value(0..(n - 1), fn idx ->
        if elem(cells, idx) == ?# do
          nil
        else
          r = div(idx, cols)
          c = rem(idx, cols)

          u = get_dir(edges, r, c, :up, rows, cols)
          rt = get_dir(edges, r, c, :right, rows, cols)
          d = get_dir(edges, r, c, :down, rows, cols)
          lt = get_dir(edges, r, c, :left, rows, cols)

          yes = yes_count(u, rt, d, lt)
          pick_unknown({yes, u, rt, d, lt}, {r, c, rows, cols})
        end
      end) ||
        Enum.find(0..(2 * n - 1), &(elem(edges, &1) == 2))
    end

    defp yes_count(u, rt, d, lt) do
      if(u == 1, do: 1, else: 0) + if(rt == 1, do: 1, else: 0) +
        if(d == 1, do: 1, else: 0) + if lt == 1, do: 1, else: 0
    end

    defp pick_unknown({1, 2, _, _, _}, {r, c, rows, cols}), do: v_idx(r - 1, c, rows, cols)
    defp pick_unknown({1, _, 2, _, _}, {r, c, _, cols}), do: h_idx(r, c, cols)
    defp pick_unknown({1, _, _, 2, _}, {r, c, rows, cols}), do: v_idx(r, c, rows, cols)
    defp pick_unknown({1, _, _, _, 2}, {r, c, _, cols}), do: h_idx(r, c - 1, cols)
    defp pick_unknown(_, _), do: nil

    defp score(edges, cells, rows, cols) do
      n = rows * cols

      Enum.reduce(0..(n - 1), 0, fn idx, acc ->
        if elem(cells, idx) == ?# do
          acc
        else
          r = div(idx, cols)
          c = rem(idx, cols)

          u = get_dir(edges, r, c, :up, rows, cols)
          rt = get_dir(edges, r, c, :right, rows, cols)
          d = get_dir(edges, r, c, :down, rows, cols)
          lt = get_dir(edges, r, c, :left, rows, cols)

          dispatch_score(u, rt, d, lt, acc, r, c)
        end
      end)
    end

    defp dispatch_score(u, rt, d, lt, acc, r, c) do
      if u in [0, 1] and rt in [0, 1] and d in [0, 1] and lt in [0, 1] do
        ch = Map.fetch!(@dirs_to_char, {u == 1, rt == 1, d == 1, lt == 1})
        acc + Map.fetch!(@costs, ch) * (1 + r + 1000 * c)
      else
        acc
      end
    end
  end

  defmodule Part1 do
    @moduledoc """
    Part 1 of Day 9
    """
    @spec execute(Common.input(), []) :: Common.output()
    def execute(input, _) do
      input
      |> Common.parse_input()
      |> Common.process(:part1)
    end
  end

  defmodule Part2 do
    @moduledoc """
    Part 2 of Day 9
    """
    @spec execute(Common.input(), []) :: Common.output()
    def execute(input, _) do
      input
      |> Common.parse_input()
      |> Common.process(:part2)
    end
  end
end
