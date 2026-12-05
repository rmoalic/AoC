val inputFile = "input.txt";
exception ParseError;

fun stripLast str = String.substring(str, 0, ((String.size str) - 1));

val pattern = "roygbv";
val pattern_len = String.size pattern;

fun posOf #"r" = 1
  | posOf #"o" = 2
  | posOf #"y" = 3
  | posOf #"g" = 4
  | posOf #"b" = 5
  | posOf #"v" = 6
  | posOf _ = raise ParseError;

fun moveRobot (x :: xs) pos = let
    val bloc_pos = ((pos - 1) mod pattern_len) + 1
    val move = if bloc_pos >= x
               then (pattern_len - bloc_pos) + x
               else x - bloc_pos
in
    moveRobot xs (pos + move)
end
  | moveRobot [] pos = pos

fun bestMove pos: int = ((pos - 1) mod pattern_len) + 1

fun takeBest instructions best = let
    val remains = Array.sub (instructions, best)
in
    if remains > 0
    then (best, remains) before Array.update (instructions, best, 0)
    else takeBest instructions (if best = 1 then pattern_len else best - 1)
end

fun longestPath instructions = let
    val nb_instruction = ref (Array.foldl op+ 0 instructions)
    val pos = ref 1
in
    while !nb_instruction > 0 do let
        val (move, nb_move) = takeBest instructions (bestMove (!pos))
    in
        pos := moveRobot (List.tabulate (nb_move, fn x => move)) (!pos);
        nb_instruction := !nb_instruction - nb_move
    end;
    !pos - 1
end

fun part1 program = (moveRobot program 1) - 1;

fun part2 program = let
    fun arrIncr (arr, i) = let
        val old_value = Array.sub (arr, i)
    in
        Array.update (arr, i, old_value + 1)
    end
    val arr = Array.tabulate (pattern_len + 1, fn x => 0)
    val _ = List.app (fn x => arrIncr (arr, x)) program
in
    longestPath arr
end

fun parseInputLine line = line

fun parseInputFile file = let
    val inStream = TextIO.openIn file
    fun readLines stream =
        case TextIO.inputLine stream of
            NONE => []
          | SOME line => parseInputLine (stripLast line) :: readLines stream
in
    readLines inStream before TextIO.closeIn inStream
end

fun toProgram str = List.tabulate (String.size str, (fn x => (posOf o String.sub) (str, x)))

fun test () = let
    val examples = [("vbgyor", 30), ("roygbv", 11), ("obbvb",  16), ("vvvvvv", 35)]
    fun check (input, expected) = let
        val actual = part1 (toProgram input)
    in
        if actual = expected
        then ()
        else raise Fail ("Failed on \"" ^ input ^ "\": expected " ^ Int.toString expected ^ ", got " ^ Int.toString actual)
    end
in
    List.app check examples;
    print "All tests passed!\n"
end

val _ = test ()

val data = parseInputFile inputFile;
val prog = List.hd data;
val part1 = part1 (toProgram prog)
val _ = print ("solution part 1: " ^ (Int.toString (part1)) ^ "\n");

val part2 = part2 (toProgram prog)
val _ = print ("solution part 2: " ^ (Int.toString (part2)) ^ "\n");
