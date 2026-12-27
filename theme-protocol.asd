(defsystem "theme-protocol"
  :version "0.1.0"
  :description "The look of a user interface as data: tokens, component styles, the widget table, JSON"
  :author "Nikolai Matiushev"
  :license "MIT"
  :depends-on ((:version "json-protocol" "0.22.0")
               (:version "logic-protocol" "0.9.0")
               (:version "logic-backend-datalog" "0.8.1"))
  :serial t
  :components ((:module "vectors"
                :components ((:static-file "README.md")
                             (:static-file "component-style.json")
                             (:static-file "default-theme.json")
                             (:static-file "fonts.json")
                             (:static-file "widget-theme.json")
                             (:static-file "widgets.json")))
               (:module "src"
                :serial t
                :components ((:file "package")
                             (:file "conditions")
                             (:file "values")
                             (:file "rules")
                             (:file "model")
                             (:file "default")
                             (:file "json")
                             (:file "widgets")
                             (:file "vectors"))))
  :in-order-to ((test-op (test-op "theme-protocol/tests"))))

(defsystem "theme-protocol/tests"
  :depends-on ("theme-protocol"
               (:version "rove" "0.15.1"))
  :pathname "tests"
  :serial t
  :components ((:file "package")
               (:file "theme-data-test")
               (:file "theme-review-test")
               (:file "widgets-test")
               (:file "vector-files")
               (:file "vectors-test"))
  :perform (test-op (o c)
             (unless (symbol-call :rove :run c)
               (error "tests failed for ~A" (component-name c)))))
