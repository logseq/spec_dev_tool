#!/bin/sh
set -eu

root=$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)
. "$root/toolchain.env"

fail=0
clean() {
  env -u CLICOLOR_FORCE -u OPAMCOLOR NO_COLOR=1 CLICOLOR=0 OPAMCOLOR=never "$@"
}
check() {
  if [ "$2" != "$3" ]; then
    printf '%s\n' "toolchain check FAILED: $1 is '${3:-missing}', expected '$2'" >&2
    fail=1
  fi
}
need() {
  command -v "$1" >/dev/null 2>&1 || { printf '%s\n' "toolchain check FAILED: $1 is not on PATH" >&2; exit 1; }
}

need opam
check "opam CLI" "$OPAM_CLIENT_VERSION" "$(clean opam --version)"
need ocamlc
check "OCaml compiler" "$OCAML_COMPILER_VERSION" "$(clean ocamlc -version)"
need dune
check "Dune" "$DUNE_VERSION" "$(clean dune --version)"
if [ -n "${MELANGE_VERSION:-}" ]; then
  need melc
  check "Melange" "Melange $MELANGE_VERSION" "$(clean melc --version | sed 's/ (Using OCaml:.*//')"
fi
if [ -n "${JS_OF_OCAML_VERSION:-}" ]; then
  need js_of_ocaml
  check "js_of_ocaml" "$JS_OF_OCAML_VERSION" "$(clean js_of_ocaml --version)"
fi

installed=$(clean opam list --installed --short --columns=name,version --color=never)
pkg() { printf '%s\n' "$installed" | awk -v n="$1" '$1 == n {print $2; exit}'; }
check_pkg() { check "opam package $1" "$2" "$(pkg "$1")"; }
check_pkg ocaml "$OCAML_COMPILER_VERSION"
check_pkg dune "$DUNE_VERSION"
[ -z "${MELANGE_VERSION:-}" ] || check_pkg melange "$MELANGE_VERSION"
[ -z "${JS_OF_OCAML_VERSION:-}" ] || check_pkg js_of_ocaml "$JS_OF_OCAML_VERSION"
[ -z "${JS_OF_OCAML_COMPILER_VERSION:-}" ] || check_pkg js_of_ocaml-compiler "$JS_OF_OCAML_COMPILER_VERSION"
[ -z "${JS_OF_OCAML_PPX_VERSION:-}" ] || check_pkg js_of_ocaml-ppx "$JS_OF_OCAML_PPX_VERSION"
[ -z "${DUNE_BUILD_INFO_VERSION:-}" ] || check_pkg dune-build-info "$DUNE_BUILD_INFO_VERSION"
[ -z "${DUNE_CONFIGURATOR_VERSION:-}" ] || check_pkg dune-configurator "$DUNE_CONFIGURATOR_VERSION"

if [ "$fail" -ne 0 ]; then
  exit 1
fi
printf '%s\n' "Toolchain check passed: OCaml $OCAML_COMPILER_VERSION, opam $OPAM_CLIENT_VERSION, Dune $DUNE_VERSION${MELANGE_VERSION:+, Melange $MELANGE_VERSION}${JS_OF_OCAML_VERSION:+, js_of_ocaml $JS_OF_OCAML_VERSION}${JS_OF_OCAML_COMPILER_VERSION:+, js_of_ocaml-compiler $JS_OF_OCAML_COMPILER_VERSION}"
