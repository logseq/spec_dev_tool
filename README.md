# spec-dev-tool

`spec-dev-tool` is an OCaml CLI for managing agent decision documents in
`docs/agent-guide/`. It creates, lists, validates, and transitions documents
through their lifecycle.

## Install

This repository uses the fixed Logseq OCaml toolchain below. Do not upgrade
these tools independently. Any toolchain change requires explicit coordinated
approval across the Logseq OCaml repositories, then refresh `toolchain.env`,
CI, any lockfiles, docs and caches together and rerun the build and test suite.

- OCaml compiler 5.5.2
- opam CLI 2.6.1
- Dune 3.24.2

This native OCaml CLI does not use Melange, js_of_ocaml, `js_of_ocaml-compiler`,
`js_of_ocaml-ppx`, `dune-build-info` or `dune-configurator`. The package
metadata keeps its consumer compatibility floors. The repository has no
checked-in opam lockfile or OCaml CI lane, so `toolchain.env` and
`scripts/check-toolchain.sh` are the local drift guard.

Install opam CLI 2.6.1, then create a fresh local switch and pin the build tools
before installing dependencies:

```sh
opam switch create . --no-install --yes --packages=ocaml-base-compiler.5.5.2,dune.3.24.2
eval "$(opam env)"
opam install . --deps-only --with-test --yes
./scripts/check-toolchain.sh
opam install . --yes
./scripts/check-toolchain.sh
```

The switch creation pins every build tool with `--no-install`, so local packages
cannot auto-install against floating tools. If dependency solving proposes
changing any pinned tool, stop instead of upgrading and adjust the coordinated
toolchain first. Verify the installation:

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
