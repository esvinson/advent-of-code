defmodule Aoc202602 do
  defp parse(input) do
    input
    |> String.split("", trim: true)
  end

  defp traverse([], _mapping, _offset, distance), do: distance

  defp traverse([current | rest], mapping, offset, distance) do
    next_offset = Map.get(mapping, current)
    d = if next_offset > offset, do: next_offset - offset, else: next_offset + 6 - offset
    traverse(rest, mapping, next_offset, distance + d)
  end

  defp part1(input) do
    mapping =
      "roygbv"
      |> String.split("", trim: true)
      |> Enum.with_index()
      |> Map.new()

    traverse(input, mapping, 0, 0)
  end

  defp part2(input) do
    mapping =
      "roygbv"
      |> String.split("", trim: true)
      |> Enum.with_index()
      |> Map.new()

    order = String.split("rvbgyo", "", trim: true)

    freq = input |> Enum.frequencies()

    Enum.reduce(order, "", fn current, acc ->
      case Map.get(freq, current) do
        nil -> acc
        count -> "#{acc}#{String.duplicate(current, count)}"
      end
    end)
    |> String.split("", trim: true)
    |> traverse(mapping, 0, 0)
  end

  def run() do
    input =
      Advent.daily_input("2026", "02")
      |> parse()

    IO.puts("Test Answer Part 1 (16): #{inspect(part1(parse("obbvb")))}")
    IO.puts("Test Answer Part 1 (11): #{inspect(part1(parse("roygbv")))}")
    IO.puts("Test Answer Part 1 (30): #{inspect(part1(parse("vbgyor")))}")
    IO.puts("Test Answer Part 1 (35): #{inspect(part1(parse("vvvvvv")))}")
    IO.puts("Part 1: #{inspect(part1(input))}")
    IO.puts("Test Answer Part 1 (32): #{inspect(part2(parse("rybryb")))}")
    IO.puts("Test Answer Part 1 (33): #{inspect(part2(parse("vrvbvg")))}")
    IO.puts("Test Answer Part 1 (55): #{inspect(part2(parse("groovyyoyo")))}")
    IO.puts("Test Answer Part 1 (103): #{inspect(part2(parse("roygbvroygbvroygbv")))}")
    IO.puts("Part 2: #{inspect(part2(input))}")
  end
end
