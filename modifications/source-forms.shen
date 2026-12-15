\\ Expand source containers before arity discovery and hide their bodies from macros.

(target "declarations.shen")

(insert-after (set *source-form-handlers*) (set *macros*))
(set *source-form-handlers* [])

(target "macros.shen")

\\ Capture the source-form registry once so each macro pass sees the same
\\ handlers.
(override macroexpand)

(define macroexpand
  X -> (let Fs (map (/. X (tl X)) (value *macros*))
         (macroexpand-h X Fs Fs (value *source-form-handlers*))))

\\ Use source-macro-walk so ordinary macros leave registered containers
\\ intact for the reader.
(override macroexpand-h)

(define macroexpand-h
  X [] _ _ -> X
  X [F | Fs] Macros Handlers ->
    (let Y (source-macro-walk F X Handlers)
      (if (= X Y)
          (macroexpand-h X Fs Macros Handlers)
          (macroexpand-h Y Macros Macros Handlers)))
  _ _ _ _ -> (simple-error "implementation error in shen.macroexpand-h"))

(insert-after source-macro-walk macroexpand-h)

\* Preserve the ordinary walker when the registry is empty. Otherwise a
   registered container is opaque, including one produced by another macro.
   The source reader, not an inner macro, expands its body. *\
(define source-macro-walk
  F X [] -> (walk F X)
  _ X Handlers -> X where (cons? (source-form-handler X Handlers))
  F [X | Y] Handlers -> (F (map (/. Z (source-macro-walk F Z Handlers)) [X | Y]))
  F X _ -> (F X))

(target "reader.shen")

\\ Prepend each byte instead of copying the entire prefix. Restore input
\\ order for parsing and recording. Expand only successfully parsed forms.
(replace-expressions read-loop
  (match 2 (append Bytes [Byte]))
  (with [Byte | Bytes])

  (match (compile (/. X (<s-exprs> X)) Bytes))
  (with (process-sexprs (compile (/. X (<s-exprs> X)) (reverse Bytes))))

  (match (try-parse Bytes))
  (with (try-parse (reverse Bytes)))

  (match (do (record-it Bytes) Parse))
  (with (do (record-it (reverse Bytes)) (process-sexprs Parse))))

\\ Limit retries to parsing so a handler error cannot be mistaken for
\\ incomplete input.
(override try-parse)

\\ Only parsing is speculative. An empty expansion still consumes its input,
\\ and source-handler errors must not be retried as incomplete input.
(define try-parse
  Bytes -> (trap-error (compile (/. X (<s-exprs> X)) Bytes) (/. E i-failed!)))

(insert-after register-source-form whitespace?)

\* Source containers own their bodies before ordinary macros walk them.
   Expansions are source sequences, processed before arity discovery. *\
(define register-source-form
  Head Transformer ->
    (do (set *source-form-handlers*
          (update-assoc Head Transformer (value *source-form-handlers*)))
        Head)
      where (and (symbol? Head) (not (variable? Head)) (not (= Head package)))
  Head _ -> (error "invalid source-form head: ~S~%" Head))

(insert-after unregister-source-form register-source-form)

(define unregister-source-form
  Head -> (do (set *source-form-handlers*
                (remove (assoc Head (value *source-form-handlers*))
                        (value *source-form-handlers*)))
              Head))

(insert-after source-form-handler unregister-source-form)

(define source-form-handler
  [Head | _] Handlers -> (assoc Head Handlers)
  _ _ -> [])

(insert-after source-form-expansion source-form-handler)

(define source-form-expansion
  Form [_ | Transformer] ->
    (let Forms (Transformer Form)
      (if (source-form-list? Forms)
          Forms
          (error "source-form handler must return a list of forms: ~S~%" Form))))

(insert-after source-form-list? source-form-expansion)

(define source-form-list?
  [] -> true
  [_ | Forms] -> (source-form-list? Forms)
  _ -> false)

\\ Splice handler results into the input before arity discovery. Check again
\\ after macro expansion because a macro can produce a container.
(replace-rule unpackage&macroexpand
  (match [S-expr | S-exprs] -> ...)
  (with
    [Form | Forms] ->
      (let Handler (source-form-handler Form (value *source-form-handlers*))
        (if (cons? Handler)
            (unpackage&macroexpand (append (source-form-expansion Form Handler) Forms))
            (let Expanded (macroexpand Form)
              (if (or (packaged? Expanded)
                      (cons? (source-form-handler Expanded (value *source-form-handlers*))))
                  (unpackage&macroexpand [Expanded | Forms])
                  [Expanded | (unpackage&macroexpand Forms)]))))))

(target "types.shen")

(insert-after (declare register-source-form) demod)

(declare register-source-form [symbol --> [[A --> [list B]] --> symbol]])

(insert-after (declare unregister-source-form) (declare register-source-form))
(declare unregister-source-form [symbol --> symbol])
