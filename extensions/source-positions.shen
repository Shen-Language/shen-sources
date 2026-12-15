\\ Copyright (c) 2026 Bruno Deferrari.
\\ BSD 3-Clause License: http://opensource.org/licenses/BSD-3-Clause

\\ Documentation: doc/extensions/source-positions.md

(package shen.x.source-positions []

\\ Reads Bytes as read-from-string-unprocessed does, and gives the forms with
\\ a parallel tree of where each list and atom was.
(define read-with-positions
  Bytes -> (let Located (compile (/. X (<s-exprs> X)) Bytes)
             [(form Located) (positions Located)]))

\\ The kernel's shen.<s-exprs>, with each list and atom paired with the input
\\ at its start and after its end: tests/extensions/source-positions checks
\\ that they read alike.
(defcc <s-exprs>
  <from> shen.<lsb> <inner> shen.<rsb> <to> <s-exprs> := [(@p (shen.cons-form <inner>) [<from> <to>]) | <s-exprs>];
  <from> shen.<lrb> <inner> shen.<rrb> <to> <s-exprs> := (add-sexpr (@p <inner> [<from> <to>]) <s-exprs>);
  shen.<lcurly> <s-exprs>              := [{ | <s-exprs>];
  shen.<rcurly> <s-exprs>              := [} | <s-exprs>];
  shen.<bar> <s-exprs>                 := [bar! | <s-exprs>];
  shen.<semicolon> <s-exprs>           := [(intern ";") | <s-exprs>];
  shen.<colon> shen.<equal> <s-exprs>  := [(intern ":=") | <s-exprs>];
  shen.<colon> <s-exprs>               := [(intern ":") | <s-exprs>];
  shen.<comma> <s-exprs>               := [(intern ",") | <s-exprs>];
  shen.<comment> <s-exprs>             := <s-exprs>;
  <from> shen.<atom> <to> <s-exprs>    := [(located shen.<atom> <from> <to>) | <s-exprs>];
  shen.<whitespaces> <s-exprs>         := <s-exprs>;
  <e>                                  := [];)

\\ Each gives the input it is at, and takes none of it.
(define <from>
  X -> [X X])

(define <to>
  X -> [X X])

(define <inner>
  X -> (<s-exprs> X))

\\ shen.cons-form takes a written bar! as |.
(define located
  bar! _ _ -> bar!
  X From To -> (@p X [From To]))

(define add-sexpr
  (@p [(@p $ _) X] _) Y -> (append (explode (form X)) Y)
  X Y -> [X | Y])

(define form
  (@p X _) -> (form X)
  [X | Y] -> (map (/. Z (form Z)) [X | Y])
  X -> X)

(define position
  (@p X [From To]) -> [From To | (positions X)]
  X -> [[] [] | (positions X)])

(define positions
  [X | Y] -> (map (/. Z (position Z)) [X | Y])
  _ -> [])

)
