(load "extensions/source-positions.shen")

(define source-positions-test.spans
  Bytes [[] [] | Nodes] -> [- | (map (/. N (source-positions-test.spans Bytes N)) Nodes)]
  Bytes [From To | Nodes] -> [(- (length Bytes) (length From)) (- (length Bytes) (length To))
                              | (map (/. N (source-positions-test.spans Bytes N)) Nodes)])

(define source-positions-test.read
  String -> (let Bytes (shen.str->bytes String)
                 Read (shen.x.source-positions.read-with-positions Bytes)
              [(hd Read) (map (/. N (source-positions-test.spans Bytes N)) (hd (tl Read)))]))

(define source-positions-test.kernel
  Bytes -> (trap-error (compile (/. X (shen.<s-exprs> X)) Bytes) (/. E (error-to-string E))))

(define source-positions-test.extension
  Bytes -> (trap-error (hd (shen.x.source-positions.read-with-positions Bytes))
                       (/. E (error-to-string E))))

\\ The forms are the kernel reader's, and each positioned span reads as its form.
(define source-positions-test.agrees?
  Bytes -> (let Kernel (source-positions-test.kernel Bytes)
             (and (= (source-positions-test.extension Bytes) Kernel)
                  (or (string? Kernel)
                      (source-positions-test.spans-read?
                        (shen.x.source-positions.read-with-positions Bytes))))))

(define source-positions-test.spans-read?
  [Forms Nodes] -> (source-positions-test.all-read? Forms Nodes))

(define source-positions-test.all-read?
  [X | Xs] [N | Ns] -> (and (source-positions-test.reads? X N) (source-positions-test.all-read? Xs Ns))
  _ _ -> true)

(define source-positions-test.reads?
  X [[] [] | Nodes] -> (source-positions-test.all-read? X Nodes)
  X [From To | Nodes]
  -> (and (= (source-positions-test.kernel (source-positions-test.between From To)) [X])
          (source-positions-test.all-read? X Nodes)))

(define source-positions-test.between
  From To -> (source-positions-test.take From (- (length From) (length To))))

(define source-positions-test.take
  _ 0 -> []
  [B | Bs] N -> [B | (source-positions-test.take Bs (- N 1))])

(extension-tests.assert-equal
  "source positions of lists and atoms"
  (source-positions-test.read "(f [a b] c#34;sc#34;) ($ xy) <>")
  [[[f [cons a [cons b []]] "s"] "x" "y" [vector 0]]
   [[0 13 [1 2] [3 8 [-] [4 5] [- [-] [6 7] [-]]] [9 12]] [-] [-] [21 23 [-] [-]]]])

(extension-tests.assert-equal
  "source positions skip comments and leave punctuation without positions"
  (source-positions-test.read "\\ cc#10;(a {b} \* m *\ x:=y)")
  [[[a { b } x := y]]
   [[5 25 [6 7] [-] [9 10] [-] [20 21] [-] [23 24]]]])

(extension-tests.assert-equal
  "source positions read what the kernel reader reads, errors included"
  (map (/. S (source-positions-test.agrees? (shen.str->bytes S)))
       ["[a bar! b]" "[a b bar! c d]" "($ ($ a))" "($ [a])" "($ (a))" "($ {)" "($ |)"
        "($)" "($ a b)" "[$ x]" "(f ($ xy))" "<>" "a:=b" "{a --> b}" "1abc" "--1" "1.5e3"
        "[a | b]" "[a |]" "()" "[]" "a(b)c" "c#34;c#34;34;c#34;" "" "  " ")" "(a b" "(a \* b"])
  [true true true true true true true true true true true true true true true true true
   true true true true true true true true true true true])

(extension-tests.assert-equal
  "source positions read the extensions as the kernel reader does"
  (map (/. F (source-positions-test.agrees? (read-file-as-bytelist (cn "extensions/" F))))
       ["expand-dynamic.shen" "factorise-defun.shen" "features.shen" "launcher.shen"
        "namespaces.shen" "programmable-pattern-matching.shen" "source-positions.shen"
        "type-annotations.shen"])
  [true true true true true true true true])
