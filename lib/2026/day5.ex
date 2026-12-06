defmodule Aoc202605 do
  defp parse(input) do
    input
    |> String.replace(~r/[\[\]]/, "")
    |> String.split(" ", trim: true)
  end

  defp build_command_sets(options) do
    option_count = length(options)

    Stream.unfold({0, 1, option_count}, fn
      {n, len, max} when n < max ->
        val =
          n
          |> Integer.to_string(option_count)
          |> String.pad_leading(len, "0")

        {val, {n + 1, len, max}}

      {_n, len, max} ->
        # Roll over to the next digit length (e.g., 5 -> 00, 55 -> 000)
        new_len = len + 1
        val = String.duplicate("0", new_len)
        {val, {1, new_len, max * option_count}}
    end)
    |> Enum.take(
      option_count + floor(:math.pow(option_count, 2)) + floor(:math.pow(option_count, 3))
    )
    |> Enum.map(fn set ->
      set
      |> String.split("", trim: true)
      |> Enum.map(fn x -> Enum.at(options, String.to_integer(x)) end)
    end)
  end

  defp calculate(current, "bksp"), do: div(String.to_integer(current), 10) |> to_string()
  defp calculate(current, "oct"), do: Integer.to_string(String.to_integer(current), 8)

  defp calculate(current, "*" <> blah),
    do: to_string(String.to_integer(current) * String.to_integer(blah))

  defp calculate(current, "/" <> blah),
    do: to_string(div(String.to_integer(current), String.to_integer(blah)))

  defp calculate(current, instruction) do
    cond do
      Regex.match?(~r/^\d+$/, instruction) ->
        current <> instruction

      Regex.match?(~r/^\d+\->\d+$/, instruction) ->
        [left, right] = String.split(instruction, "->")
        String.replace(current, left, right)

      true ->
        current
    end
  end

  defp part1(input) do
    input
    |> build_command_sets()
    |> Enum.map(fn set ->
      Enum.reduce(set, "0", fn inst, acc ->
        calculate(acc, inst)
      end)
      |> String.to_integer()
    end)
    |> Enum.sort()
    |> Enum.dedup()
    |> Enum.sum()
  end

  defp traverse(commands, current, visited) do
    current_int = String.to_integer(current)

    if MapSet.member?(visited, current_int) do
      visited
    else
      new_visited = MapSet.put(visited, current_int)

      Enum.reduce(commands, new_visited, fn command, updated_visited ->
        val = calculate(current, command)

        if String.length(val) > 4 do
          updated_visited
        else
          traverse(commands, val, updated_visited)
        end
      end)
    end
  end

  defp part2(input) do
    input
    |> traverse("0", MapSet.new([]))
    |> MapSet.to_list()
    |> Enum.sum()
  end

  def run() do
    test_input = parse("[9] [*9] [/2] [1->9] [oct] [bksp]")

    input = "[*8] [8] [oct] [/2] [*9] [1->9] [0->9] [bksp] [2]" |> parse()

    IO.puts("Test Answer Part 1 (4268): #{inspect(part1(test_input), charlists: :as_lists)}")
    IO.puts("Part 1: #{inspect(part1(input), charlists: :as_lists)}")
    IO.puts("Test Answer Part 2 (35332647): #{inspect(part2(test_input), charlists: :as_lists)}")
    IO.puts("Part 2: #{inspect(part2(input), charlists: :as_lists)}")
  end
end
