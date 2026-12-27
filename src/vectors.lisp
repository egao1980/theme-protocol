(in-package #:theme-protocol)

(defun theme-vectors-pathname (name)
  "The pathname of the file NAME of vectors/, \"component-style.json\": rows by which an end in
any language tests its reading of the rules. vectors/README.md describes them."
  (check-type name string)
  (asdf:system-relative-pathname "theme-protocol" (concatenate 'string "vectors/" name)))
