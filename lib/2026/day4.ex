defmodule Aoc202604 do
  defp parse(input) do
    input
    |> String.split("\n", trim: true)
  end

  defp find_match(%{regex: regex, length: len}) do
    # first attempt, missing "50" as I'm not generating original leading zeros after the reverse this breaks the base test case
    # max_iterations = trunc(:math.pow(6, len)) - 1
    # Stream.map(0..max_iterations, fn x ->
    #   Integer.to_string(x, 6) |> String.reverse() |> IO.inspect()
    # end)

    # State tuple: {current_number, current_length, max_value_for_length}
    # I had gemini create this based on what I actually wanted.
    # Prompt used:
    # Algorithm to build everything from 0 to 5 and 00 to 55 and 000 to 555, base 6 but with leading zeros incrementally. Using elixir. I want this to be a stream.
    Stream.unfold({0, 1, 6}, fn
      {n, len, max} when n < max ->
        val =
          n
          |> Integer.to_string(6)
          |> String.pad_leading(len, "0")

        {val, {n + 1, len, max}}

      {_n, len, max} ->
        # Roll over to the next digit length (e.g., 5 -> 00, 55 -> 000)
        new_len = len + 1
        val = String.duplicate("0", new_len)
        {val, {1, new_len, max * 6}}
    end)
    |> Enum.reduce_while(0, fn str, _acc ->
      str_len = String.length(str)
      repeats = if rem(len, str_len) > 0, do: div(len, str_len) + 1, else: div(len, str_len)

      if Regex.match?(regex, String.duplicate(str, repeats)) do
        {:halt, str_len}
      else
        {:cont, 0}
      end
    end)
  end

  defp part1(input) do
    input
    |> Enum.map(fn row ->
      fixed_row =
        row
        |> String.replace("r", "0")
        |> String.replace("o", "1")
        |> String.replace("y", "2")
        |> String.replace("g", "3")
        |> String.replace("b", "4")
        |> String.replace("v", "5")

      {:ok, regex} = Regex.compile("^" <> String.replace(fixed_row, "?", "."))

      %{regex: regex, length: String.length(row)}
    end)
    |> Enum.map(&find_match/1)
    |> Enum.sum()
  end

  defp find_matches(stuff, len \\ 2)

  defp find_matches(stuff, len) do
    sets = Enum.chunk_every(stuff, len, len, Stream.cycle(["?"]))

    has_match? =
      Enum.reduce_while(0..(len - 1), true, fn offset, acc ->
        valid? =
          sets
          |> Enum.map(&Enum.at(&1, offset))
          |> Enum.sort()
          |> Enum.reject(fn x -> x == "?" end)
          |> Enum.dedup()
          |> case do
            [] -> true
            [_single_val] -> true
            _ -> false
          end

        if !valid? do
          {:halt, false}
        else
          {:cont, acc}
        end
      end)

    if has_match?, do: len, else: find_matches(stuff, len + 1)
  end

  defp part2(input) do
    str = Enum.join(input, "")

    chars =
      str
      |> String.split("", trim: true)

    just_chars =
      chars
      |> Enum.reject(fn x -> x == "?" end)
      |> Enum.dedup()

    case just_chars do
      [] -> 1
      [_single_val] -> 1
      _ -> find_matches(chars)
    end
  end

  def run() do
    test_input =
      """
      rgbrgbrgbr
      ?rv
      o??v???y
      ??bg?v??
      ??b?????
      ???
      """
      |> parse()

    test_input2 =
      """
      rro??
      ?g
      ?g???
      ??r?????
      ??g?
      ??
      yy?v?o
      ???v
      b?g??
      ?y??v?or
      ????r?o
      ??
      ?????
      ?r??v?r
      """
      |> parse()

    input =
      Advent.daily_input("2026", "04")
      |> parse()

    IO.puts("Test Answer Part 1 (16): #{inspect(part1(test_input), charlists: :as_lists)}")
    # commenting the below out because it's slow
    # IO.puts("Part 1: #{inspect(part1(input), charlists: :as_lists)}")
    IO.puts("Test Answer Part 2 (16): #{inspect(part2(test_input2), charlists: :as_lists)}")
    IO.puts("Part 2: #{inspect(part2(input), charlists: :as_lists)}")
  end
end
