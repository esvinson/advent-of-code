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

  defp determine_up_down(edge_map, {x, y}) do
    if not is_nil(Map.get(edge_map, {x, y - 1})) do
      :down
    else
      if not is_nil(Map.get(edge_map, {x, y + 1})) do
        :up
      else
        nil
      end
    end
  end

  defp intersect_red(_point, _edge_map, nil, count, nil), do: count + 1

  defp intersect_red(_point, _edge_map, prev, count, nil) when not is_nil(prev), do: count

  defp intersect_red(point, edge_map, _prev, count, red_direction) do
    if determine_up_down(edge_map, point) == red_direction do
      count - 1
    else
      count
    end
  end

  defp count_edges({0, _}, _edge_map, intersect, _prev, _red_direction), do: intersect

  defp count_edges({x, y} = point, edge_map, intersect, prev, red_direction) do
    # {Map.get(edge_map, point), prev, red_direction, determine_up_down(edge_map, point), intersect}
    # |> case do
    #   {nil, nil, nil, nil, _} -> :noop
    #   {x, x, nil, nil, _} -> :noop
    #   {:green, :red, _, nil, _} -> :noop
    #   blah -> IO.inspect(blah, label: "#{x}, #{y} - ")
    # end

    case Map.get(edge_map, point) do
      :red ->
        count_edges(
          {x - 1, y},
          edge_map,
          intersect_red(point, edge_map, prev, intersect, red_direction),
          :red,
          if is_nil(red_direction) do
            determine_up_down(edge_map, point)
          else
            nil
          end
        )

      :green ->
        count_edges(
          {x - 1, y},
          edge_map,
          if(prev in [:red, :green], do: intersect, else: intersect + 1),
          :green,
          red_direction
        )

      _ ->
        count_edges({x - 1, y}, edge_map, intersect, nil, nil)
    end
  end

  defp count_vertical_intersections({x, y}, verticals) do
    verticals
    |> Enum.reduce([], fn {vertx, ranges}, vertacc ->
      if vertx < x do
        Enum.reduce(ranges, vertacc, fn range, rangeacc ->
          if y in range do
            [{vertx, y}] ++ rangeacc
          else
            rangeacc
          end
        end)
      else
        vertacc
      end
    end)
    |> Enum.count()
  end

  defp view_map(edge_map) do
    max_x =
      edge_map
      |> Map.keys()
      |> Enum.map(fn {x, _} -> x end)
      |> Enum.sort(:desc)
      |> List.first()

    max_y =
      edge_map
      |> Map.keys()
      |> Enum.map(fn {_, y} -> y end)
      |> Enum.sort(:desc)
      |> List.first()

    max_x = max_x + 2
    max_y = max_y + 1
    all_points = for x <- 0..max_x, y <- 0..max_y, do: {x, y}

    display_map =
      Enum.reduce(all_points, %{}, fn point, acc ->
        if is_nil(Map.get(edge_map, point)) do
          result =
            count_edges(
              point,
              edge_map,
              0,
              nil,
              nil
            )

          if Integer.mod(result, 2) == 1 do
            Map.put(acc, point, "X")
          else
            Map.put(acc, point, ".")
          end
        else
          Map.put(acc, point, "X")
        end
      end)

    Enum.map(0..max_y, fn y ->
      Enum.map(0..max_x, fn x ->
        Map.get(display_map, {x, y})
      end)
      |> Enum.join("")
    end)
    |> Enum.join("\n")
    |> IO.puts()
  end

  defp build_verticals(links) do
    Enum.reduce(links, %{}, fn {{x1, y1}, {x1, y2}}, acc ->
      Map.update(acc, x1, [Range.new(y1, y2)], fn current -> [Range.new(y1, y2)] ++ current end)
    end)
  end

  defp build_horizontals(links) do
    Enum.reduce(links, %{}, fn {{x1, y1}, {x2, y1}}, acc ->
      Map.update(acc, y1, [Range.new(x1, x2)], fn current -> [Range.new(x1, x2)] ++ current end)
    end)
  end

  defp validate_zero_followed_by_ones([0]), do: true

  defp validate_zero_followed_by_ones([0 | rest]) do
    Enum.all?(rest, fn x -> x == 1 end)
  end

  defp validate_zero_followed_by_ones(_), do: false

  defp validate(result) do
    result
    |> Enum.sort()
    |> validate_zero_followed_by_ones()
  end

  defp part2(points) do
    areas =
      build_list(points)
      |> Enum.sort(:desc)

    links_x = Enum.sort(points) |> build_links()
    links_y = Enum.sort_by(points, fn {_x, y} -> y end) |> build_links()
    # Build edge map
    edge_map = build_edges(links_x, links_y)

    if Enum.count(links_x) < 20, do: view_map(edge_map)
    # Count interesections to left

    verticals = build_verticals(links_x)
    _horizontals = build_horizontals(links_y)

    areas
    |> Enum.reduce([], fn {size, {x1, y1}, {x2, y2}} = area, acc ->
      IO.inspect(area, label: "===>")

      test_points =
        [{x1, y1}, {x1, y2}, {x2, y1}, {x2, y2}]
        |> Enum.sort()
        |> Enum.dedup()

      result =
        Enum.map(test_points, fn {x, y} ->
          check_points =
            verticals
            |> Enum.reduce([], fn {vertx, ranges}, vertacc ->
              if vertx < x do
                Enum.reduce(ranges, vertacc, fn range, rangeacc ->
                  if y in range do
                    [{vertx - 1, y}] ++ rangeacc
                  else
                    rangeacc
                  end
                end)
              else
                vertacc
              end
            end)

          check_points =
            [{x1, y1}, {x1 - 1, y1}, {x1, y2}, {x1 - 1, y2}, {x2, y1}, {x2, y2}] ++ check_points

          check_points = check_points |> Enum.sort() |> Enum.dedup()

          validate_points =
            Enum.reduce(check_points, [], fn check_point, check_acc ->
              result =
                if is_nil(Map.get(edge_map, check_point)) do
                  [
                    count_vertical_intersections(check_point, verticals)
                  ] ++ check_acc
                else
                  [1] ++ check_acc
                end

              result
            end)
            |> Enum.map(&Integer.mod(&1, 2))

          validate(validate_points)
        end)

      [{size, result}] ++ acc
    end)
    |> Enum.reverse()
    |> Enum.reduce_while(nil, fn {size, results}, _acc ->
      if Enum.all?(results), do: {:halt, size}, else: {:cont, nil}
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

    # test_input2 =
    #   """
    #   2,1
    #   4,1
    #   4,4
    #   7,4
    #   7,1
    #   9,1
    #   9,9
    #   7,9
    #   7,6
    #   4,6
    #   4,9
    #   2,9
    #   """
    #   |> parse()

    # test_input3 =
    #   """
    #   2,1
    #   10,1
    #   10,3
    #   7,3
    #   7,6
    #   10,6
    #   10,8
    #   2,8
    #   2,6
    #   5,6
    #   5,3
    #   2,3
    #   """
    #   |> parse()

    # input =
    #   Advent.daily_input("2025", "09")
    #   |> parse()

    IO.puts("Test Answer Part 1 (50): #{inspect(part1(test_input), charlists: :as_lists)}")
    # IO.puts("Part 1: #{inspect(part1(input), charlists: :as_lists)}")
    IO.puts("Test Answer Part 2 (24): #{inspect(part2(test_input), charlists: :as_lists)}")

    # IO.puts(
    #   "Test Answer Part 2 (custom) (27): #{inspect(part2(test_input2), charlists: :as_lists)}"
    # )

    # IO.puts(
    #   "Test Answer Part 3 (custom) (27): #{inspect(part2(test_input3), charlists: :as_lists)}"
    # )

    # Not 4748769124 (high)
    # Not 2897445120 (too high)
    # Not 2862020028
    # Not 1704850740
    # Not 1696056570
    # IO.puts("Part 2: #{inspect(part2(input), charlists: :as_lists)}")
  end
end

# Only check vertical lines
# Only check against lines for intersection with current y height, exclude x > starting point

# """
# ............
# ..#X#..#X#..
# ..XOX..XOX..
# ..XOX..XOX..
# ..XO#XX#OX..
# ..XOOOOOOX..
# ..XO#XX#OX..
# ..XOX..XOX..
# ..XOX..XOX..
# ..#X#..#X#..
# ............
# """

# """
# ............
# ..#XXXXXXX#..
# ..XOOOOOOOX..
# ..#XX#O#XX#..
# .....XOX....
# .....XOX....
# ..#XX#O#XX#.
# ..XOOOOOOOX.
# ..#XXXXXXX#.
# ............
# """
