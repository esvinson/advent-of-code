defmodule Aoc202606 do
  defp parse(input) do
    input
    |> String.split("\n", trim: true)
  end

  defp build_links(input) do
    input
    |> Enum.reduce(%{}, fn row, acc ->
      [left, right] = String.split(row, "-", trim: true)
      rest = String.split(right, ",", trim: true)
      new_existing = Map.update(acc, left, rest, fn existing -> rest ++ existing end)

      Enum.reduce(rest, new_existing, fn x, acc2 ->
        Map.update(acc2, x, [left], fn existing -> [left] ++ existing end)
      end)
    end)
  end

  defp find_width_and_middle(links) do
    edges = Enum.filter(links, fn {_, x} -> length(x) == 3 end)
    width = div(Enum.count(edges), 4) + 2
    mid = div(width, 2)
    mid_point = {mid, mid}
    {width, mid_point}
  end

  defp fill_chart(_links, {_x, y}, width, layout, _visited) when y >= width, do: layout

  defp fill_chart(links, {x, y}, width, layout, visited) when x >= width,
    do: fill_chart(links, {0, y + 1}, width, layout, visited)

  # build top row
  defp fill_chart(links, {x, y}, width, layout, visited) when y == 0 do
    parent_val = Map.get(layout, {x - 1, y})

    next_val =
      links
      |> Map.get(parent_val)
      |> Enum.filter(fn check_val ->
        Enum.count(Map.get(links, check_val)) <= 3 and !MapSet.member?(visited, check_val)
      end)
      |> List.first()

    fill_chart(
      links,
      {x + 1, y},
      width,
      Map.put(layout, {x, y}, next_val),
      MapSet.put(visited, next_val)
    )
  end

  # left column
  defp fill_chart(links, {x, y}, width, layout, visited) when x == 0 do
    parent_val = Map.get(layout, {x, y - 1})

    next_val =
      links
      |> Map.get(parent_val)
      |> Enum.filter(fn check_val ->
        Enum.count(Map.get(links, check_val)) <= 3 and !MapSet.member?(visited, check_val)
      end)
      |> List.first()

    fill_chart(
      links,
      {x + 1, y},
      width,
      Map.put(layout, {x, y}, next_val),
      MapSet.put(visited, next_val)
    )
  end

  defp fill_chart(links, {x, y}, width, layout, visited) do
    parent_val1 = Map.get(layout, {x, y - 1})
    parent_val2 = Map.get(layout, {x - 1, y})
    links1 = Map.get(links, parent_val1)
    links2 = Map.get(links, parent_val2)

    [next_val] =
      MapSet.intersection(MapSet.new(links1), MapSet.new(links2))
      |> MapSet.to_list()
      |> Enum.reject(fn x -> MapSet.member?(visited, x) end)

    fill_chart(
      links,
      {x + 1, y},
      width,
      Map.put(layout, {x, y}, next_val),
      MapSet.put(visited, next_val)
    )
  end

  defp part1(input) do
    links = build_links(input)
    map_links = links |> Map.to_list()

    [{corner_val, _corner_links} | _rest] =
      Enum.filter(map_links, fn {_, x} -> length(x) == 2 end)

    {width, mid_point} = find_width_and_middle(links)

    fill_chart(links, {1, 0}, width, %{{0, 0} => corner_val}, MapSet.new([corner_val]))
    |> Map.get(mid_point)
  end

  # defp part2(input) do
  #   input
  # end

  def run() do
    test_input =
      """
      7-8
      6-9,8
      1-4,6
      5-7,6,2
      9-2,4
      3-1
      8-3
      """
      |> parse()

    input =
      Advent.daily_input("2026", "06")
      |> parse()

    IO.puts("Test Answer Part 1 (6): #{inspect(part1(test_input), charlists: :as_lists)}")
    IO.puts("Part 1: #{inspect(part1(input), charlists: :as_lists)}")
    # IO.puts("Test Answer Part 2 (): #{inspect(part2(test_input), charlists: :as_lists)}")
    # IO.puts("Part 2: #{inspect(part2(input), charlists: :as_lists)}")
  end
end
