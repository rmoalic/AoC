val inputFile = "input.txt";

fun stripLast str = String.substring(str, 0, ((String.size str) - 1));

fun qsort func = let
    fun sort [] = []
      | sort (lhd :: ltl) = sort (List.filter (fn x => func (x, lhd)) ltl)
                            @ [lhd]
                            @ sort (List.filter (fn x => not (func(x, lhd))) ltl)
in
    sort
end

fun arrIncr (arr, i) = let
    val old_value = Array.sub (arr, i)
in
    Array.update (arr, i, old_value + 1)
end
fun histogram values max = let
    val arr = Array.tabulate (max, fn x => 0)
    val _ = List.app (fn x => arrIncr (arr, x)) values
    val pairs = Array.foldri (fn (i, x, acc) =>
                                 if x > 0
                                 then (i, x) :: acc
                                 else acc
                             ) [] arr;
in
    pairs
end

fun part1 input = let
    val pairs = histogram input 1000
    val sorted_pair = qsort (fn (a, b) => #2 a > #2 b) pairs
    val most_common = List.take (sorted_pair, 3)
in
    List.foldr (fn (x, acc) => #1 x * acc) 1 most_common
end

fun part2 input = let
    val pairs = histogram input 1000
    val sorted_pair = qsort (fn (a, b) => #2 a < #2 b) pairs
    val least_common = List.take (sorted_pair, 3)
in
    List.foldr (fn (x, acc) => #1 x * acc) 1 least_common
end

fun parseInputLine line = valOf (Int.fromString line)

fun parseInputFile file = let
    val inStream = TextIO.openIn file
    fun readLines stream =
        case TextIO.inputLine stream of
            NONE => []
          | SOME line => parseInputLine (stripLast line) :: readLines stream
in
    readLines inStream before TextIO.closeIn inStream
end

val data = parseInputFile inputFile;

val part1 = part1 data
val _ = print ("solution part 1: " ^ (Int.toString (part1)) ^ "\n");

val part2 = part2 data
val _ = print ("solution part 2: " ^ (Int.toString (part2)) ^ "\n");
