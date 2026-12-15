# Source positions

This extension reads source as the kernel's reader does, and also gives
where each list and atom was, for tools that report on source, such as
where a type error is. Ordinary reading does not change. Ports that want it
load `extensions/source-positions.shen`.

```shen
(shen.x.source-positions.read-with-positions (read-file-as-bytelist "f.shen"))
```

It reads a list of bytes as `read-from-string-unprocessed` does, without
macroexpansion, and gives `[Forms Positions]`. `Positions` has one node for
each form, and a node parallels its form: `[From To | Nodes]`, with one
node in `Nodes` for each element of a list. `From` is the input that remains
where the list or atom begins, and `To` the input that remains after it,
`[]` at the end of the input, so its offset is
`(- (length Bytes) (length From))`. The reader has only the input that
remains: a tool computes offsets, or lines, for the forms it reports.

A node whose `From` is `[]` has no position. These are what the reader
makes itself, such as the `cons` forms of `[a b | c]` and the characters of
`($ ab)`, and the punctuation `{ } : := ; , |` and a written `bar!`. The node
of `[a b]` has the position of the brackets, with nodes for `cons`, `a` and
the rest.

The extension has its own copy of the kernel's `shen.<s-exprs>`, and uses
the kernel's other nonterminals, so a port that overrides `shen.<atom>`
reads atoms its way here too. A syntax error is the kernel reader's, with
the same message. Its tests check that it reads the extensions' sources,
and inputs such as `($ ...)` and `[a | b]`, into the same forms as the
kernel's reader, and that each positioned span reads as its form.
