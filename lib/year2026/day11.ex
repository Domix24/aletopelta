defmodule Aletopelta.Year2026.Day11 do
  @moduledoc """
  Day 11 of Year 2026
  """
  defmodule Common do
    @moduledoc """
    Common part for Day 11
    """

    @type input() :: list(binary())
    @type output() :: non_neg_integer()
    @type action() :: {operator(), arg(), comparison()}
    @type operator() :: :add | :sub
    @type arg() :: {:acc, integer()} | {integer(), :acc}
    @type comparison() :: true | {:acc, :lt | :gt, integer()}

    @spec parse_input(input()) :: list(action())
    def parse_input(input) do
      Enum.map(input, fn line ->
        line
        |> String.split(" ")
        |> parse_line()
      end)
    end

    defp parse_line(["acc", "=", "acc", "+", numb]),
      do: {:add, {:acc, String.to_integer(numb)}, true}

    defp parse_line(["acc", "=", numb, "-", "acc"]),
      do: {:sub, {String.to_integer(numb), :acc}, true}

    defp parse_line(["acc", "=", numb0, "-", "acc", "if", "acc", "<", numb1]),
      do: {:sub, {String.to_integer(numb0), :acc}, {:acc, :lt, String.to_integer(numb1)}}

    defp parse_line(["acc", "=", numb0, "-", "acc", "if", "acc", ">", numb1]),
      do: {:sub, {String.to_integer(numb0), :acc}, {:acc, :gt, String.to_integer(numb1)}}

    defp parse_line(["acc", "=", "acc", "+", numb0, "if", "acc", "<", numb1]),
      do: {:add, {:acc, String.to_integer(numb0)}, {:acc, :lt, String.to_integer(numb1)}}

    defp parse_line(["acc", "=", "acc", "+", numb0, "if", "acc", ">", numb1]),
      do: {:add, {:acc, String.to_integer(numb0)}, {:acc, :gt, String.to_integer(numb1)}}

    @spec execute(action(), integer()) :: integer()
    def execute({_, _, true} = action, acc), do: execute_action(action, acc)
    def execute({_, _, false}, acc), do: acc
    def execute({op, args, con}, acc), do: execute({op, args, evaluate_condition(con, acc)}, acc)

    defp evaluate_condition({arg1, :lt, arg2}, acc), do: number(arg1, acc) < number(arg2, acc)
    defp evaluate_condition({arg1, :gt, arg2}, acc), do: number(arg1, acc) > number(arg2, acc)

    defp execute_action({:add, {arg1, arg2}, _}, acc), do: number(arg1, acc) + number(arg2, acc)
    defp execute_action({:sub, {arg1, arg2}, _}, acc), do: number(arg1, acc) - number(arg2, acc)

    defp number(:acc, number), do: number
    defp number(number, _), do: number

    @spec reverse_execute(action(), list(Range.t())) :: list(Range.t())
    def reverse_execute({:add, {:acc, number}, true}, ranges) do
      ranges
      |> Enum.map(fn first..last//1 -> (first - number)..(last - number) end)
      |> normalize_ranges()
    end

    def reverse_execute({:sub, {number, :acc}, true}, ranges) do
      ranges
      |> Enum.map(fn first..last//1 -> (number - last)..(number - first) end)
      |> normalize_ranges()
    end

    def reverse_execute({op, args, {:acc, cmp, k}}, ranges) do
      ranges
      |> Enum.flat_map(fn target ->
        from_true =
          {op, args, true}
          |> reverse_execute([target])
          |> Enum.flat_map(&apply_condition(&1, cmp, k, true))

        from_false = apply_condition(target, cmp, k, false)

        from_true ++ from_false
      end)
      |> normalize_ranges()
    end

    defp apply_condition(first..last//1, :lt, k, true), do: bound_range(first..last, nil, k - 1)
    defp apply_condition(first..last//1, :lt, k, false), do: bound_range(first..last, k, nil)
    defp apply_condition(first..last//1, :gt, k, true), do: bound_range(first..last, k + 1, nil)
    defp apply_condition(first..last//1, :gt, k, false), do: bound_range(first..last, nil, k)

    defp bound_range(first..last//1, min_allowed, max_allowed) do
      low = if min_allowed, do: max(first, min_allowed), else: first
      high = if max_allowed, do: min(last, max_allowed), else: last

      if low <= high, do: [low..high], else: []
    end

    defp normalize_ranges(ranges) do
      ranges
      |> Enum.sort_by(fn first.._//1 -> first end)
      |> merge_ranges([])
    end

    defp merge_ranges([], acc), do: Enum.reverse(acc)
    defp merge_ranges([r | rest], []), do: merge_ranges(rest, [r])

    defp merge_ranges([first..last//1 | rest], [prev_first..prev_last//1 | acc_rest]) do
      if Range.disjoint?(prev_first..(prev_last + 1), first..last) do
        merge_ranges(rest, [first..last, prev_first..prev_last | acc_rest])
      else
        merged = prev_first..max(prev_last, last)
        merge_ranges(rest, [merged | acc_rest])
      end
    end
  end

  defmodule Part1 do
    @moduledoc """
    Part 1 of Day 11
    """
    @spec execute(Common.input(), []) :: Common.output()
    def execute(input, _) do
      input
      |> Common.parse_input()
      |> Enum.reduce(2026, &Common.execute/2)
    end
  end

  defmodule Part2 do
    @moduledoc """
    Part 2 of Day 11
    """
    @spec execute(Common.input(), []) :: Common.output()
    def execute(input, _) do
      input
      |> Common.parse_input()
      |> Enum.reverse()
      |> Enum.reduce([2026..2026], &Common.reverse_execute/2)
      |> Enum.sum_by(&Range.size/1)
    end
  end
end
