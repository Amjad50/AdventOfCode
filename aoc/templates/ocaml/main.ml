let part1 inp = 0

let part2 inp = 0

let () =
  let inp = In_channel.with_open_bin Sys.argv.(1) In_channel.input_all in
  Printf.printf "Part 1: %d\n" (part1 inp);
  Printf.printf "Part 2: %d\n" (part2 inp)
