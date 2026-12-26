(* shapes: an immutable variant in a list, a new list each pass
   (List.map), as the heff version does; each float field boxed. *)
type shape = Circle of float | Rect of float * float | Tri of float * float * float

let count = 1000
let passes = 100000
let pi = 3.141592653589793

let area = function
  | Circle r -> pi *. r *. r
  | Rect (w, h) -> w *. h
  | Tri (a, b, c) ->
      let s = (a +. b +. c) *. 0.5 in
      sqrt (s *. (s -. a) *. (s -. b) *. (s -. c))

let perimeter = function
  | Circle r -> 2.0 *. pi *. r
  | Rect (w, h) -> 2.0 *. (w +. h)
  | Tri (a, b, c) -> a +. b +. c

let scale f = function
  | Circle r -> Circle (r *. f)
  | Rect (w, h) -> Rect (w *. f, h *. f)
  | Tri (a, b, c) -> Tri (a *. f, b *. f, c *. f)

let rec measure acc = function
  | [] -> acc
  | s :: ss -> measure (acc +. area s +. perimeter s) ss

let start k =
  if k mod 3 = 0 then Circle (1.0 +. float_of_int (k mod 17) *. 0.25)
  else if k mod 3 = 1 then Rect (1.0 +. float_of_int (k mod 13) *. 0.5, 2.0 +. float_of_int (k mod 7) *. 0.25)
  else
    let t = float_of_int (k mod 5) *. 0.5 in
    Tri (3.0 +. t, 4.0 +. t, 5.0 +. t)

let () =
  let rec run p acc ss =
    if p = passes then acc
    else run (p + 1) (measure acc ss) (List.map (scale (if p mod 2 = 0 then 1.25 else 0.8)) ss)
  in
  let acc = run 0 0.0 (List.init count start) in
  Printf.printf "check %d\n" (int_of_float (Float.floor acc))
