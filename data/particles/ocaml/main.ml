(* particles: immutable records in a list, a new list each step
   (List.map), as the heff version does. *)
type p = { x : int; y : int; vx : int; vy : int; hits : int }

let count = 1000
let steps = 400000

let move p =
  let vy = p.vy - 1 in
  let p = { p with x = p.x + p.vx; y = p.y + vy; vy } in
  let p =
    if p.x < 0 then { p with x = - p.x; vx = - p.vx; hits = p.hits + 1 }
    else if p.x >= 100000 then { p with x = 199998 - p.x; vx = - p.vx; hits = p.hits + 1 }
    else p
  in
  if p.y < 0 then { p with y = - p.y; vy = (- p.vy) * 9 / 10; hits = p.hits + 1 } else p

let () =
  let ps =
    List.init count (fun k ->
        { x = k * 7919 mod 100000; y = k * 104729 mod 100000; vx = k mod 201 - 100; vy = k mod 151 - 75; hits = 0 })
  in
  let rec run t ps = if t >= steps then ps else run (t + 1) (List.map move ps) in
  let ps = run 0 ps in
  let s = List.fold_left (fun a p -> a + p.x + 3 * p.y + 7 * p.hits + abs p.vx + abs p.vy) 0 ps in
  Printf.printf "check %d\n" s
