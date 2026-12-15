\\ Use dictionaries for symbol properties and print them without exposing buckets.

(add-file "dict.shen")
\\ Copyright (c) 2021 Bruno Deferrari.
\\ BSD 3-Clause License: http://opensource.org/licenses/BSD-3-Clause

(package shen []

(define dict
  Size -> (error "invalid initial dict size: ~S" Size) where (< Size 1)
  Size -> (let D (absvector (+ 3 Size))
               Tag (address-> D 0 dictionary)
               Capacity (address-> D 1 Size)
               Count (address-> D 2 0)
               Fill (fillvector D 3 (+ 2 Size) [])
             D))

(define dict?
  X -> (and (absvector? X)
            (= (trap-error (<-address X 0) (/. E not-dictionary))
               dictionary)))

(define dict-capacity
  Dict -> (<-address Dict 1))

(define dict-count
  Dict -> (<-address Dict 2))

(define dict-count->
  Dict Count -> (address-> Dict 2 Count))

(define <-dict-bucket
  Dict N -> (<-address Dict (+ 3 N)))

(define dict-bucket->
  Dict N Bucket -> (address-> Dict (+ 3 N) Bucket))

(define dict-update-count
  Dict OldBucket NewBucket -> (let Diff (- (length NewBucket)
                                           (length OldBucket))
                                (dict-count->
                                 Dict (+ Diff (dict-count Dict)))))

\\ Buckets count from 0. The kernel's hash counts from 1 and stays below its limit, so a limit
\\ one past the capacity reaches them all, but a port's hash may also give 0 or the limit.
(define dict-index
  Dict Key -> (let Capacity (dict-capacity Dict)
                   Hash (hash Key (+ 1 Capacity))
                (if (and (> Hash 0) (<= Hash Capacity))
                    (- Hash 1)
                    0)))

(define dict->
  Dict Key Value -> (let N (dict-index Dict Key)
                         Bucket (<-dict-bucket Dict N)
                         NewBucket (assoc-set Key Value Bucket)
                         Change (dict-bucket-> Dict N NewBucket)
                         Count (dict-update-count Dict Bucket NewBucket)
                      Value))

(define <-dict
  Dict Key -> (let N (dict-index Dict Key)
                   Bucket (<-dict-bucket Dict N)
                   Result (assoc Key Bucket)
                (if (empty? Result)
                    (error "value ~A not found in dict~%" Key)
                    (tl Result))))

(define dict-rm
  Dict Key -> (let N (dict-index Dict Key)
                   Bucket (<-dict-bucket Dict N)
                   NewBucket (assoc-rm Key Bucket)
                   Change (dict-bucket-> Dict N NewBucket)
                   Count (dict-update-count Dict Bucket NewBucket)
                 Key))

(define dict-fold
  F Dict Acc -> (let Limit (dict-capacity Dict)
                  (dict-fold-h F Dict Acc 0 Limit)))

(define dict-fold-h
  F Dict Acc End End -> Acc
  F Dict Acc Counter End -> (let B (<-dict-bucket Dict Counter)
                                 Acc (bucket-fold F B Acc)
                              (dict-fold-h F Dict Acc (+ 1 Counter) End)))

(define bucket-fold
  F [] Acc -> Acc
  F [[K | V] | Rest] Acc -> (F K V (bucket-fold F Rest Acc)))

(define dict-keys
  Dict -> (dict-fold (/. K _ Acc [K | Acc]) Dict []))

(define dict-values
  Dict -> (dict-fold (/. _ V Acc [V | Acc]) Dict []))

)

(target "declarations.shen")

\\ Use a dictionary so ports can supply native property storage.
(override (set *property-vector*))
(set *property-vector* (dict 20000))

(target "sys.shen")

\\ Per-key property lists no longer need these two bucket helpers.
(remove remove-pointer)

(remove change-pointer-value)

(insert-after assoc-set assoc)

(define assoc-set
  Key Value [] -> [[Key | Value]]
  Key Value [[Key | _] | Rest] -> [[Key | Value] | Rest]
  Key Value [Z | Rest] -> [Z | (assoc-set Key Value Rest)])

(insert-after assoc-rm assoc-set)

(define assoc-rm
  Key [] -> []
  Key [[Key | _] | Rest] -> Rest
  Key [Z | Rest] -> [Z | (assoc-rm Key Rest)])

\\ Update the property list for X and leave hashing to the dictionary.
(override put)

(define put
  X Pointer Y Dict -> (let Curr (trap-error (<-dict Dict X) (/. E []))
                           Added (assoc-set Pointer Y Curr)
                           Update (dict-> Dict X Added)
                        Y))

\\ Remove only the requested property, keeping the other properties of X.
(override unput)

(define unput
  X Pointer Dict -> (let Curr (trap-error (<-dict Dict X) (/. E []))
                         Removed (assoc-rm Pointer Curr)
                         Update (dict-> Dict X Removed)
                      X))

\\ Look up X before searching its properties so missing keys and missing
\\ properties keep distinct errors.
(override get)

(define get
  X Pointer Dict -> (let Entry (trap-error
                                (<-dict Dict X)
                                (/. E (error "~A has no attributes: ~S~%" X Pointer)))
                         Result (assoc Pointer Entry)
                      (if (empty? Result)
                          (error "attribute ~S not found for ~S~%" Pointer X)
                          (tl Result))))

(target "writer.shen")

(insert-after dictionary tuple)

(define dictionary
  D -> (make-string "(dict ...)"))
