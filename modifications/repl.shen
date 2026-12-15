\\ Expose shen.repl and let ports customize error display.

(target "toplevel.shen")

\\ Rename the entry point to shen.repl so ports can start the interactive
\\ loop explicitly.
(remove shen.shen)

(insert-after shen.repl exports)

(define shen.repl
 -> (do (credits)
        (loop)))

\\ Route errors through toplevel-display-exception so ports can customize
\\ diagnostics without replacing the REPL loop.
(override loop)

(define loop
   -> (do (initialise_environment)
          (prompt)
          (trap-error (read-evaluate-print)
                      (/. E (toplevel-display-exception E)))
          (loop)))

(insert-after toplevel-display-exception loop)

(define toplevel-display-exception
  E -> (do (pr (error-to-string E) (stoutput)) (nl 0)))
