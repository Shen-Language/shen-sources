\\ Accept precompiled signature factories and check zero-argument signatures.

(target "types.shen")

\\ Defer signature construction until validation passes. Precompiled
\\ declarations can use the same checks.
(override declare)

(define declare
  F A -> (declare-with-signature F A
            (freeze (eval-kl (prolog-abstraction A)))))

(insert-after declare-with-signature declare)

\\ Keep validation before signature construction for ordinary and precompiled
\\ declarations alike. The factory allows build-time expansion to supply code.
(define declare-with-signature
  F A MakeSignature
  -> (let Rectify (rectify-type A)
          Variant? (prolog? (variancy (receive F) (receive Rectify)))
          Abstraction (thaw MakeSignature)
          UpDate (set *sigf* (assoc-> F Abstraction (value *sigf*)))
       F))

\\ For zero-argument functions, wrap the result type A as [--> A] before
\\ comparing it with the declared signature.
(override variancy)

(defprolog variancy
  F Rectify <-- (system-S-h [fn F] A [])
                (variancy-signature F A Signature)
                (variants? F Signature Rectify);)

(insert-after variancy-signature variancy)

(defprolog variancy-signature
  F A [--> A] <-- (when (= (arity F) 0)) !;
  _ A A <-- ;)
