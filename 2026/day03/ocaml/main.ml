let flat_box board x y =
  if not board.(y).(x) then 0
  else begin
    let len = Array.length board in
    let boxes = ref 0 in
    let size = ref 1 in
    while x + !size < len && y + !size < len do
      let s = !size in
      if board.(y + s).(x) && board.(y).(x + s) && board.(y + s).(x + s) then incr boxes;
      incr size
    done;
    !boxes
  end

let rotatable_box board x y =
  if not board.(y).(x) then 0
  else begin
    let len = Array.length board in
    let boxes = ref 0 in
    let size = ref 2 in
    while y + !size < len do
      let s = !size in
      for rot = 1 to s - 1 do
        if
          x - rot >= 0
          && x + s - rot < len
          && board.(y + s - rot).(x - rot)
          && board.(y + rot).(x + s - rot)
          && board.(y + s).(x + s - (2 * rot))
        then incr boxes
      done;
      incr size
    done;
    !boxes
  end

let part1 board =
  let boxes = ref 0 in
  for y = 0 to Array.length board - 1 do
    for x = 0 to Array.length board.(0) - 1 do
      boxes := !boxes + flat_box board x y
    done
  done;
  !boxes

let part2 board =
  let boxes = ref 0 in
  for y = 0 to Array.length board - 1 do
    for x = 0 to Array.length board.(0) - 1 do
      boxes := !boxes + flat_box board x y + rotatable_box board x y
    done
  done;
  !boxes

let () =
  let inp = In_channel.with_open_bin Sys.argv.(1) In_channel.input_all in
  let board =
    String.split_on_char '\n' (String.trim inp)
    |> List.map (fun line -> Array.init (String.length line) (fun x -> line.[x] = '#'))
    |> Array.of_list
  in
  assert (Array.length board > 0 && Array.length board = Array.length board.(0));

  Printf.printf "Part 1: %d\n" (part1 board);
  Printf.printf "Part 2: %d\n" (part2 board)
