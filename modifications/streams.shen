\\ Respect streams and paths provided by a port and expose standard error.

(target "declarations.shen")

\\ Move this default to the guarded initialization below so a port can supply
\\ its own home directory.
(remove (set *home-directory*))

(insert-after (default *home-directory*) (set *custom-pattern-reducer*))

(if (not (bound? *home-directory*))
    (set *home-directory* "")
    skip)

(insert-after (default *sterror*) (default *home-directory*))

(if (not (bound? *sterror*))
    (set *sterror* (value *stoutput*))
    skip)

(target "sys.shen")

(insert-after sterror protect)

(define sterror
  -> (value *sterror*))

(target "types.shen")

(insert-after (declare sterror) (declare stinput))
(declare sterror [--> [stream out]])
