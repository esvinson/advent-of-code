defmodule Aoc202601 do
  defp parse(input) do
    input
    |> String.split("\n", trim: true)
    |> Enum.map(fn row -> String.to_integer(row) end)
  end

  defp top3(input, direction) do
    Enum.frequencies(input)
    |> Enum.sort_by(fn {_x, y} -> y end, direction)
    |> Enum.take(3)
  end

  defp part1(input) do
    top3(input, :desc)
    |> Enum.reduce(1, fn {x, _count}, acc ->
      acc * x
    end)
  end

  defp part2(input) do
    top3(input, :asc)
    |> Enum.reduce(1, fn {x, _count}, acc ->
      acc * x
    end)
  end

  def run() do
    test_input =
      """
      57
      57
      55
      57
      76
      78
      57
      45
      43
      78
      43
      76
      43
      78
      57
      45
      57
      76
      43
      43
      76
      """
      |> parse()

    input =
      Advent.daily_input("2026", "01")
      |> parse()

    IO.puts("Test Answer Part 1 (186276): #{inspect(part1(test_input))}")
    IO.puts("Part 1: #{inspect(part1(input))}")
    IO.puts("Test Answer Part 2 (193050): #{inspect(part2(test_input))}")
    IO.puts("Part 2: #{inspect(part2(input))}")
  end
end
