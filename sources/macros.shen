\\           Copyright (c) 2010-2024, Mark Tarver

\\                  All rights reserved.

(package shen [char-stream?]

(define macroexpand
  X -> (let Fs (map (/. X (tl X)) (value *macros*))
         (macroexpand-h X Fs Fs (value *source-form-handlers*))))

(define macroexpand-h
  X [] _ _ -> X
  X [F | Fs] Macros Handlers ->
    (let Y (source-macro-walk F X Handlers)
      (if (= X Y)
          (macroexpand-h X Fs Macros Handlers)
          (macroexpand-h Y Macros Macros Handlers)))
  _ _ _ _ -> (simple-error "implementation error in shen.macroexpand-h"))

\* Preserve the ordinary walker when the registry is empty. Otherwise a
   registered container is opaque, including one produced by another macro.
   The source reader, not an inner macro, expands its body. *\
(define source-macro-walk
  F X [] -> (walk F X)
  _ X Handlers -> X where (cons? (source-form-handler X Handlers))
  F [X | Y] Handlers -> (F (map (/. Z (source-macro-walk F Z Handlers)) [X | Y]))
  F X _ -> (F X))

(define walk
  F [X | Y] -> (F (map (/. Z (walk F Z)) [X | Y]))
  F X -> (F X))

(define macros
  [defmacro F | Rest]         -> (process-def F Rest)
  [defcc | X]                 -> (yacc->shen X)
  [u! S]                      -> [protect (make-uppercase S)]
  [error String | Args]       -> [simple-error (mkstr String Args)]
  [output String | Args]      -> [pr (mkstr String Args) [stoutput]]
  [pr String]                 -> [pr String [stoutput]]
  [make-string String | Args] -> (mkstr String Args)
  [lineread]                  -> [lineread [stinput]]
  [input]                     -> [input [stinput]]
  [read]                      -> [read [stinput]]
  [input+ Type | Source]      -> (process-input+ [input+ Type | Source])
  [read-byte]                 -> (process-read-byte)
  [prolog? | Literals]        -> (call-prolog Literals)
  [defprolog F | Clauses]     -> (compile-prolog F Clauses)
  [datatype F | Rules]        -> (process-datatype F Rules)
  [@s | X]                    -> (process-@s [@s | X])
  [synonyms | X]              -> (process-synonyms X)
  [nl]                        -> [nl 1]
  [let | X]                   -> (process-let [let | X])
  [/. | X]                    -> (process-lambda [/. | X])
  [cases | X]                 -> (process-cases [cases | X])
  [time Process]              -> (process-time Process)
  [put X Pointer Y]           -> [put X Pointer Y [value *property-vector*]]
  [get X Pointer]             -> [get X Pointer [value *property-vector*]]
  [unput X Pointer]           -> [unput X Pointer [value *property-vector*]]
  [@c X]                      -> (rcons_form X)
  [@ch [X Colon A]]           -> (cons-form-respect-modes [- [X Colon [+ A]]])   where (= Colon (intern ":"))
  [@ch X]                     -> (cons-form-respect-modes X)
  [F W X Y | Z]               -> [F W (process-assoc [F X Y | Z])]
                                   where (element? F [@p @v append and or + * do])
  X -> X)

(define process-input+
  [input+ Type] -> [input-h+ (rcons_form Type) [stinput]]
  [input+ Type Source] -> [input-h+ (rcons_form Type) Source])

(define cons-form-respect-modes
  [+ X]   -> [+ (cons-form-respect-modes X)]
  [- X]   -> [- (cons-form-respect-modes X)]
  [bar! Y] -> Y
  [X | Y] -> [cons (cons-form-respect-modes X) (cons-form-respect-modes Y)]
  X -> X)

(define process-def
  F Rest -> (let Default [(protect X) -> (protect X)]
                 Def     (eval [define F | (append Rest Default)])
                 Record  (record-macro F (fn F))
                 F))

(define process-let
  [let W X Y Z | Rest] -> [let W X (process-let [let Y Z | Rest])]
  X -> X)

(define process-@s
  [@s W X Y | Z] -> [@s W (process-@s [@s X Y | Z])]
  [@s X Y] -> (let E (explode X)
                     (if (> (length E) 1)
                         (process-@s [@s | (append E [Y])])
                         [@s X Y]))   where (string? X)
  X -> X)

(define process-datatype
  F Rules
  -> (let D (intern-type F)
          Compile (compile (/. X (<datatype> X)) [D | Rules])
          D))

(define intern-type
  F -> (intern (cn (str F) "#type")))

(define process-synonyms
  X -> (synonyms-h (set *synonyms* (append X (value *synonyms*)))))

(define lambda-of-defun
  [defun _ [Var] Body] -> (eval [/. Var Body]))

(define synonyms-h
  Synonyms -> (let CurryTypes (map (/. X (curry-type X)) Synonyms)
                   DemodLambda (lambda-of-defun
                                 (shendef->kldef demod (compile-synonyms CurryTypes)))
                   Demod (set *demodulation-function* DemodLambda)
                synonyms))

(define compile-synonyms
  [] -> (let X (gensym (protect X)) [X -> X])
  [X SynX | Synonyms] -> [(rcons_form X) -> (rcons_form SynX)
                          | (compile-synonyms Synonyms)]
  _ -> (error "synonyms requires an even number of arguments~%"))

(define process-lambda
  [/. V W X | Y] -> [lambda V (process-lambda [/. W X | Y])]
  [/. X Y] -> (if (variable? X) [lambda X Y] (error "~S is not a variable~%" X))
  X -> X)

(define process-cases
  [cases true X | _] -> X
  [cases X Y] -> [if X Y [simple-error "error: cases exhausted"]]
  [cases X Y | Z] -> [if X Y (process-cases [cases | Z])]
  [cases X] -> (error "error: odd number of case elements~%")
  X -> X)

(define process-time
  Process          -> [let (protect Start)    [get-time run]
                           (protect Result)  Process
                           (protect Finish)  [get-time run]
                           (protect Time)    [- (protect Finish) (protect Start)]
                           (protect Message) [pr [cn "c#10;run time: "
                                                      [cn [str (protect Time)]
                                                          " secsc#10;"]]
                                                  [stoutput]]
                           (protect Result)]
  X -> X)

(define process-assoc
  [F W X Y | Z] -> [F W (process-assoc [F X Y | Z])]
  X -> X)

(define make-uppercase
  S -> (intern (mu-h (str S))))

(define mu-h
  "" -> ""
  (@s S Ss) -> (let ASCII (string->n S)
                    ASCII-32 (- ASCII 32)
                    Upper (if (and (>= ASCII 97) (<= ASCII 122)) (n->string ASCII-32) S)
                    (@s Upper (mu-h Ss))))

(define record-macro
  F Lambda -> (set *macros* (update-assoc F Lambda (value *macros*))))

(define update-assoc
  F Lambda [] -> [[F | Lambda]]
  F Lambda [[F | _] | Macros] -> [[F | Lambda] | Macros]
  F Lambda [Macro | Macros] -> [Macro | (update-assoc F Lambda Macros)]
  _ _ _ -> (simple-error "implementation error in shen.update-assoc"))

(define process-read-byte
  ->  (if (char-stream? (stinput))
          [string->n [read-unit-string [stinput]]]
          [read-byte [stinput]]))

(define call-prolog
  Literals -> (let Bindings [prolog-vector]
                   Lock [@v true 0 [vector 0]]
                   Key 0
                   Continuation [freeze true]
                   CLiterals (compile (/. X (<body> X)) Literals)
                   Received (received Literals)
                   B (gensym (protect V))
                   L (gensym (protect L))
                   K (gensym (protect K))
                   C (gensym (protect C))
                   Lambda [lambda B [lambda L [lambda K [lambda C (continue Received CLiterals B L K C)]]]]
                   [Lambda Bindings Lock Key Continuation]))

(define received
  [receive X] -> [X]
  [X | Y] -> (union (received X) (received Y))
  _ -> [])

(define prolog-vector
  -> (let Vector (absvector (value *prolog-memory*))
          PrintNamed (address-> Vector 0 print-prolog-vector)
          Ticketed (address-> Vector 1 2)
          Ticketed))

(define receive
  X -> X)

(define rcons_form
  [bar! Y] -> Y
  [X | Y] -> [cons (rcons_form X) (rcons_form Y)]
  X -> X)

(define tuple-up
  [X | Y] -> [@p X (tuple-up Y)]
  X -> X)

(define undefmacro
  F -> (do (set *macros* (remove (assoc F (value *macros*)) (value *macros*)))
           F))

)
