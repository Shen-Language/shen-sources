(target "declarations.shen")

\\ Keep the later read-unit-string/1 entry and register the source-form API.
(replace-sequences (call initialise-arity-table)
  (match [put 4 read-unit-string 1])
  (with [put 4])

  (match [release 0])
  (with [release 0
    register-source-form 2 unregister-source-form 1]))

\\ Keep portable stream names, warn and inline unqualified in packages.
(replace-sequences (call put)
  (match [*stinput* *stoutput*])
  (with [*stinput* *sterror* *stoutput*])

  (match [when version])
  (with [when warn version])

  (match [stinput stoutput])
  (with [stinput sterror stoutput])

  (match [input+ included])
  (with [input+ inline included]))
