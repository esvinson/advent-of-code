defmodule Aoc202603 do
  defp parse(input) do
    [first | _rest] =
      start =
      input
      |> String.split("\n", trim: true)

    max_y = Enum.count(start)
    max_x = String.length(first)

    map =
      start
      |> Enum.with_index()
      |> Enum.reduce(%{}, fn {row, y}, acc1 ->
        row
        |> String.split("", trim: true)
        |> Enum.with_index()
        |> Enum.reduce(acc1, fn {val, x}, acc2 ->
          if val == "#" do
            Map.put(acc2, {x, y}, val)
          else
            acc2
          end
        end)
      end)

    %{map: map, height: max_y, width: max_x}
  end

  defp part1(%{map: map, height: height, width: width}) do
    points =
      for x <- 0..(width - 2), y <- 0..(height - 2), Map.get(map, {x, y}) == "#", do: {x, y}

    Enum.reduce(points, 0, fn {x, y}, acc ->
      maxxy = max(x, y)

      check_points =
        for i <- 1..(height - maxxy - 1), do: {{x, y + i}, {x + i, y + i}, {x + i, y}}

      squares =
        Enum.map(check_points, fn {pt1, pt2, pt3} ->
          case {Map.get(map, pt1), Map.get(map, pt2), Map.get(map, pt3)} do
            {"#", "#", "#"} -> 1
            _ -> 0
          end
        end)
        |> Enum.sum()

      acc + squares
    end)
  end

  defp part2(%{map: map, height: height, width: width}) do
    points =
      for x <- 0..(width - 2), y <- 0..(height - 2), Map.get(map, {x, y}) == "#", do: {x, y}

    Enum.reduce(points, 0, fn {x, y}, acc ->
      maxxy = max(x, y)

      check_points =
        for i <- 1..(height - maxxy - 1), do: {{x, y + i}, {x + i, y + i}, {x + i, y}}

      spiral =
        for i <- 1..(height - 2),
            j <- 1..(height - 2),
            i + j < height,
            i + j > 1,
            do: {{x + i, y + j}, {x + i - j, y + j + i}, {x - j, y + i}}

      # All distances 2 to length-1  right then down
      squares =
        Enum.map(check_points, fn {pt1, pt2, pt3} ->
          case {Map.get(map, pt1), Map.get(map, pt2), Map.get(map, pt3)} do
            {"#", "#", "#"} -> 1
            _ -> 0
          end
        end)
        |> Enum.sum()

      rotations =
        Enum.map(spiral, fn {pt1, pt2, pt3} ->
          case {Map.get(map, pt1), Map.get(map, pt2), Map.get(map, pt3)} do
            {"#", "#", "#"} -> 1
            _ -> 0
          end
        end)
        |> Enum.sum()

      acc + squares + rotations
    end)
  end

  def run() do
    test_input1 =
      """
      #...#
      .....
      ..#.#
      .....
      #.#.#
      """
      |> parse()

    test_input2 =
      """
      #####
      #####
      #####
      #####
      #####
      """
      |> parse()

    test_input3 =
      """
      #.###
      .##.#
      ##.##
      .#.#.
      .##.#
      """
      |> parse()

    test_input4 =
      """
      #######
      #######
      #######
      #######
      #######
      #######
      #######
      """
      |> parse()

    test_input5 =
      """
      #..#..#
      .......
      .......
      #..#..#
      .......
      .......
      #..#..#
      """
      |> parse()

    test_input6 =
      """
      ..#....
      ....#..
      .#....#
      ...#...
      #....#.
      ..#....
      ....#..
      """
      |> parse()

    input =
      Advent.daily_input("2026", "03")
      |> parse()

    IO.puts("Test Answer Part 1 (2): #{inspect(part1(test_input1), charlists: :as_lists)}")
    IO.puts("Test Answer Part 1 (30): #{inspect(part1(test_input2), charlists: :as_lists)}")
    IO.puts("Part 1: #{inspect(part1(input), charlists: :as_lists)}")
    IO.puts("Test Answer Part 2 (5): #{inspect(part2(test_input3), charlists: :as_lists)}")
    IO.puts("Test Answer Part 2 (6): #{inspect(part2(test_input5), charlists: :as_lists)}")
    IO.puts("Test Answer Part 2 (6): #{inspect(part2(test_input6), charlists: :as_lists)}")
    IO.puts("Test Answer Part 2 (196): #{inspect(part2(test_input4), charlists: :as_lists)}")

    IO.puts("Part 2: #{inspect(part2(input), charlists: :as_lists)}")
  end
end
