defmodule Aoc202608 do
  defp parse(input) do
    {:ok, regex} =
      "Seed: (?<seed>[a-z]+)\\nPassword start: (?<start>[\\d]+)\\nPassword length: (?<length>[\\d]+)"
      |> Regex.compile()

    regex
    |> Regex.named_captures(input)
    |> Map.update("length", 0, &String.to_integer/1)
    |> Map.update("start", 0, &String.to_integer/1)
  end

  defp part1(%{"seed" => seed, "start" => start, "length" => len}) do
    Enum.reduce_while(0..start, seed, fn x, str ->
      new_str = str <> String.reverse(String.slice(str, x, x + 1))

      if String.length(new_str) >= start + len do
        {:halt, new_str}
      else
        {:cont, new_str}
      end
    end)
    |> String.slice(start - 1, len)
  end

  # defp part2(input) do
  #   input
  # end

  def run() do
    test_input =
      """
      Seed: abcde
      Password start: 60
      Password length: 8
      """
      |> parse()

    input =
      """
      Seed: tgvndjps
      Password start: 1404
      Password length: 16
      """
      |> parse()

    IO.puts("Test Answer Part 1 (dceacbed): #{inspect(part1(test_input), charlists: :as_lists)}")
    IO.puts("Part 1: #{inspect(part1(input), charlists: :as_lists)}")
    # IO.puts("Test Answer Part 2: #{inspect(part2(test_input), charlists: :as_lists)}")
    # IO.puts("Part 2: #{inspect(part2(input), charlists: :as_lists)}")
  end
end
