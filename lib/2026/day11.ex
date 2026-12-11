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

  # defp part2(input) do
  #   input
  # end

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
    # IO.puts("Test Answer Part 2: #{inspect(part2(test_input), charlists: :as_lists)}")
    # IO.puts("Part 2: #{inspect(part2(input), charlists: :as_lists)}")
  end
end
