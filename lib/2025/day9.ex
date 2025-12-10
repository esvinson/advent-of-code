defmodule Aoc202509 do
  defp parse(input) do
    input
    |> String.split("\n", trim: true)
    |> Enum.map(fn row ->
      [x, y] = String.split(row, ",", trim: true)
      {String.to_integer(x), String.to_integer(y)}
    end)
  end

  defp distance({x1, y1}, {x2, y2}) do
    (abs(x1 - x2) + 1) * (abs(y1 - y2) + 1)
  end

  defp build_list([]), do: []

  defp build_list([first | points]) do
    Enum.map(points, fn point ->
      {distance(first, point), first, point}
    end)
    |> Kernel.++(build_list(points))
  end

  defp part1(points) do
    [{max_area, _, _}] =
      build_list(points)
      |> Enum.sort(:desc)
      |> Enum.take(1)

    max_area
  end

  defp build_links([]), do: []
  defp build_links([a, b | rest]), do: [{a, b}] ++ build_links(rest)

  defp build_edges(links_x, links_y) do
    tmp_map =
      links_x
      |> Enum.reduce(%{}, fn {{x1, y1} = a, {x2, y2} = b}, acc ->
        points = for x <- Range.new(x1, x2), y <- Range.new(y1, y2), do: {x, y}

        Enum.reduce(points, acc, fn point, acc2 ->
          color = if point == a or point == b, do: :red, else: :green
          Map.put(acc2, point, color)
        end)
      end)

    links_y
    |> Enum.reduce(tmp_map, fn {{x1, y1} = a, {x2, y2} = b}, acc ->
      points = for x <- Range.new(x1, x2), y <- Range.new(y1, y2), do: {x, y}

      Enum.reduce(points, acc, fn point, acc2 ->
        color = if point == a or point == b, do: :red, else: :green
        Map.put(acc2, point, color)
      end)
    end)
  end

  defp fill(map, [], _todo), do: map

  defp fill(map, [{x, y} = point | rest], todo) do
    # IO.inspect(point)
    new_map = MapSet.put(map, point)
    new_todo = MapSet.delete(todo, point)

    nearby =
      for i <- -1..1,
          j <- -1..1,
          {i, j} != {0, 0} && not MapSet.member?(new_map, {x + i, y + j}) &&
            not MapSet.member?(new_todo, {x + i, y + j}),
          do: {x + i, y + j}

    new_todo = Enum.reduce(nearby, new_todo, fn x, acc -> MapSet.put(acc, x) end)
    fill(new_map, nearby ++ rest, new_todo)
  end

  defp part2(points) do
    areas =
      build_list(points)
      |> Enum.sort(:desc)

    links_x = Enum.sort(points) |> build_links()
    links_y = Enum.sort_by(points, fn {_x, y} -> y end) |> build_links()
    IO.puts("Building Edge Map")
    [{a, b} | _rest] = links_x

    {c, d} =
      Enum.reduce(links_y, nil, fn {c, d}, acc ->
        if d == a or c == a or d == b or c == b, do: {c, d}, else: acc
      end)

    [{x1, y1}, _, {x3, y3}] = Enum.uniq([a, b, c, d]) |> Enum.sort()
    xoffset = if x3 - x1 > 0, do: 1, else: -1
    yoffset = if y3 - y1 > 0, do: 1, else: -1
    middle = {x1 + xoffset, y1 + yoffset}

    edge_map =
      build_edges(links_x, links_y)
      |> Map.keys()
      |> MapSet.new()

    IO.puts("Filling Map")
    filled_points = fill(edge_map, [middle], MapSet.new([middle]))

    IO.puts("Checking Subsets")

    Enum.reduce_while(areas, [], fn {size, {x1, y1}, {x2, y2}}, acc ->
      points = for x <- Range.new(x1, x2), y <- Range.new(y1, y2), do: {x, y}

      if MapSet.subset?(MapSet.new(points), filled_points) do
        {:halt, size}
      else
        {:cont, acc}
      end
    end)
  end

  def run() do
    test_input =
      """
      7,1
      11,1
      11,7
      9,7
      9,5
      2,5
      2,3
      7,3
      """
      |> parse()

    input =
      Advent.daily_input("2025", "09")
      |> parse()

    IO.puts("Test Answer Part 1 (50): #{inspect(part1(test_input), charlists: :as_lists)}")
    IO.puts("Part 1: #{inspect(part1(input), charlists: :as_lists)}")
    IO.puts("Test Answer Part 2 (24): #{inspect(part2(test_input), charlists: :as_lists)}")
    IO.puts("Part 2: #{inspect(part2(input), charlists: :as_lists)}")
  end
end
