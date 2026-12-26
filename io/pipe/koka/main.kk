// pipe: stdin to stdout, a line at a time (std/os/readline's readline,
// over C stdio): each line as "N\tLINE\n", N its number from 1, LINE with
// a-z made A-Z (to-upper; the text is ASCII).  readline raises at the end
// of the input, which ends the loop.
module main

import std/os/readline

fun copy-lines(no : int) : <console,div> ()
  match try(readline)
    Ok(line) ->
      print(no.show ++ "\t" ++ line.to-upper ++ "\n")
      copy-lines(no + 1)
    Error(_) -> ()

pub fun main()
  copy-lines(1)
