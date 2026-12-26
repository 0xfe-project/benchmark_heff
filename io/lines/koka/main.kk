// lines: wc and grep at once: the lines, the words (runs of characters
// other than space and tab), the bytes, and the lines with "heff" in them.
// Koka's std has no streaming file reader: the file is read whole
// (read-text-file) and its characters scanned once with string foreach,
// line by line: a newline ends a line (counted, its match flag reset), and
// a four-state matcher finds "heff" in the line.  The text is ASCII, so
// characters are bytes.  main FILE
module main

import std/os/env
import std/os/path
import std/os/file

pub fun main()
  match get-args()
    Cons(file, _) ->
      val text = read-text-file(file.path)
      var lines := 0
      var words := 0
      var bytes := 0
      var matches := 0
      var inw := False
      var seen := 0         // how much of "heff" the line's last characters are
      var matched := False  // whether the line has "heff"
      text.foreach fn(c)
        bytes := bytes + 1
        if c == '\n' then
          lines := lines + 1
          if matched then matches := matches + 1
          matched := False
          seen := 0
          inw := False
        else
          if c == ' ' || c == '\t' then inw := False
          elif !inw then
            words := words + 1
            inw := True
          if !matched then
            seen := (if c == 'h' then 1
                     elif seen == 1 && c == 'e' then 2
                     elif seen == 2 && c == 'f' then 3
                     elif seen == 3 && c == 'f' then 4
                     else 0)
            if seen == 4 then matched := True
      // a last line without a newline: not counted as a line, but its match is
      if matched then matches := matches + 1
      println("lines " ++ lines.show ++ " words " ++ words.show ++ " bytes " ++ bytes.show ++ " match " ++ matches.show)
    Nil -> println("main FILE")
