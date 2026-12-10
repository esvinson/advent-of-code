defmodule Aoc202609 do
  defp parse(input) do
    rows =
      input
      |> String.split("\n", trim: true)

    width = String.length(Enum.at(rows, 0))
    height = Enum.count(rows)

    map =
      rows
      |> Enum.with_index()
      |> Enum.reduce(%{}, fn {row, y}, acc1 ->
        row
        |> String.split("", trim: true)
        |> Enum.with_index()
        |> Enum.reduce(acc1, fn {val, x}, acc2 ->
          if val == "^" do
            Map.put(acc2, {x, y}, val)
            |> Map.put(:start, {x, y})
          else
            Map.put(acc2, {x, y}, val)
          end
        end)
      end)

    {map, width, height}
  end

  defp check_corner({x, y}, width, height) do
    case {x, y} do
      {0, 0} -> "F"
      {0, y} when y == height - 1 -> "L"
      {x, 0} when x == width - 1 -> "7"
      {x, y} when x == width - 1 and y == height - 1 -> "J"
      _ -> false
    end
  end

  defp option_left(map, {x, y}, _width, _height) do
    if x == 0 do
      ["F", "|", "L"]
    else
      Map.get(map, {x - 1, y})
      |> case do
        "#" -> ["F", "|", "L"]
        "." -> ["F", "|", "L", "7", "-", "J"]
        "F" -> ["-", "7", "J"]
        "|" -> ["|", "L", "F"]
        "J" -> ["|", "L", "F"]
        "7" -> ["|", "L", "F"]
        "-" -> ["-", "7", "J"]
        "L" -> ["-", "7", "J"]
      end
    end
  end

  defp option_up(map, {x, y}, _width, _height) do
    if y == 0 do
      ["F", "-", "7"]
    else
      Map.get(map, {x, y - 1})
      |> case do
        "#" -> ["F", "-", "7"]
        "." -> ["F", "|", "L", "7", "-", "J"]
        "F" -> ["|", "L", "J"]
        "|" -> ["|", "L", "J"]
        "J" -> ["-", "7", "F"]
        "7" -> ["|", "L", "J"]
        "-" -> ["-", "7", "F"]
        "L" -> ["-", "7", "F"]
      end
    end
  end

  defp option_right(map, {x, y}, width, _height) do
    if x == width - 1 do
      ["7", "|", "J"]
    else
      Map.get(map, {x + 1, y})
      |> case do
        "#" -> ["J", "|", "7"]
        "." -> ["F", "|", "L", "7", "-", "J"]
        "F" -> ["|", "J", "7"]
        "|" -> ["|", "J", "7"]
        "J" -> ["-", "F", "L"]
        "7" -> ["-", "F", "L"]
        "-" -> ["-", "F", "L"]
        "L" -> ["|", "J", "7"]
      end
    end
  end

  defp option_down(map, {x, y}, _width, height) do
    if y == height - 1 do
      ["L", "-", "J"]
    else
      Map.get(map, {x, y + 1})
      |> case do
        "#" -> ["L", "-", "J"]
        "." -> ["F", "|", "L", "7", "-", "J"]
        "F" -> ["-", "J", "L"]
        "|" -> ["|", "F", "7"]
        "J" -> ["|", "F", "7"]
        "7" -> ["-", "J", "L"]
        "-" -> ["-", "L", "J"]
        "L" -> ["|", "F", "7"]
      end
    end
  end

  defp options(map, pos, width, height) do
    [
      MapSet.new(option_left(map, pos, width, height)),
      MapSet.new(option_up(map, pos, width, height)),
      MapSet.new(option_right(map, pos, width, height)),
      MapSet.new(option_down(map, pos, width, height))
    ]
    |> Enum.reduce(MapSet.new(["F", "|", "L", "7", "-", "J"]), fn set, acc ->
      MapSet.intersection(acc, set)
    end)
    |> MapSet.to_list()
  end

  defp iterate(map, {x, y}, width, height, changed) when x == width,
    do: iterate(map, {0, y + 1}, width, height, changed)

  defp iterate(map, {_x, y}, _width, height, changed) when y == height,
    do: {map, changed}

  defp iterate(map, {x, y}, width, height, changed) do
    current = Map.get(map, {x, y})

    if current == "." do
      case check_corner({x, y}, width, height) do
        false ->
          case options(map, {x, y}, width, height) do
            [single] -> {:found, Map.put(map, {x, y}, single)}
            _ -> {:not_found, map}
          end

        val ->
          {:found, Map.put(map, {x, y}, val)}
      end
      |> case do
        {:found, map} -> iterate(map, {x + 1, y}, width, height, changed + 1)
        {:not_found, map} -> iterate(map, {x + 1, y}, width, height, changed)
      end
    else
      iterate(map, {x + 1, y}, width, height, changed)
    end
  end

  defp cost("|"), do: 2
  defp cost("-"), do: 3
  defp cost("F"), do: 5
  defp cost("7"), do: 7
  defp cost("L"), do: 11
  defp cost("J"), do: 13
  defp cost("#"), do: 0
  defp cost("."), do: 0

  defp calculate_cost(map) do
    map
    |> Enum.map(fn {{x, y}, val} ->
      y_add = y + 1
      x_mult = x * 1000
      cost_mult = cost(val)
      (y_add + x_mult) * cost_mult
    end)
    |> Enum.sum()
  end

  defp part1({map, width, height}) do
    new_map =
      Stream.iterate(0, &(&1 + 1))
      |> Enum.reduce_while({map, width, height}, fn _x, {map, width, height} ->
        {new_map, changed} = iterate(map, {0, 0}, width, height, 0)
        if changed == 0, do: {:halt, new_map}, else: {:cont, {new_map, width, height}}
      end)

    Advent.draw(new_map)
    calculate_cost(new_map)
  end

  # defp part2(input) do
  #   input
  # end

  def run() do
    test_input =
      """
      ...#..
      ......
      F...F.
      L..7..
      ......
      ...#..
      """
      |> parse()

    test_input2 =
      """
      ..........
      .|.F..|...
      ..|....-..
      ...L.F-..J
      L...#...-.
      .....-...|
      ..7#L..|..
      |.........
      ..||..-.-.
      ..........
      """
      |> parse()

    test_input3 =
      """
      F-7
      |#|
      L-J
      """
      |> parse()

    test_input4 =
      """
      ...
      ...
      ...
      ...
      ...
      ...
      ...
      ...
      ...
      ...
      ...
      ...
      ...
      ...
      ...
      ...
      ...
      ...
      ...
      ...
      ...
      ...
      ...
      ...
      ...
      ..J
      """
      |> parse()
      |> elem(0)

    input =
      Advent.daily_input("2026", "09")
      |> parse()

    IO.puts("Test Answer Part 1 (290521): #{inspect(part1(test_input), charlists: :as_lists)}")
    IO.puts("Test Answer Part 2 (1853455): #{inspect(part1(test_input2), charlists: :as_lists)}")
    IO.puts("Test Answer Part 3 (50104): #{inspect(part1(test_input3), charlists: :as_lists)}")

    IO.puts(
      "Test Answer Part 4 (26338): #{inspect(calculate_cost(test_input4), charlists: :as_lists)}"
    )

    IO.puts("Part 1: #{inspect(part1(input), charlists: :as_lists)}")
    # IO.puts("Test Answer Part 2: #{inspect(part2(test_input), charlists: :as_lists)}")
    # IO.puts("Part 2: #{inspect(part2(input), charlists: :as_lists)}")
  end
end
