# spec-dev-tool

`spec-dev-tool` is an OCaml CLI for managing agent decision documents in
`docs/agent-guide/`. It creates, lists, validates, and transitions documents
through their lifecycle.

## Install

Requirements: OCaml 5.5.2, opam 2.6.1, Dune 3.24.2, and Git. Package versions are pinned in `dune-project`.

```sh
opam switch create . ocaml-base-compiler.5.5.2
eval "$(opam env)"
opam install .
```

Verify the installation:

```sh
spec-dev-tool --help
```

Repository commands work from any directory inside a Git worktree. Run the
top-level help and follow its `AGENT WORKFLOW` for command guidance.

Simplification audits can define repository-specific operational rules at
`.spec-dev-tool/guides/find-simplifications.md`. The first
`spec-dev-tool guide find-simplifications` invocation creates a headings-only
template when that file is missing; later invocations validate and inline it.
`spec-dev-tool guide find-test-simplifications` uses the same repository rules
to audit redundant or implementation-pinning tests and test-only support code.

## Development

```sh
dune build @all
dune runtest
dune exec -- spec-dev-tool --help
```
