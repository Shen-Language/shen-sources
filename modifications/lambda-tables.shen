\\ Keep adapters on symbol properties, including precompiled and forward references.

(target "declarations.shen")

\\ Drop the unused duplicate of initialise-arity-table. Lambda adapters are
\\ installed by build-lambda-table.
(remove initialise-lambda-tables)

(insert-after set-lambda-form-entry lambda-entry)

(define set-lambda-form-entry
  [F | LambdaForm] -> (put F lambda-form LambdaForm))

\\ Store adapters on their symbols for direct lookup. Include the source-form
\\ API and dictionary printer at startup.
(override build-lambda-table)

(define build-lambda-table
  Fs -> (let LambdaEntries (map (/. X (lambda-entry X)) Fs)
             (for-each (/. X (set-lambda-form-entry X))
                  [[register-source-form | (/. Head Transformer (register-source-form Head Transformer))]
                   [unregister-source-form | (/. Head (unregister-source-form Head))]
                   [tuple | (/. X (tuple X))]
                   [pvar | (/. X (pvar X))]
                   [dictionary | (/. X (dictionary X))]
                   [print-prolog-vector | (/. X (print-prolog-vector X))]
                   [print-freshterm | (/. X (print-freshterm X))]
                   [printF | (/. X (printF X))]
                   | LambdaEntries])))

(target "reader.shen")

\\ When the reader discovers an arity, cache the adapter on the symbol and
\\ return the arity.
(override update-lambdatable)

(define update-lambdatable
  F N -> (let Lambda (eval-kl (lambda-function [F] N))
              Insert (set-lambda-form-entry [F | Lambda])
              N))

\\ Read the cached lambda-form property instead of scanning the global list.
\\ Zero-argument functions still run immediately.
(override fn)

(define fn
  F -> (F) where (= (arity F) 0)
  F -> (trap-error
        (get F lambda-form)
        (/. E (error  "fn: ~A is undefined~%" F))))

(target "sys.shen")

\\ Replace the adapter when arity changes. Clear any stale adapter when
\\ lambda-entry returns [].
(override update-lambda-table)

(define update-lambda-table
  F Arity -> (let AssertArity (put F arity Arity)
                  LambdaEntry (lambda-entry F)
                  Update (if (empty? LambdaEntry)
                             (unput F lambda-form)
                             (set-lambda-form-entry LambdaEntry))
               F))

(insert-after precompiled-function? update-lambda-table)

\\ Ports may override this hook when a compiled adapter preserves the current
\\ function binding. The default retains dynamic lookup and forward references.
(define precompiled-function?
  _ -> false)

(insert-after update-lambda-table/precompiled precompiled-function?)

(define update-lambda-table/precompiled
  F Arity MakeAdapter Safe?
  -> (if Safe?
         (let AssertArity (put F arity Arity)
              Adapter (thaw MakeAdapter)
              Update (if (= Arity 0)
                         (unput F lambda-form)
                         (set-lambda-form-entry [F | Adapter]))
           F)
         (update-lambda-table F Arity)))
