defmodule Aoc202607 do
  defp parse(input) do
    input
    |> String.split("\n", trim: true)
  end

  defp translate(row) do
    cond do
      Regex.match?(~r/is at/, row) ->
        [[_, name, x, y]] = Regex.scan(~r/^([A-Z]+) is at (\d+),(\d+)$/, row)
        {:location, name, {String.to_integer(x), String.to_integer(y)}}

      Regex.match?(~r/from/, row) ->
        [[_, name, xoffset, yoffset, parent]] =
          Regex.scan(~r/^([A-Z]+) is ([\+\-][\d]+),([\+\-][\d]+) from ([A-Z]+)$/, row)

        {:offset, name, parent, {String.to_integer(xoffset), String.to_integer(yoffset)}}

      Regex.match?(~r/between/, row) ->
        [[_, name, parent1, parent2]] =
          Regex.scan(~r/^([A-Z]+) is between ([A-Z]+) and ([A-Z]+)$/, row)

        {:between, name, parent1, parent2}

      true ->
        {:UNKNOWN, row}
    end
  end

  defp traverse([], [], mapping), do: mapping
  defp traverse([], remaining, mapping), do: traverse(remaining, [], mapping)

  defp traverse([current | rest], remaining, mapping) do
    case current do
      {:location, name, pos} ->
        traverse(rest, remaining, Map.put(mapping, name, pos))

      {:offset, name, parent, {xoffset, yoffset}} ->
        if is_nil(Map.get(mapping, parent)) do
          # do nothing, we don't have all information
          traverse(rest, [current] ++ remaining, mapping)
        else
          {x1, y1} = Map.get(mapping, parent)
          traverse(rest, remaining, Map.put(mapping, name, {x1 + xoffset, y1 + yoffset}))
        end

      {:between, name, parent1, parent2} ->
        if is_nil(Map.get(mapping, parent1)) or is_nil(Map.get(mapping, parent2)) do
          # Do nothing yet, we don't have all information
          traverse(rest, [current] ++ remaining, mapping)
        else
          {x1, y1} = Map.get(mapping, parent1)
          {x2, y2} = Map.get(mapping, parent2)
          pos = {x1 + div(x2 - x1, 2), y1 + div(y2 - y1, 2)}

          if name == "SHOVEL" do
            Map.put(mapping, name, pos)
          else
            traverse(rest, remaining, Map.put(mapping, name, pos))
          end
        end
    end
  end

  defp part1(input) do
    input
    |> Enum.map(&translate/1)
    |> traverse([], %{})
    |> Map.get("SHOVEL")
  end

  # defp part2(input) do
  #   input
  # end

  def run() do
    test_input =
      """
      A is at 10606,13707
      B is +17,-161 from A
      C is -91,+60 from D
      E is at 10379,13888
      G is +0,-0 from H
      SHOVEL is between F and C
      F is at 9960,13817
      D is between E and B
      """
      |> parse()

    input =
      Advent.daily_input("2026", "07")
      |> parse()

    IO.puts(
      "Test Answer Part 1 (10185,13797): #{inspect(part1(test_input), charlists: :as_lists)}"
    )

    IO.puts("Part 1: #{inspect(part1(input), charlists: :as_lists)}")
    # IO.puts("Test Answer Part 2: #{inspect(part2(test_input), charlists: :as_lists)}")
    # IO.puts("Part 2: #{inspect(part2(input), charlists: :as_lists)}")
  end
end
