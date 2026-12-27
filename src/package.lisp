(defpackage #:theme-protocol
  (:documentation "The look of a user interface as data: typed tokens in two schemes, the facts that give
them to components, the rules that pick one, and the table from a widget to its component.
Contract: cl-stack docs/capabilities/theme.md.")
  (:use #:cl)
  (:nicknames #:stack-theme)
  (:export
   ;; conditions; the names are canvas-protocol's, where they come from
   #:canvas-error #:canvas-error-message
   #:canvas-theme-error #:canvas-unknown-token #:canvas-unknown-token-name
   ;; themes
   #:theme #:make-theme #:derive-theme #:*default-theme*
   #:theme-name #:theme-tokens #:theme-states #:theme-masks #:theme-styles #:theme-components
   #:find-theme-token #:theme-value #:theme-css-value
   #:theme-annotation
   ;; tokens and their values
   #:theme-token #:make-theme-token #:theme-token-name #:theme-token-kind
   #:theme-token-light #:theme-token-dark #:theme-token-css-name
   #:theme-color #:make-theme-color #:parse-theme-color
   #:theme-color-red #:theme-color-green #:theme-color-blue #:theme-color-alpha #:theme-color-hex
   #:theme-shadow #:make-theme-shadow
   #:theme-shadow-x #:theme-shadow-y #:theme-shadow-blur #:theme-shadow-color
   ;; which token applies
   #:component-style #:theme-style-program #:theme-style-assumptions
   ;; widgets
   #:theme-widgets #:widget-theme
   ;; for an end that is not Lisp
   #:theme-document #:theme-json #:parse-theme-json
   #:theme-vectors-pathname))
