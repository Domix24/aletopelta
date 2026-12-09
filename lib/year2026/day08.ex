defmodule Aletopelta.Year2026.Day08 do
  @moduledoc """
  Day 8 of Year 2026
  """
  defmodule Common do
    @moduledoc """
    Common part for Day 8
    """

    @type input() :: list(binary())
    @type output() :: binary()

    @spec parse_input(input()) :: {binary(), non_neg_integer(), non_neg_integer()}
    def parse_input(input) do
      [[_, seed], [_, _, start], [_, _, plength]] = Enum.map(input, &String.split(&1, " "))
      {seed, String.to_integer(start), String.to_integer(plength)}
    end

    @spec find({binary(), non_neg_integer(), non_neg_integer}, non_neg_integer()) :: output()
    def find({seed, pstart, plength}, offset) do
      size = byte_size(seed)

      (pstart + offset)..(pstart + offset + plength - 1)
      |> Enum.map(&letter_at(&1, seed, size))
      |> to_string()
    end

    defp letter_at(loc, seed, len_seed) when loc <= len_seed, do: :binary.at(seed, loc - 1)

    defp letter_at(location, seed, len_seed) do
      loc_after_seed = location - len_seed
      {n, next} = find_slot(loc_after_seed)
      from_end = next - loc_after_seed + 1
      letter_at(n + from_end, seed, len_seed)
    end

    defp find_slot(loc) do
      starting_point =
        (2 * loc)
        |> :math.sqrt()
        |> round()

      Enum.reduce_while(starting_point..loc, 0, fn i, _ ->
        if div(i * (i + 1), 2) >= loc, do: {:halt, {i - 1, div(i * (i + 1), 2)}}, else: {:cont, 0}
      end)
    end
  end

  defmodule Part1 do
    @moduledoc """
    Part 1 of Day 8
    """
    @spec execute(Common.input(), []) :: Common.output()
    def execute(input, _) do
      input
      |> Common.parse_input()
      |> Common.find(0)
    end
  end

  defmodule Part2 do
    @moduledoc """
    Part 2 of Day 8
    """
    @spec execute(Common.input(), []) :: Common.output()
    def execute(input, _) do
      input
      |> Common.parse_input()
      |> Common.find(100_000_000_000_000)
    end
  end
end
