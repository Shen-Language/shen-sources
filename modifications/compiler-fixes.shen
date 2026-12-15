\\ Handle cond clauses without defaults and extract Yacc parse results.

(target "core.shen")

\\ Add the [] base case so cond compiles without a final true clause. The
\\ generated code raises "condition failure" only if all tests fail.
(append-rules factor-recognisors
  [] -> [simple-error "condition failure"])

(target "reader.shen")

\\ Walk each cond test and result separately. Reading the pair as an
\\ application would treat the test as a function.
(insert-rule-after process-applications
  (match X Types -> X where (element? X Types))
  (insert
    [cond | X] Types -> [cond | (process-cond-clauses X Types)]))

(insert-after process-cond-clauses special-case)

(define process-cond-clauses
  []                   _     -> []
  [[Test Body] | Rest] Types -> [[(process-applications Test Types) (process-applications Body Types)]
                                 | (process-cond-clauses Rest Types)])

(target "yacc.shen")

\\ Match [remaining-input result] directly. Keep (hd (tl X)) as the fallback
\\ so longer parse results still yield their second element.
(prepend-rules <-out
  [_ X] -> X)
