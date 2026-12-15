\\ Set the portable version, paths, Prolog capacity and loading defaults.

(target "declarations.shen")

\\ Keep *absolute* unqualified so the path routines and initializer share the
\\ same variable.
(exports [update-lambda-table shen *absolute*])

\\ Report the portable kernel release. The pristine source still identifies
\\ itself as 43.1.
(override (set *version*))
(set *version* "43.8")

(insert-after (set *absolute*) (set *residue*))
(set *absolute* [])

(insert-after (call prolog-memory) prolog-memory)

(prolog-memory 1e4)

(insert-after (set *loading?* 2) (call prolog-memory))
(set *loading?* false)
