(lang dune 3.20)

(name redis-ocaml)

(generate_opam_files true)

(source
 (github username/reponame))

(authors "Ryan Stradling <ryanstradling@gmail.com>")

(maintainers "Ryan Stradling <ryanstradling@gmail.com>")

(license LICENSE)

(documentation https://url/to/documentation)

(package
 (name redis-ocaml)
 (synopsis "A redis client using EIO")
 (description "A redis client using EIO")
 (depends ocaml dune (eio (>= 0.12))
          eio_main)
 (tags
  ("add topics" "to describe" your project)))

; See the complete stanza docs at https://dune.readthedocs.io/en/stable/reference/dune-project/index.html
