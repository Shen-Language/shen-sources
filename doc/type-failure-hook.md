# Type failure hook

A tool can learn where a definition or an expression fails to typecheck
from the goals the checker tried, without copying the checker. Set
`shen.*type-failure-hook*` to a function of one argument:

```shen
(set *events* [])
(set shen.*type-failure-hook* (/. E (set *events* [E | (value *events*)])))
```

When a rule of a definition, or an expression, fails to typecheck, the
checker checks it once more, at the point of failure. While it does, the
hook receives each goal `system-S-h` tries, then what failed:

- `[shen.goal X A Hypotheses Continuation]` for each goal: the term `X`,
  its type `A` and the assumptions.
- `[shen.rule-failed F N]`, before `type error in rule N of F` is raised.
- `[shen.expression-failed X]`, before `typecheck` returns `false`. `X` is
  the expression as the checker holds it, curried.

The second check sees the signatures and datatypes of the first, and its
inferences are not counted. Checks that pass cost what they did before, and
nothing is watched while spying. Set the hook back to `false`, between
checks, to stop. Its result is ignored.

## The goals

`A` and the assumptions are dereferenced. `X` has only its outermost
binding followed: it is the term the checker works on, so the term of a goal
derived from a larger one, such as the function or the argument of an
application, is the same object as in the larger goal's term. A tool finds
it there with its port's identity comparison: KLambda has none, and `=` and
`==` compare structure, so they cannot tell apart two equal subterms such as
two calls `(f X)`. Terms the checker builds are new objects, such as a
`let` or lambda body with a fresh term for its variable. A goal can be
reported twice. Variables bound by a pattern, `let` or lambda appear as
fresh terms, absvectors whose address 1 holds the variable's name.

`Continuation` is opaque, to compare by identity only. A goal that is the
last premise of its parent is given its parent's continuation, so a chain of
last premises shares one. An atom has no identity: the application it is the
argument of is the latest earlier goal with the same continuation whose term
ends in it.

The hook must not raise an error, typecheck anything, or change the hook or
spying: the kernel does not guard against these.
