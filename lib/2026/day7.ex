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

  defp traverse([], [], mapping, _run_until_empty, _old_remaining), do: mapping

  defp traverse([], remaining, mapping, run_until_empty, old_remaining) do
    # We've ran through the entire remaining list and the count didn't change.
    if run_until_empty and Enum.count(remaining) == old_remaining do
      # IO.inspect(remaining, limit: :infinity)
      mapping
    else
      IO.puts("===> RESET")
      traverse(remaining, [], mapping, run_until_empty, Enum.count(remaining))
    end
  end

  defp traverse([current | rest], remaining, mapping, run_until_empty, old_remaining) do
    case current do
      {:location, name, pos} ->
        IO.inspect({:location, name, Map.get(mapping, name)})

        traverse(rest, remaining, Map.put(mapping, name, pos), run_until_empty, old_remaining)

      {:offset, name, parent, {xoffset, yoffset}} ->
        IO.inspect(
          {:offset, name, Map.get(mapping, name), parent, Map.get(mapping, parent),
           {xoffset, yoffset}}
        )

        if is_nil(Map.get(mapping, parent)) do
          # do nothing, we don't have all information
          if !is_nil(Map.get(mapping, name)) do
            IO.inspect(name, label: "===> o1")
            {x1, y1} = Map.get(mapping, name)

            traverse(
              rest,
              remaining,
              Map.put(mapping, parent, {x1 - xoffset, y1 - yoffset}),
              run_until_empty,
              old_remaining
            )
          else
            traverse(rest, [current] ++ remaining, mapping, run_until_empty, old_remaining)
          end
        else
          IO.inspect(name, label: "===> o2")
          {x1, y1} = Map.get(mapping, parent)

          traverse(
            rest,
            remaining,
            Map.put(mapping, name, {x1 + xoffset, y1 + yoffset}),
            run_until_empty,
            old_remaining
          )
        end

      {:between, name, parent1, parent2} ->
        IO.inspect(
          {:between, name, Map.get(mapping, name), parent1, Map.get(mapping, parent1), parent2,
           Map.get(mapping, parent2)}
        )

        if is_nil(Map.get(mapping, parent1)) or is_nil(Map.get(mapping, parent2)) do
          if !is_nil(Map.get(mapping, name)) and !is_nil(Map.get(mapping, parent1)) do
            IO.inspect(name, label: "===> b1")
            {x1, y1} = Map.get(mapping, name)
            {x2, y2} = Map.get(mapping, parent1)
            pos = {x1 + (x1 - x2), y1 + (y1 - y2)}

            traverse(
              rest,
              remaining,
              Map.put(mapping, parent2, pos),
              run_until_empty,
              old_remaining
            )
          else
            if !is_nil(Map.get(mapping, name)) and !is_nil(Map.get(mapping, parent2)) do
              IO.inspect(name, label: "===> b2")
              {x1, y1} = Map.get(mapping, name)
              {x2, y2} = Map.get(mapping, parent2)
              pos = {x1 + (x1 - x2), y1 + (y1 - y2)}

              traverse(
                rest,
                remaining,
                Map.put(mapping, parent1, pos),
                run_until_empty,
                old_remaining
              )
            else
              # Do nothing yet, we don't have all information
              traverse(rest, [current] ++ remaining, mapping, run_until_empty, old_remaining)
            end
          end
        else
          IO.inspect(name, label: "===> b3")
          {x1, y1} = Map.get(mapping, parent1)
          {x2, y2} = Map.get(mapping, parent2)
          pos = {x1 + div(x2 - x1, 2), y1 + div(y2 - y1, 2)}

          if name == "SHOVEL" and !run_until_empty do
            Map.put(mapping, name, pos)
          else
            traverse(
              rest,
              remaining,
              Map.put(mapping, name, pos),
              run_until_empty,
              old_remaining
            )
          end
        end
    end
  end

  defp find_equivalent([], _seen, equivalent), do: equivalent

  defp find_equivalent([current | rest], seen, equivalent) do
    case current do
      {:between, name, parent1, parent2} ->
        key1 = {name, parent1}
        key2 = {name, parent2}
        key3 = {parent1, parent2}

        equivalent =
          if Map.get(seen, key1),
            do: Map.put(equivalent, Map.get(seen, key1), parent2),
            else: equivalent

        equivalent =
          if Map.get(seen, key2),
            do: Map.put(equivalent, Map.get(seen, key2), parent1),
            else: equivalent

        equivalent =
          if Map.get(seen, key3),
            do: Map.put(equivalent, Map.get(seen, key3), name),
            else: equivalent

        seen = Map.put(seen, key1, parent2)
        seen = Map.put(seen, key2, parent1)
        seen = Map.put(seen, key3, name)
        find_equivalent(rest, seen, equivalent)

      {:offset, name, parent, offset} ->
        key1 = {:offset, name, offset}
        key2 = {:offset, parent, offset}

        equivalent =
          if Map.get(seen, key1),
            do: Map.put(equivalent, Map.get(seen, key1), parent),
            else: equivalent

        equivalent =
          if Map.get(seen, key2),
            do: Map.put(equivalent, Map.get(seen, key2), name),
            else: equivalent

        seen = Map.put(seen, key1, parent)
        seen = Map.put(seen, key2, name)
        find_equivalent(rest, seen, equivalent)

      _ ->
        find_equivalent(rest, seen, equivalent)
    end
  end

  defp part1(input) do
    input
    |> Enum.map(&translate/1)
    |> traverse([], %{}, false, 0)
    |> Map.get("SHOVEL")
  end

  defp remap(val, equivalents), do: Map.get(equivalents, val, val)

  defp remap_equivalent(sets, equivalents) do
    Enum.map(sets, fn
      {:location, name, pos} ->
        {:location, remap(name, equivalents), pos}

      {:between, name, parent1, parent2} ->
        {:between, remap(name, equivalents), remap(parent1, equivalents),
         remap(parent2, equivalents)}

      {:offset, name, parent, offset} ->
        {:offset, remap(name, equivalents), remap(parent, equivalents), offset}
    end)
  end

  defp part2(input) do
    sets =
      input
      |> Enum.map(&translate/1)

    equal =
      Enum.reduce_while(0..100, find_equivalent(sets, %{}, %{}), fn _x, acc ->
        new_acc =
          Map.new(acc, fn {key, val} ->
            {key, Map.get(acc, val, val)}
          end)

        if Map.equal?(acc, new_acc) do
          # no changes this iteration, return map
          {:halt, new_acc}
        else
          {:cont, new_acc}
        end
      end)
      |> IO.inspect(label: "Equivs ==>")

    sets
    |> remap_equivalent(equal)
    |> Enum.sort()
    |> Enum.dedup()
    |> traverse([], %{}, true, 0)
    |> Map.get("X")

    # |> Map.values()
    # |> IO.inspect(limit: :infinity)
  end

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

    # IO.puts(
    #   "Test Answer Part 1 (10185,13797): #{inspect(part1(test_input), charlists: :as_lists)}"
    # )

    # IO.puts("Part 1: #{inspect(part1(input), charlists: :as_lists)}")
    # IO.puts("Test Answer Part 2: #{inspect(part2(test_input), charlists: :as_lists)}")
    IO.puts("Part 2: #{inspect(part2(input), charlists: :as_lists)}")
  end
end

# chhtg js
# {:between, "PGBSK", nil, "RFJ", nil, "BVG", {14947, 13544}}
# {:between, "PGBSK", nil, "PJCR", nil, "RFJ", nil}
