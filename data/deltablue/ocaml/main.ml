let size = 1000
let rounds = 1000
let modulus = 1000003

let required = 0
let preferred = 2
let strong_default = 3
let normal = 4
let weakest = 6

let stronger (a : int) b = a < b
let weaker_of (a : int) b = if a > b then a else b

type direction = Unsatisfied | Forward | Backward

type variable = {
  mutable value : int;
  mutable constraints : constr list;
  mutable determined_by : constr option;
  mutable mark : int;
  mutable walk : int;
  mutable stay : bool;
}

and constr = { kind : kind; strength : int; mutable direction : direction }

and kind =
  | Stay of variable
  | Edit of variable
  | Equality of variable * variable
  | Scale of { source : variable; target : variable; scale : variable; offset : variable }

let variable value =
  { value; constraints = []; determined_by = None; mark = 0; walk = weakest; stay = true }

let is_satisfied c = c.direction <> Unsatisfied

let output c =
  match c.kind with
  | Stay v | Edit v -> v
  | Equality (first, second) | Scale { source = first; target = second; _ } ->
    if c.direction = Forward then second else first

let input_of c first second = if c.direction = Forward then first else second

let each_variable f c =
  match c.kind with
  | Stay v | Edit v -> f v
  | Equality (first, second) -> f first; f second
  | Scale { source; target; scale; offset } -> f source; f target; f scale; f offset

let connect c = each_variable (fun v -> v.constraints <- c :: v.constraints) c

let rec without c = function
  | [] -> []
  | d :: rest -> if c == d then rest else d :: without c rest

let disconnect c =
  each_variable (fun v -> v.constraints <- without c v.constraints) c;
  c.direction <- Unsatisfied

let choose_method c mark =
  let towards wanted target = if stronger c.strength target.walk then wanted else Unsatisfied in
  c.direction <-
    (match c.kind with
     | Stay v | Edit v -> if v.mark = mark then Unsatisfied else towards Forward v
     | Equality (first, second) | Scale { source = first; target = second; _ } ->
       if first.mark = mark then if second.mark = mark then Unsatisfied else towards Forward second
       else if second.mark = mark || stronger second.walk first.walk then towards Backward first
       else towards Forward second)

let mark_inputs c mark =
  match c.kind with
  | Stay _ | Edit _ -> ()
  | Equality (first, second) -> (input_of c first second).mark <- mark
  | Scale { source; target; scale; offset } ->
    (input_of c source target).mark <- mark;
    scale.mark <- mark;
    offset.mark <- mark

let inputs_known c mark =
  match c.kind with
  | Stay _ | Edit _ -> true
  | Equality (first, second) | Scale { source = first; target = second; _ } ->
    let input = input_of c first second in
    input.mark = mark || input.stay || Option.is_none input.determined_by

let execute c =
  match c.kind with
  | Stay _ | Edit _ -> ()
  | Equality (first, second) ->
    if c.direction = Forward then second.value <- first.value else first.value <- second.value
  | Scale { source; target; scale; offset } ->
    if c.direction = Forward then target.value <- (source.value * scale.value) + offset.value
    else source.value <- (target.value - offset.value) / scale.value

let recalculate c =
  let settle walk stay =
    let out = output c in
    out.walk <- walk;
    out.stay <- stay;
    if stay then execute c
  in
  match c.kind with
  | Stay _ -> settle c.strength true
  | Edit _ -> settle c.strength false
  | Equality (first, second) ->
    let input = input_of c first second in
    settle (weaker_of c.strength input.walk) input.stay
  | Scale { source; target; scale; offset } ->
    let input = input_of c source target in
    settle (weaker_of c.strength input.walk) (input.stay && scale.stay && offset.stay)

let determines v c = match v.determined_by with Some d -> d == c | None -> false

let with_consumers v todo =
  List.fold_left
    (fun todo c -> if is_satisfied c && not (determines v c) then c :: todo else todo)
    todo v.constraints

let rec add_propagate mark = function
  | [] -> ()
  | c :: todo ->
    let out = output c in
    if out.mark = mark then failwith "cycle encountered";
    recalculate c;
    add_propagate mark (with_consumers out todo)

let satisfy c mark =
  choose_method c mark;
  if is_satisfied c then begin
    mark_inputs c mark;
    let out = output c in
    let overridden = out.determined_by in
    Option.iter (fun d -> d.direction <- Unsatisfied) overridden;
    out.determined_by <- Some c;
    add_propagate mark [ c ];
    out.mark <- mark;
    overridden
  end
  else if c.strength = required then failwith "could not satisfy a required constraint"
  else None

type planner = { mutable last_mark : int }

let next_mark planner =
  planner.last_mark <- planner.last_mark + 1;
  planner.last_mark

let incremental_add planner c =
  let mark = next_mark planner in
  let rec go = function None -> () | Some c -> go (satisfy c mark) in
  go (Some c)

let remove_propagate_from out =
  out.determined_by <- None;
  out.walk <- weakest;
  out.stay <- true;
  let rec go v unsatisfied todo =
    let unsatisfied =
      List.fold_left (fun acc c -> if is_satisfied c then acc else c :: acc) unsatisfied v.constraints
    in
    match with_consumers v todo with
    | [] -> unsatisfied
    | c :: todo ->
      recalculate c;
      go (output c) unsatisfied todo
  in
  go out [] []

let add planner kind strength =
  let c = { kind; strength; direction = Unsatisfied } in
  connect c;
  incremental_add planner c;
  c

let destroy planner c =
  if is_satisfied c then begin
    let out = output c in
    disconnect c;
    let unsatisfied = remove_propagate_from out in
    for strength = required to weakest - 1 do
      List.iter (fun d -> if d.strength = strength then incremental_add planner d) unsatisfied
    done
  end
  else disconnect c

let extract_plan planner edit =
  let mark = next_mark planner in
  let rec go plan = function
    | [] -> List.rev plan
    | c :: todo ->
      let out = output c in
      if out.mark <> mark && inputs_known c mark then begin
        out.mark <- mark;
        go (c :: plan) (with_consumers out todo)
      end
      else go plan todo
  in
  match edit.kind with Edit _ when is_satisfied edit -> go [] [ edit ] | _ -> []

let execute_plan plan = List.iter execute plan
let check (actual : int) expected = if actual <> expected then failwith (Printf.sprintf "expected %d, got %d" expected actual)
let mix hash value = ((hash * 31) + value) mod modulus

let chain_test n round hash =
  let planner = { last_mark = 0 } in
  let variables = Array.init (n + 1) (fun _ -> variable 0) in
  for i = 0 to n - 1 do
    ignore (add planner (Equality (variables.(i), variables.(i + 1))) required)
  done;
  let first = variables.(0) and last = variables.(n) in
  ignore (add planner (Stay last) strong_default);
  let edit = add planner (Edit first) preferred in
  let plan = extract_plan planner edit in
  let hash = ref hash in
  for i = 0 to 99 do
    first.value <- i + round;
    execute_plan plan;
    check last.value (i + round);
    hash := mix !hash last.value
  done;
  destroy planner edit;
  !hash

let change planner v value =
  let edit = add planner (Edit v) preferred in
  let plan = extract_plan planner edit in
  for _ = 1 to 10 do
    v.value <- value;
    execute_plan plan
  done;
  destroy planner edit

let check_all sources targets scale offset hash =
  let hash = ref hash in
  Array.iter2
    (fun source target ->
      check target.value ((source.value * scale) + offset);
      hash := mix !hash target.value)
    sources targets;
  !hash

let projection_test n round hash =
  let planner = { last_mark = 0 } in
  let scale = variable 10 and offset = variable 1000 in
  let sources = Array.init n variable and targets = Array.init n variable in
  Array.iter2
    (fun source target ->
      ignore (add planner (Stay source) normal);
      ignore (add planner (Scale { source; target; scale; offset }) required))
    sources targets;
  let source = sources.(n - 1) and target = targets.(n - 1) in
  change planner source (17 + round);
  check target.value (((17 + round) * 10) + 1000);
  let hash = mix hash target.value in
  change planner target 1050;
  check source.value 5;
  let hash = mix hash source.value in
  change planner scale 5;
  let hash = check_all sources targets 5 1000 hash in
  change planner offset 2000;
  check_all sources targets 5 2000 hash

let () =
  let chain = ref 0 and projection = ref 0 in
  for round = 0 to rounds - 1 do
    chain := chain_test size round !chain;
    projection := projection_test size round !projection
  done;
  Printf.printf "chain %d\nprojection %d\n" !chain !projection
