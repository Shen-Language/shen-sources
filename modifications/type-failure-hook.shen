\\ Replay failed checks for diagnostics while preserving spy behavior and inference counts.

(target "declarations.shen")

(insert-after (set *watching*) (set *spy*))
(set *watching* false)

(insert-after (set *type-failure-hook*) (set *watching*))
(set *type-failure-hook* false)

(insert-after (set *failure-inferences*) (set *type-failure-hook*))
(set *failure-inferences* 0)

(target "t-star.shen")

\\ Add two fallback clauses to replay and report a failed expression.
\\ Successful checks still take the original path.
(append-rules toplevel-forms
  X A <-- (when (watch-again)) (system-S [X (intern ":") A] []);
  X _ <-- (expression-failed X);)

(insert-after expression-failed toplevel-forms)

(define expression-failed
  X _ _ _ _ -> (do (report-failure [expression-failed X]) false))

(insert-after watch pause-for-user)

\\ Spying shows the goal; otherwise the type failure hook receives it, with
\\ the term as the checker holds it, to compare by identity.
(define watch
  X A Hyps Bindings Lock Key Continuation
   -> (if (value *spy*)
          (show [X (intern ":") A] Hyps Bindings Lock Key Continuation)
          (do ((value *type-failure-hook*)
                [goal (lazyderef X Bindings) (deref A Bindings) (deref Hyps Bindings) Continuation])
              false)))

\\ Only the first clause changes. Route watched goals through watch so both
\\ spy and failure replay can observe them.
(replace-rule system-S-h
  (match X A Hyp <-- (when (value *spy*)) (show [X (intern ":") A] Hyp);)
  (with
    X A Hyp                         <-- (when (value *watching*)) (watch X A Hyp);))

\\ Retry just the failed rule for the hook, then report its function and rule
\\ number before raising the type error.
(replace-rule t*-rule
  (match F Counter _ _ _ <-- (bind Err (error "type error in rule ~A of ~A~%" (0 Counter) (0 F)));)
  (with
    _ _ Ps R A <-- (when (watch-again)) (t*-rule-h Ps R A);
    F Counter _ _ _ <-- (bind Err (rule-failed (0 F) (0 Counter)));))

(insert-after watch-again t*-rule)

\\ With a type failure hook set, and not spying, what failed is checked again
\\ for the hook, its inferences uncounted: see doc/type-failure-hook.md.
(define watch-again
  -> (if (or (value *spy*) (= (value *type-failure-hook*) false))
         false
         (do (set *failure-inferences* (inferences))
             (set *infs* 0)
             (set *watching* true)
             true)))

(insert-after report-failure watch-again)

(define report-failure
  Event -> (if (and (value *watching*) (not (value *spy*)))
               (do (set *watching* false)
                   (set *infs* (value *failure-inferences*))
                   ((value *type-failure-hook*) Event))
               skip))

(insert-after rule-failed report-failure)

(define rule-failed
  F N -> (do (report-failure [rule-failed F N])
             (error "type error in rule ~A of ~A~%" N F)))

(target "track.shen")

\\ Keep *watching* in sync with spy so ordinary tracing still reaches the
\\ shared goal observer.
(override spy)

(define spy
  + -> (do (set *watching* true) (set *spy* true))
  - -> (do (set *watching* false) (set *spy* false))
  _ -> (error "spy expects a + or a -.~%"))
