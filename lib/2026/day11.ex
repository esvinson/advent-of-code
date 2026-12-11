defmodule Aoc202611 do
  defp parse(input) do
    input
    |> String.split("\n", trim: true)
    |> Enum.map(fn row ->
      Regex.named_captures(
        ~r/^acc = (acc \+ (?<addval>[\-\d]+)|(?<subval>[\-\d]+) \- acc)(| if acc > (?<gt>[\-\d]+)| if acc < (?<lt>[\-\d]+))$/,
        row
      )
    end)
    |> Enum.map(fn
      %{"addval" => addval, "gt" => gt, "lt" => lt, "subval" => _subval} = map
      when addval != "" ->
        if map["gt"] != "" do
          {:gt, String.to_integer(gt), :add, String.to_integer(addval)}
        else
          if map["lt"] != "" do
            {:lt, String.to_integer(lt), :add, String.to_integer(addval)}
          else
            {:add, String.to_integer(addval)}
          end
        end

      %{"addval" => _addval, "gt" => gt, "lt" => lt, "subval" => subval} = map
      when subval != "" ->
        if map["gt"] != "" do
          {:gt, String.to_integer(gt), :sub, String.to_integer(subval)}
        else
          if map["lt"] != "" do
            {:lt, String.to_integer(lt), :sub, String.to_integer(subval)}
          else
            {:sub, String.to_integer(subval)}
          end
        end
    end)
  end

  defp part1(input) do
    input
    |> Enum.reduce(2026, fn
      {:gt, gt, :add, addval}, acc when acc > gt ->
        acc + addval

      {:lt, lt, :add, addval}, acc when acc < lt ->
        acc + addval

      {:add, addval}, acc ->
        acc + addval

      {:gt, gt, :sub, subval}, acc when acc > gt ->
        subval - acc

      {:lt, lt, :sub, subval}, acc when acc < lt ->
        subval - acc

      {:sub, subval}, acc ->
        subval - acc

      _, acc ->
        acc
    end)
  end

  defp part2(input) do
    input
    |> Enum.reverse()
    |> Enum.reduce([2026], fn
      {:gt, gt, :add, addval}, acc ->
        Enum.map(acc, fn x ->
          prev_acc = x - addval

          if x <= gt and prev_acc > gt do
            [x, prev_acc]
          else
            if x <= gt do
              x
            else
              if prev_acc > gt do
                prev_acc
              else
                []
              end
            end
          end
        end)
        |> List.flatten()

      {:lt, lt, :add, addval}, acc ->
        Enum.map(acc, fn x ->
          prev_acc = x - addval

          if x >= lt and prev_acc < lt do
            [x, prev_acc]
          else
            if x >= lt do
              x
            else
              if prev_acc < lt do
                prev_acc
              else
                []
              end
            end
          end
        end)
        |> List.flatten()

      {:add, addval}, acc ->
        Enum.map(acc, fn x -> x - addval end)

      {:gt, gt, :sub, subval}, acc ->
        Enum.map(acc, fn x ->
          prev_acc = subval - x

          if x <= gt and prev_acc > gt do
            [x, prev_acc]
          else
            if x <= gt do
              x
            else
              if prev_acc > gt do
                prev_acc
              else
                []
              end
            end
          end
        end)
        |> List.flatten()

      {:lt, lt, :sub, subval}, acc ->
        Enum.map(acc, fn x ->
          prev_acc = subval - x

          if x >= lt and prev_acc < lt do
            [prev_acc, x]
          else
            if x >= lt do
              x
            else
              if prev_acc < lt do
                prev_acc
              else
                []
              end
            end
          end
        end)
        |> List.flatten()

      {:sub, subval}, acc ->
        Enum.map(acc, fn x -> subval - x end)
    end)
    |> Enum.sort()
    |> Enum.dedup()
    |> Enum.count()
  end

  def run() do
    test_input =
      """
      acc = acc + 48 if acc < 460
      acc = 1538 - acc
      acc = 2109 - acc if acc > 1055
      acc = acc + 513
      acc = acc + -8 if acc > 1554
      acc = 3937 - acc
      acc = 4773 - acc if acc > 2385
      acc = acc + 1 if acc > 2380
      acc = 4765 - acc if acc < 2382
      acc = acc + -1 if acc < 2384
      acc = 4769 - acc if acc < 2385
      acc = acc + -359
      """
      |> parse()

    input =
      Advent.daily_input("2026", "11")
      |> parse()

    IO.puts("Test Answer Part 1 (3545): #{inspect(part1(test_input), charlists: :as_lists)}")
    IO.puts("Part 1: #{inspect(part1(input), charlists: :as_lists)}")
    IO.puts("Test Answer Part 2 (40): #{inspect(part2(test_input), charlists: :as_lists)}")
    # IO.puts("Part 2: #{inspect(part2(input), charlists: :as_lists)}")
  end
end

# 412
# 412+48 = 460
# 1538-460 = 1078
# 2109-1078= 1031
# 1031 + 513 = 1544
# 1544 - no change not > 1554
# 3937-1544=2393
# 4773-2393=2380
# 2380 - no change not > 2380
# 4765-2380=2385
# 2385 - no change not < 2384
# 2385 - no change not < 2385
# 2385+-359=2026
