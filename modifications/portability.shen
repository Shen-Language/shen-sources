\\ Handle empty vectors and host-specific representations before reading vector tags.

(target "sys.shen")

\\ Check that slot zero is numeric before comparing it with zero. Other
\\ abstract vectors can carry symbolic tags.
(override vector?)

(define vector?
  X -> (and (absvector? X)
            (let X (trap-error (<-address X 0) (/. E -1))
              (and (number? X) (>= X 0)))))

\\ Guard only the tag read. An empty abstract vector has no slot zero and
\\ must fail the tuple test.
(override tuple?)

(define tuple?
  X -> (and (absvector? X)
            (= tuple (trap-error (<-address X 0) (/. E not-tuple)))))

(target "prolog.shen")

\\ Reject non-vectors first and catch errors only when reading the Prolog
\\ variable tag.
(override pvar?)

(define pvar?
  X -> (and (absvector? X)
            (= (trap-error (<-address X 0) (/. E not-pvar)) pvar)))

(target "writer.shen")

(insert-after (set *empty-absvector*) vector->str)

(set *empty-absvector* (absvector 0))

(insert-after empty-absvector? (set *empty-absvector*))

(define empty-absvector?
  X -> (= X (value *empty-absvector*)))

\\ Skip empty vectors before reading slot zero and recognize the dictionary
\\ tag so the printer can hide its buckets.
(override print-vector?)

(define print-vector?
  P -> (and (not (empty-absvector? P))
            (let First (<-address P 0)
              (or (= First tuple)
                  (= First pvar)
                  (= First dictionary)
                  (and (not (number? First)) (fbound? First))))))
