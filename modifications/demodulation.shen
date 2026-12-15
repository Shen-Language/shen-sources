\\ Install the synonym reducer as a closure without redefining a global function.

(target "declarations.shen")

(insert-after (set *demodulation-function*) (set *userdefs*))
(set *demodulation-function* (/. X X))

(target "macros.shen")

(insert-after lambda-of-defun process-synonyms)

(define lambda-of-defun
  [defun _ [Var] Body] -> (eval [/. Var Body]))

\\ Compile the synonym rules into a closure so ports can update them without
\\ redefining demod.
(override synonyms-h)

(define synonyms-h
  Synonyms -> (let CurryTypes (map (/. X (curry-type X)) Synonyms)
                   DemodLambda (lambda-of-defun
                                 (shendef->kldef demod (compile-synonyms CurryTypes)))
                   Demod (set *demodulation-function* DemodLambda)
                synonyms))

(target "types.shen")

\\ Call the current synonym reducer. It starts as the identity until synonyms
\\ are installed.
(override demod)

(define demod
  X -> (let F (value *demodulation-function*)
         (F X)))
