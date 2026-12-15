\\ Register portable arities and external symbols, including streams and source forms.

(target "declarations.shen")

\\ Add arities for register-source-form and unregister-source-form. Drop the
\\ duplicate read-unit-string/1 entry.
(override (call initialise-arity-table))

(initialise-arity-table
  [abort 0 absolute 1 absvector? 1 absvector 1 address-> 3 adjoin 2 and 2 append 2 arity 1 assoc 2 atom? 1
  boolean? 1 bootstrap 1 bound? 1 bind 6 call 5 cd 1 char-stream? 1 compile 2 concat 2 cons 2 cons? 1 cn 2 close 1
  datatypes 0 declare 2 destroy 1 difference 2 do 2 element? 2 empty? 1 enable-type-theory 1 external 1
  error-to-string 1 eval 1 eval-kl 1 explode 1 external 1 factorise 1 factorise? 0 fail-if 2 fail 0
  fix 2 findall 7 foreign 1 fork 5 freeze 1 fresh 0 fst 1 fn 1 function 1 gensym 1 get 3 get-time 1
  address-> 3 <-address 2 <-vector 2 > 2 >= 2 = 2 hash 2 hd 1 hdv 1 hdstr 1 head 1 hush? 0 hush 1 if 3
  include 1 included 0 in-package 1 integer? 1 internal 1 intern 1 inferences 0 input 1 input+ 2
  implementation 0 include-all-but 1 intersection 2 internal 1 it 0 is 6 is! 6 language 0 length 1
  limit 1 lineread 1 list 1 load 1 < 2 <= 2 vector 1 macroexpand 1 map 2 mapcan 2 maxinferences 1 nl 1
  not 1 nth 2 n->string 1 number? 1 occurs-check 1 occurrences 2 occurs? 0 occurs-check 1 open 2 optimise 1
  optimise? 0 or 2 os 0 package 3 package? 1 port 0 porters 0 pos 2 preclude-all-but 1 print 1 profile 1
  print-prolog-vector 1 print-freshterm 1 printF 1 prolog-memory 1 profile-results 1 pr 2 ps 1 preclude 1
  preclude-all-but 1 protect 1 put 4 read-file-as-string 1 read-file-as-bytelist 1 read-file 1 read 1
  read-byte 1 read-from-string 1 read-from-string-unprocessed 1 read-unit-string 1 receive 1 release 0
  register-source-form 2 unregister-source-form 1
  remove 2 reverse 1 set 2 simple-error 1 snd 1 specialise 2 spy 1 spy? 0 step 1 step? 0 stinput 0
  stoutput 0 str 1 string->n 1 string->symbol 1 string? 1 subst 3 sum 1 symbol? 1 systemf 1 tail 1 tl 1
  tc 1 tc? 0 thaw 1 tlstr 1 track 1 tracked 0 trap-error 2 tuple? 1 type 2 return 5 unabsolute 1 undefmacro 1 unput 3
  unprofile 1 union 2 untrack 1 undefmacro 1 update-lambda-table 2 userdefs 0 vector 1 vector? 1
  vector-> 3 value 1 variable? 1 var? 5 version 0 when 5 write-byte 2 write-string 2 write-to-file 2 y-or-n? 1 + 2
  * 2 / 2 - 2 == 2 <e> 1 <end> 1 <!> 1 @p 2 @v 2 @s 2])

\\ Export *sterror*, sterror, warn and inline so package qualification leaves
\\ these names intact.
(override (call put))

(put shen external-symbols
     [! } { --> <-- && (intern ":") (intern ";") (intern ":=") (intern ",") _ *language* *implementation*
     *stinput* *sterror* *stoutput* *home-directory* *version* *maximum-print-sequence-size* *macros* *os* *release*
     *property-vector* @v @p @s *port* *porters* *hush* <- -> <e> == = >= > ==> /. <!> <end> $ - / * + <=
     < >> <> y-or-n? write-string write-to-file write-byte where when warn version verified variable? var?
     value vector-> <-vector vector vector? userdefs u! update-lambda-table unspecialise untrack unit unix
     union unput unprofile undefmacro unabsolute return type tuple? true trap-error tracked track time thaw tc? tc tl
     tlstr tlv tail systemf synonyms system-S? symbol symbol? string->symbol sum subst string? string->n
     stream string stinput sterror stoutput step sqts spy specialise snd simple-error set save str run reverse retract
     remove release read receive read-file read-file-as-bytelist read-file-as-string read-byte read-from-string
     read-from-string-unprocessed read-unit-string package? put preclude preclude-all-but ps prolog? protect profile-results
     profile prolog-memory print pr pos porters port package output out os or optimise optimise? open occurrences
     occurs-check occurs? n->string number? number null nth not nl mode macroexpand maxinferences mapcan map
     make-string load loaded list lineread limit length let lazy lambda language is intersection inferences
     intern integer? input input+ inline included include include-all-but it is is! in in-package internal implementation if
     hush? hush head hd hdv hdstr hash get get-time gensym fn function fst freeze fresh fork foreign fix
     file fail fail-if factorise factorise? findall false enable-type-theory explode external exception eval-kl
     eval error-to-string error empty? element? do difference destroy defun define defmacro defcc defprolog
     declare datatype datatypes ctxt cn cons? cons cond concat compile cd cases call char-stream? close bind bound? boolean? boolean
     bootstrap (intern "bar!") spy? step? atom? asserta assertz assoc arity append and adjoin <-address address->
     absvector? absvector absolute abort])
