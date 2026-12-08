defmodule Aletopelta.Year2026.Day07 do
  @moduledoc """
  Day 7 of Year 2026
  """
  defmodule Common do
    @moduledoc """
    Common part for Day 7
    """

    defmodule Frac do
      @enforce_keys [:num, :den]
      defstruct num: 0, den: 1

      @type t() :: %__MODULE__{num: integer(), den: pos_integer()}

      @spec new(integer(), integer()) :: t()
      def new(num, den \\ 1)
      def new(0, den) when is_integer(den) and den != 0, do: %__MODULE__{num: 0, den: 1}

      def new(num, den) when is_integer(num) and is_integer(den) and den != 0 do
        sign = if den < 0, do: -1, else: 1
        n = num * sign
        d = abs(den)

        g =
          n
          |> abs()
          |> Integer.gcd(d)

        %__MODULE__{num: div(n, g), den: div(d, g)}
      end

      @spec zero?(t()) :: boolean()
      def zero?(%__MODULE__{num: 0}), do: true
      def zero?(%__MODULE__{}), do: false

      @spec one?(t()) :: boolean()
      def one?(%__MODULE__{num: 1, den: 1}), do: true
      def one?(%__MODULE__{}), do: false

      @spec fadd(t(), t()) :: t()
      def fadd(%__MODULE__{num: a, den: b}, %__MODULE__{num: c, den: d}),
        do: new(a * d + c * b, b * d)

      @spec fsub(t(), t()) :: t()
      def fsub(%__MODULE__{num: a, den: b}, %__MODULE__{num: c, den: d}),
        do: new(a * d - c * b, b * d)

      @spec fmul(t(), t()) :: t()
      def fmul(%__MODULE__{num: a, den: b}, %__MODULE__{num: c, den: d}), do: new(a * c, b * d)

      @spec fdiv(t(), t()) :: t()
      def fdiv(%__MODULE__{num: a, den: b}, %__MODULE__{num: c, den: d}) when c != 0,
        do: new(a * d, b * c)
    end

    @type input() :: list(binary())
    @type output() :: {non_neg_integer(), non_neg_integer()}

    @spec parse_input(input()) :: %{
            binary() => [
              {atom(), {binary(), binary()} | {[integer()], binary()} | [non_neg_integer()]}
            ]
          }
    def parse_input(input) do
      input
      |> Enum.map(fn line ->
        line
        |> String.split([" "])
        |> dispatch()
      end)
      |> Enum.group_by(&elem(&1, 0), &elem(&1, 1))
    end

    defp dispatch([location0, _, coordinate, _, location1]),
      do: {location0, {:offset, {to_point(coordinate), location1}}}

    defp dispatch([location0, _, _, location1, _, location2]),
      do: {location0, {:between, {location1, location2}}}

    defp dispatch([location0, _, _, coordinate]), do: {location0, {:exact, to_point(coordinate)}}

    defp to_point(coordinate),
      do:
        ~r"-?\d+"
        |> Regex.scan(coordinate)
        |> Enum.flat_map(& &1)
        |> Enum.map(&String.to_integer/1)

    defmodule LinearSolver do
      @type row_input() :: [Frac.t() | integer()]
      @type solution() :: {:ok, [Frac.t()]} | {:infinite_solutions, [[Frac.t()]]} | :inconsistent

      @spec solve([row_input()], row_input()) :: solution()
      def solve([], []), do: {:ok, []}

      def solve(matrix, rhs) when length(matrix) == length(rhs) do
        aug =
          matrix
          |> Enum.zip(rhs)
          |> Enum.map(fn {row, b_val} ->
            Enum.map(row, &to_frac/1) ++ new_fraction(b_val)
          end)

        num_cols = length(hd(aug)) - 1
        rref = to_rref(aug, num_cols)

        cond do
          inconsistent?(rref, num_cols) -> :inconsistent
          unique_solution?(rref, num_cols) -> {:ok, Enum.map(rref, &List.last/1)}
          true -> {:infinite_solutions, rref}
        end
      end

      defp new_fraction(b_val) do
        [to_frac(b_val)]
      end

      defp to_frac(%Frac{} = f), do: f
      defp to_frac(n) when is_integer(n), do: Frac.new(n, 1)

      defp to_rref(matrix, num_cols) do
        num_rows = length(matrix)

        0..(num_cols - 1)
        |> Enum.reduce({matrix, 0}, fn col, {mat, pivot_row} ->
          if pivot_row >= num_rows do
            {mat, pivot_row}
          else
            handle_pivot(mat, pivot_row, col, num_rows)
          end
        end)
        |> elem(0)
      end

      defp handle_pivot(mat, pivot_row, col, num_rows) do
        case find_pivot(mat, pivot_row, col, num_rows) do
          nil ->
            {mat, pivot_row}

          found_row ->
            mat = swap_rows(mat, pivot_row, found_row)

            pivot_val =
              mat
              |> Enum.at(pivot_row)
              |> Enum.at(col)

            norm_pivot =
              mat
              |> Enum.at(pivot_row)
              |> Enum.map(&Frac.fdiv(&1, pivot_val))

            mat = List.replace_at(mat, pivot_row, norm_pivot)

            updated = update_matrix(mat, pivot_row, col, norm_pivot)

            {updated, pivot_row + 1}
        end
      end

      defp update_matrix(mat, pivot_row, col, norm_pivot) do
        mat
        |> Enum.with_index()
        |> Enum.map(fn
          {row, ^pivot_row} ->
            row

          {row, _} ->
            row
            |> Enum.at(col)
            |> handle_factor(norm_pivot, row)
        end)
      end

      defp handle_factor(factor, norm_pivot, row) do
        if Frac.zero?(factor) do
          row
        else
          row
          |> Enum.zip(norm_pivot)
          |> Enum.map(fn {a, p} -> Frac.fsub(a, Frac.fmul(factor, p)) end)
        end
      end

      defp find_pivot(mat, start_row, col, num_rows) do
        Enum.find(start_row..(num_rows - 1), fn r ->
          val =
            mat
            |> Enum.at(r)
            |> Enum.at(col)

          not Frac.zero?(val)
        end)
      end

      defp swap_rows(mat, i, i), do: mat

      defp swap_rows(mat, i, j) do
        row_i = Enum.at(mat, i)
        row_j = Enum.at(mat, j)

        mat
        |> List.replace_at(i, row_j)
        |> List.replace_at(j, row_i)
      end

      defp inconsistent?(rref, num_cols) do
        Enum.any?(rref, fn row ->
          coeffs_zero? =
            row
            |> Enum.take(num_cols)
            |> Enum.all?(&Frac.zero?/1)

          rhs_nonzero? = not Frac.zero?(List.last(row))
          coeffs_zero? and rhs_nonzero?
        end)
      end

      defp unique_solution?(rref, num_cols) do
        all_one? =
          rref
          |> Enum.take(num_cols)
          |> Enum.with_index()
          |> Enum.all?(fn {row, index} ->
            row
            |> Enum.at(index)
            |> Frac.one?()
          end)

        length(rref) >= num_cols and all_one?
      end
    end
  end

  defmodule Part1 do
    @moduledoc """
    Part 1 of Day 7
    """
    @spec execute(Common.input(), []) :: Common.output()
    def execute(input, _) do
      rules = Common.parse_input(input)

      [x, y] =
        rules
        |> Map.fetch!("SHOVEL")
        |> process(rules)

      {x, y}
    end

    defp process([rule], rules), do: process(rule, rules)

    defp process({:offset, {[x, y], rule}}, rules) do
      [ax, ay] = process(rules[rule], rules)
      [ax + x, ay + y]
    end

    defp process({:between, {rule1, rule2}}, rules) do
      [ax, ay] = process(rules[rule1], rules)
      [bx, by] = process(rules[rule2], rules)
      [div(ax + bx, 2), div(ay + by, 2)]
    end

    defp process({:exact, point}, _), do: point
  end

  defmodule Part2 do
    @moduledoc """
    Part 2 of Day 7
    """
    @spec execute(Common.input(), []) :: Common.output()
    def execute(input, _) do
      input
      |> Common.parse_input()
      |> Enum.flat_map(fn {location, args} -> Enum.map(args, &{location, &1}) end)
      |> Enum.map(&dispatch_rule/1)
      |> find_equations()
    end

    defp dispatch_rule({location0, {:offset, {[x, y], location1}}}) do
      coeffs = %{location0 => 1, location1 => -1}
      {{coeffs, x}, {coeffs, y}}
    end

    defp dispatch_rule({location0, {:between, {location1, location2}}}) do
      coeffs = %{location0 => 2, location1 => -1, location2 => -1}
      {{coeffs, 0}, {coeffs, 0}}
    end

    defp dispatch_rule({location0, {:exact, [x, y]}}) do
      coeffs = %{location0 => 1}
      {{coeffs, x}, {coeffs, y}}
    end

    defp find_equations(pairs) do
      x_eqs = Enum.map(pairs, &elem(&1, 0))
      y_eqs = Enum.map(pairs, &elem(&1, 1))

      (x_eqs ++ y_eqs)
      |> Enum.flat_map(fn {k, _} -> Map.keys(k) end)
      |> Enum.uniq()
      |> Enum.sort()
      |> find_x(x_eqs, y_eqs)
    end

    defp find_x(vars, x_eqs, y_eqs) do
      {x_mat, x_rhs} = to_system(x_eqs, vars)
      {y_mat, y_rhs} = to_system(y_eqs, vars)

      {:partial, solved_x, _} = solve_axis(x_mat, x_rhs, vars)
      {:partial, solved_y, _} = solve_axis(y_mat, y_rhs, vars)

      {"X", %Common.Frac{num: x_num}} = Enum.find(solved_x, fn {k, _} -> k === "X" end)
      {"X", %Common.Frac{num: y_num}} = Enum.find(solved_y, fn {k, _} -> k === "X" end)

      {x_num, y_num}
    end

    defp extract_isolated_vars(rref, vars) do
      num_cols = length(vars)

      Enum.reduce(rref, Map.new(), fn row, acc ->
        coeffs = Enum.take(row, num_cols)
        rhs_val = List.last(row)

        nonzero_indices =
          coeffs
          |> Enum.with_index()
          |> Enum.reject(fn {val, _} -> Common.Frac.zero?(val) end)

        case nonzero_indices do
          [{coeff, idx}] ->
            var_name = Enum.at(vars, idx)
            val = Common.Frac.fdiv(rhs_val, coeff)
            Map.put(acc, var_name, val)

          _ ->
            acc
        end
      end)
    end

    defp to_system(eqs, vars) do
      matrix =
        Enum.map(eqs, fn {coeffs, _} ->
          Enum.map(vars, &Map.get(coeffs, &1, 0))
        end)

      rhs = Enum.map(eqs, &elem(&1, 1))

      {matrix, rhs}
    end

    defp solve_axis(matrix, rhs, vars) do
      case Common.LinearSolver.solve(matrix, rhs) do
        {:ok, values} ->
          results =
            vars
            |> Enum.zip(values)
            |> Map.new()

          {:ok, results}

        {:infinite_solutions, rref} ->
          solved = extract_isolated_vars(rref, vars)
          {:partial, solved, rref}

        :inconsistent ->
          :inconsistent
      end
    end
  end
end
