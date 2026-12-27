(in-package #:theme-protocol/tests)

;;; vectors/: the files are what this version answers, and the text of the rules says the same as
;;; the Datalog program.

(defun file-lines (text)
  "The lines of TEXT, however the checkout ends them."
  (uiop:split-string (remove #\Return text) :separator '(#\Newline)))

(deftest-parametrize a-vector-file-is-current
    ((name text) :rows (loop for (name . text) in *vector-files* collect (list name text)))
  (ok (equal (file-lines (funcall text))
             (file-lines (uiop:read-file-string (theme-vectors-pathname name)
                                                :external-format :utf-8)))
      name))

(deftest the-text-says-what-the-program-says
  (loop for (component variant states) in (rules-cases)
        do (ok (equal (plain-style *rules-theme* component states variant)
                      (component-style *rules-theme* component :states states :variant variant))
               (format nil "~(~S ~S ~S~)" component variant states)))
  (testing "the default theme, every subset of its states"
    (dolist (component '(:button :field :checkbox :table-row :menu-item))
      (dolist (variant (variants-of *default-theme* component))
        (ok (loop for states in (subsets (rest (theme-states *default-theme*)))
                  always (equal (plain-style *default-theme* component states variant)
                                (component-style *default-theme* component
                                                 :states states :variant variant)))
            (format nil "~(~S ~S~)" component variant)))))
  (testing "the rows of the default theme"
    (loop for (component variant states) in (default-cases)
          do (ok (equal (plain-style *default-theme* component states variant)
                        (component-style *default-theme* component
                                         :states states :variant variant))
                 (format nil "~(~S ~S ~S~)" component variant states)))))

(deftest the-rules-theme-tells-the-rules-apart
  (flet ((style (states &optional (variant :base))
           (component-style *rules-theme* :lamp :states states :variant variant)))
    (ok (eq :t3 (getf (style '(:low :middle :high)) :background)) "the last state wins")
    (ok (null (getf (style '(:low :high)) :border)) "a masked state says nothing")
    (ok (null (getf (style '(:low :high :top)) :border)) "a masked masker still masks")
    (ok (eq :t2 (getf (style '(:middle :high :top)) :background)))
    (ok (eq :t6 (getf (style '(:middle) :bright) :background))
        "the variant beats the base, whatever the state")
    (ok (eq :t1 (getf (style '(:high) :bright) :glow)))))

(deftest-parametrize a-font-list-is-taken-in-order
    ((note families installed platform use) :rows *font-cases*)
  ;; The rule of theme.md in Lisp: no end in Lisp picks a font itself yet, so it is not exported.
  (flet ((found (family)
           (cond ((find family *generic-families* :test #'string-equal))
                 ((string-equal family "-apple-system")
                  (and (string= platform "apple") "-apple-system"))
                 (t (find family installed :test #'string-equal)))))
    (ok (equal use (some #'found families)) note)))
