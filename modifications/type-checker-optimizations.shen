\\ Dereference a term once per search and skip empty hypothesis and datatype lists.

(target "t-star.shen")

\\ Use the Prolog calling convention directly so the recursive helper can
\\ reuse the dereferenced term.
(override by-hypothesis)

\\ X is dereferenced once here rather than once per hypothesis: a failed
\\ hypothesis unwinds its bindings, so (deref X) is the same on every iteration.
\\ An empty Hyp fails at once, without copying X.
(define by-hypothesis
  X A Hyp Bindings Lock Key Continuation
  -> (if (= (lazyderef Hyp Bindings) [])
         false
         (by-hypothesis-h (deref X Bindings) A Hyp
                          Bindings Lock Key Continuation)))

(insert-after by-hypothesis-h by-hypothesis)

(defprolog by-hypothesis-h
 X A (- [[Y Colon B] | _]) <-- (when (= Colon (intern ":"))) (when (= (0 X) Y)) (is! A B);
 X A (- [_ | Hyp])         <-- (by-hypothesis-h X A Hyp);)

\\ Move the empty-list check ahead of dereferencing the goal and hypotheses,
\\ then share both across datatype trials.
(override search-user-datatypes)

\\ P and Hyp are dereferenced once here rather than once per datatype: a failed
\\ datatype unwinds its bindings, so (deref P) and (deref Hyp) do not change.
\\ An empty Datatypes fails at once, without copying P or Hyp.
(define search-user-datatypes
  P Hyp Datatypes Bindings Lock Key Continuation
  -> (if (= (lazyderef Datatypes Bindings) [])
         false
         (search-user-datatypes-h (deref P Bindings) (deref Hyp Bindings)
                                  Datatypes Bindings Lock Key Continuation)))

(insert-after search-user-datatypes-h search-user-datatypes)

(defprolog search-user-datatypes-h
   P Hyp (- [[_ | Fn] | _]) <-- (call (Fn (0 P) (0 Hyp)));
   P Hyp (- [_ | Ds]) <-- (search-user-datatypes-h P Hyp Ds);)
