\\ Give pattern handlers control of compound patterns and typecheck the surface form.

(target "declarations.shen")

(insert-after (set *custom-pattern-compiler*) (set *demodulation-function*))
(set *custom-pattern-compiler* false)

(insert-after (set *custom-pattern-reducer*) (set *custom-pattern-compiler*))
(set *custom-pattern-reducer* false)

(target "core.shen")

\\ Give handlers a chance to recognize compound patterns before the built-in
\\ constructor checks reject them.
(override <pattern>)

(defcc <pattern>
  [vector 0] := [vector 0];
  X := (compound-pattern X) where (cons? X);
  <simple-pattern> := <simple-pattern>;)

(insert-after custom-pattern-compiler constructor-error)

(define custom-pattern-compiler
  Arg OnFail -> (let Compiler (value *custom-pattern-compiler*)
                  (if (= Compiler false)
                      (thaw OnFail)
                      (Compiler Arg OnFail))))

(insert-after custom-pattern-reducer custom-pattern-compiler)

(define custom-pattern-reducer
  Arg -> (let Reducer (value *custom-pattern-reducer*)
           (if (= Reducer false)
               (fail)
               (Reducer Arg))))

(insert-after compound-pattern custom-pattern-reducer)

(define compound-pattern
  X -> (custom-pattern-compiler X (freeze (compound-pattern-h X))))

(insert-after compound-pattern-h compound-pattern)

(define compound-pattern-h
  [C A B] -> [C (compile-pattern-fragment A) (compile-pattern-fragment B)] where (constructor? C)
  Pattern -> (constructor-error Pattern))

(insert-after compile-pattern-fragment compound-pattern-h)

(define compile-pattern-fragment
  [vector 0] -> [vector 0]
  Pattern -> (compound-pattern Pattern) where (cons? Pattern)
  Pattern -> (gensym (protect Y)) where (= Pattern _)
  Pattern -> Pattern where (not (element? Pattern [-> <-]))
  Pattern -> (constructor-error Pattern))

\\ Ports can override how the compiler recognizes and unwraps custom patterns.
(insert-after custom-pattern? compile-pattern-fragment)

(define custom-pattern?
  [@p shen.custom-pattern _] -> true
  _ -> false)

(insert-after custom-pattern-body custom-pattern?)

(define custom-pattern-body
  [@p shen.custom-pattern Pattern] -> Pattern
  _ -> (simple-error "implementation error in shen.custom-pattern-body"))

\\ Keep the portable kernel's definition order without copying kl-body.
(move-after kl-body alpha-convert)

\\ Handle marked custom patterns before the three-element constructor rule.
\\ Only built-in constructors use the standard selectors.
(replace-rule triple-stack
  (match Test [[C Sa Sb] | S] [Ti | T] Continue -> ...)
  (with
    Test [Si | S] [Ti | T] Continue ->
      (custom-pattern-triple-stack Test (custom-pattern-body Si) S Ti T Continue)
      where (custom-pattern? Si)
    (original-rule)
      where (constructor? C)))

(insert-after custom-pattern-triple-stack triple-stack)

(define custom-pattern-triple-stack
  Test Pattern S Self T Continue
  -> (let Reduction (custom-pattern-reducer (@p Pattern Self))
       (if (tuple? Reduction)
           (let Tests (fst Reduction)
               Bindings (snd Reduction)
             (triple-stack (append (reverse Tests) Test)
                           (append (map (/. X (fst X)) Bindings) S)
                           (append (map (/. X (snd X)) Bindings) T)
                           (beta Pattern Self Continue)))
           (constructor-error Pattern))))

(target "t-star.shen")

\\ Strip compiler markers and curry custom patterns so the checker sees the
\\ source-level applications.
(wrap sigxrules)

(define sigxrules
  Def -> (let Sig+Rules (sigxrules/original Def)
         (@p (fst Sig+Rules)
             (map (fn unmark-rule-custom-patterns) (snd Sig+Rules)))))

(insert-after unmark-rule-custom-patterns sigxrules)

(define unmark-rule-custom-patterns
  (@p Patterns Action)
  -> (@p (map (fn unmark-custom-pattern) Patterns) Action))

(insert-after unmark-custom-pattern unmark-rule-custom-patterns)

(define unmark-custom-pattern
  [@p shen.custom-pattern Pattern] -> (unmark-custom-pattern (curry Pattern))
  [X | Y] -> [(unmark-custom-pattern X) | (unmark-custom-pattern Y)]
  X -> X)
