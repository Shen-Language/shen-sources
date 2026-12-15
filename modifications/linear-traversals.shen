\\ Avoid allocating discarded map results and nest associative macros in one pass.

(target "core.shen")

\\ Print each free variable without allocating a list of output results.
(replace-expressions free-variable-error-message
  (match (map (/. X (output " ~A" X)) FreeV))
  (with (for-each (/. X (output " ~A" X)) FreeV)))

(target "sys.shen")

(insert-after for-each cd)

(define for-each
  F [] -> true
  F [X | Xs] -> (let Ignored (F X)
                  (for-each F Xs)))

(target "load.shen")

\\ Evaluate and print forms in order without retaining the results of output.
(override eval-and-print)

(define eval-and-print
  X -> (for-each (/. Y (output "~S~%" (eval-kl (shen->kl Y)))) X))

(target "macros.shen")

\\ Nest the remaining bindings recursively so a long let needs only one macro
\\ pass.
(override process-let)

(define process-let
  [let W X Y Z | Rest] -> [let W X (process-let [let Y Z | Rest])]
  X -> X)

\\ Build the whole right-associated expression in one pass, avoiding repeated
\\ walks of the growing tree.
(override process-assoc)

(define process-assoc
  [F W X Y | Z] -> [F W (process-assoc [F X Y | Z])]
  X -> X)
