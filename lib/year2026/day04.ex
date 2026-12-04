defmodule Aletopelta.Year2026.Day04 do
  @moduledoc """
  Day 4 of Year 2026
  """
  defmodule Common do
    @moduledoc """
    Common part for Day 4
    """

    @type input() :: list(binary())
    @type output() :: non_neg_integer()

    @spec parse_input(input()) :: list(list(binary()))
    def parse_input(input) do
      Enum.map(input, &String.graphemes/1)
    end

    @spec process(list(binary())) :: output()
    def process(barcode) do
      Enum.find(1..length(barcode), &do_process(barcode, &1))
    end

    defp do_process(barcode, size) do
      barcode
      |> Enum.chunk_every(size, size, Stream.cycle(["?"]))
      |> check?()
    end

    defp check?([a, b | rest]) do
      case check(a, b, []) do
        nil -> false
        seq -> check?([seq | rest])
      end
    end

    defp check?([_]), do: true

    defp check([first | firstr], [first | secondr], acc),
      do: check(firstr, secondr, [first | acc])

    defp check([first | firstr], ["?" | secondr], acc), do: check(firstr, secondr, [first | acc])

    defp check(["?" | firstr], [second | secondr], acc),
      do: check(firstr, secondr, [second | acc])

    defp check([], [], acc), do: Enum.reverse(acc)
    defp check(_, _, _), do: nil
  end

  defmodule Part1 do
    @moduledoc """
    Part 1 of Day 4
    """
    @spec execute(Common.input(), []) :: Common.output()
    def execute(input, _) do
      input
      |> Common.parse_input()
      |> Enum.sum_by(&Common.process/1)
    end
  end

  defmodule Part2 do
    @moduledoc """
    Part 2 of Day 4
    """
    @spec execute(Common.input(), []) :: Common.output()
    def execute(input, _) do
      input
      |> Common.parse_input()
      |> Enum.join()
      |> String.graphemes()
      |> then(&[&1])
      |> Enum.sum_by(&Common.process/1)
    end
  end
end
