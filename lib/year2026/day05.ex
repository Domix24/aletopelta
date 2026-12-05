defmodule Aletopelta.Year2026.Day05 do
  @moduledoc """
  Day 5 of Year 2026
  """
  defmodule Common do
    @moduledoc """
    Common part for Day 5
    """

    @type input() :: list(binary())
    @type output() :: non_neg_integer()
    @type action() :: {atom(), nil | non_neg_integer() | {non_neg_integer(), non_neg_integer()}}

    @spec parse_input(input()) :: list(atom())
    def parse_input(input) do
      ~r"(\[(\S+)\])"
      |> Regex.scan(Enum.at(input, 0))
      |> Enum.map(&parse_action/1)
    end

    defp parse_action([_, _, action]), do: parse_action(action, String.graphemes(action))
    defp parse_action(_, [number1, "-", ">", number2]), do: {:replace, {number1, number2}}
    defp parse_action("bksp", _), do: {:backspace, nil}
    defp parse_action(_, [number]), do: {:append, number}
    defp parse_action("oct", _), do: {:octal, nil}
    defp parse_action(_, ["/", number]), do: {:divide, number}
    defp parse_action(_, ["*", number]), do: {:multiply, number}

    defp apply_action({:replace, {from, to}}, actual),
      do:
        "#{actual}"
        |> String.replace("#{from}", "#{to}")
        |> String.to_integer()

    defp apply_action({:backspace, _}, actual),
      do:
        "#{actual}"
        |> String.slice(0..-2//1)
        |> backspace_or_zero()
        |> String.to_integer()

    defp apply_action({:append, number}, 0), do: String.to_integer(number)
    defp apply_action({:append, number}, actual), do: String.to_integer("#{actual}#{number}")

    defp apply_action({:octal, _}, actual),
      do:
        "#{actual}"
        |> String.to_integer()
        |> Integer.to_string(8)
        |> String.to_integer()

    defp apply_action({:divide, number}, actual), do: div(actual, String.to_integer(number))
    defp apply_action({:multiply, number}, actual), do: actual * String.to_integer(number)

    defp backspace_or_zero(""), do: "0"
    defp backspace_or_zero(backspace), do: backspace

    @spec process(list(action()), non_neg_integer() | :infinity) :: %{non_neg_integer() => 0}
    def process(actions, count), do: process(actions, Map.new(), 0, count)

    defp process(_, states, _, 0), do: states

    defp process(actions, states, state, count),
      do: process(actions, actions, states, state, count)

    defp process([], _, states, _, _), do: states

    defp process([action | actions], complete, states, state, count),
      do:
        action
        |> apply_action(state)
        |> apply_limit(state, count)
        |> adjust_state(states)
        |> dispatch(actions, complete, state, count)

    defp adjust_state(state, states) when is_map_key(states, state), do: {:exist, states, state}
    defp adjust_state(state, states), do: {:new, Map.put(states, state, 0), state}

    defp apply_limit(new, old, :infinity) when new > 9999, do: old
    defp apply_limit(new, _, _), do: new

    defp dispatch({_, states, new_state}, actions, complete, state, count)
         when count !== :infinity,
         do:
           process(
             actions,
             complete,
             process(complete, states, new_state, decrease(count)),
             state,
             count
           )

    defp dispatch({:new, states, new_state}, actions, complete, state, count),
      do:
        process(
          actions,
          complete,
          process(complete, states, new_state, decrease(count)),
          state,
          count
        )

    defp dispatch({:exist, states, _}, actions, complete, state, count),
      do: process(actions, complete, states, state, count)

    defp decrease(:infinity), do: :infinity
    defp decrease(count), do: count - 1
  end

  defmodule Part1 do
    @moduledoc """
    Part 1 of Day 5
    """
    @spec execute(Common.input(), []) :: Common.output()
    def execute(input, _) do
      input
      |> Common.parse_input()
      |> Common.process(3)
      |> Map.keys()
      |> Enum.sum()
    end
  end

  defmodule Part2 do
    @moduledoc """
    Part 2 of Day 5
    """
    @spec execute(Common.input(), []) :: Common.output()
    def execute(input, _) do
      input
      |> Common.parse_input()
      |> Common.process(:infinity)
      |> Map.keys()
      |> Enum.sum()
    end
  end
end
