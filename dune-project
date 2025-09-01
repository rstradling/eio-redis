(lang dune 3.20)

(name eio_redis)

(generate_opam_files true)

(source
 (github rstradling/eio_redis))

(authors "Ryan Stradling <ryanstradling@gmail.com>")

(maintainers "Ryan Stradling <ryanstradling@gmail.com>")

(license LICENSE)

(documentation https://github.com/rstradling/README.md)

(package
 (name eio_redis)
 (synopsis "A redis client using EIO")
 (description "A redis client using EIO")
 (depends ocaml dune (eio (>= 0.12))
          eio_main)
 (tags
  ("redis" "eio" "ocaml" your project)))

; See the complete stanza docs at https://dune.readthedocs.io/en/stable/reference/dune-project/index.html
