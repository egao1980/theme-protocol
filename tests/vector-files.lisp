(in-package #:theme-protocol/tests)

;;; The files of vectors/, made here and compared with what is committed (vectors-test.lisp).
;;; After a change that is meant: (theme-protocol/tests:write-vector-files), read the diff, and
;;; raise the file's version when a row changed its answer.

;;; ---- the rules, read from the text ----

(defun plain-style (theme component states variant)
  "What COMPONENT-STYLE answers, worked out from the text of theme.md (\"The rules as text\")
with no logic program: the vectors' answers are from here."
  (let* ((active (adjoin :normal states))
         (live (remove-if (lambda (state)
                            (some (lambda (mask)
                                    (and (eq state (second mask)) (member (first mask) active)))
                                  (theme-masks theme)))
                          active))
         (candidates (remove-if-not (lambda (fact)
                                      (and (eq component (first fact))
                                           (member (second fact) (list variant :base))
                                           (member (third fact) live)))
                                    (theme-styles theme))))
    (flet ((winner (property)
             (let* ((facts (remove property candidates :key #'fourth :test-not #'eq))
                    (own (remove variant facts :key #'second :test-not #'eq)))
               (first (sort (copy-list (or own facts)) #'>
                            :key (lambda (fact)
                                   (position (third fact) (theme-states theme))))))))
      (loop for property in (remove-duplicates
                             (loop for fact in (theme-styles theme)
                                   when (eq component (first fact)) collect (fourth fact))
                             :from-end t)
            for fact = (winner property)
            when fact append (list property (fifth fact))))))

(defun subsets (list)
  (if list
      (let ((rest (subsets (rest list))))
        (append rest (mapcar (lambda (set) (cons (first list) set)) rest)))
      (list '())))

(defparameter *rules-theme*
  (make-theme
   :name :rules
   :tokens (loop for name in '(:t0 :t1 :t2 :t3 :t4 :t5 :t6 :t7) for n from 0
                 collect (make-theme-token name :number n))
   :states '(:normal :low :middle :high :top)
   ;; :TOP masks :HIGH, which masks :LOW: a masked masker still masks
   :masks '((:high :low) (:top :high))
   :styles '((:lamp :base :normal :background :t0)
             (:lamp :base :low :background :t1)
             (:lamp :base :middle :background :t2)
             (:lamp :base :high :background :t3)
             (:lamp :base :low :border :t4)
             (:lamp :base :top :outline :t5)
             (:lamp :bright :normal :background :t6)
             (:lamp :bright :low :background :t7)
             (:lamp :bright :high :glow :t1)
             (:shade :base :normal :background :t2)))
  "Small, and made so that a wrong reading of any one rule gives a wrong row.")

(defun variants-of (theme component)
  (remove-duplicates (loop for (name variant) in (theme-styles theme)
                           when (eq name component) collect variant)
                     :from-end t))

(defun states-of (theme component)
  "The states but :NORMAL that a fact of COMPONENT names."
  (remove-if-not (lambda (state)
                   (and (not (eq state :normal))
                        (find-if (lambda (fact)
                                   (and (eq component (first fact)) (eq state (third fact))))
                                 (theme-styles theme))))
                 (theme-states theme)))

(defun rules-cases ()
  "(COMPONENT VARIANT STATES): every subset of the states of *RULES-THEME*."
  (loop for component in '(:lamp :shade :no-such-component)
        append (loop for variant in '(:base :bright :no-such-variant)
                     append (loop for states in (subsets '(:low :middle :high :top))
                                  collect (list component variant states)))))

(defun default-cases ()
  "(COMPONENT VARIANT STATES) of the default theme: no state, each one that matters, and each
with :DISABLED."
  (loop for component in (theme-components *default-theme*)
        for states = (states-of *default-theme* component)
        append (loop for variant in (variants-of *default-theme* component)
                     append (loop for set in (append (list '())
                                                     (mapcar #'list states)
                                                     (loop for state in (remove :disabled states)
                                                           when (member :disabled states)
                                                             collect (list state :disabled)))
                                  collect (list component variant set)))))

;;; ---- as JSON ----

(defun json-name (name)
  "NAME, a keyword or NIL for none, as JSON."
  (if name (string-downcase name) :null))

(defun json-datum (datum)
  "A prop's value: a keyword is its name, a list an array."
  (cond ((member datum '(t nil)) datum)
        ((keywordp datum) (json-name datum))
        ((listp datum) (map 'vector #'json-datum datum))
        (t datum)))

(defun json-object (plist &optional (value #'json-datum))
  "PLIST as an object, its members in order; an empty one is {} and not null."
  (if plist
      (loop for (name datum) on plist by #'cddr
            collect (cons (json-name name) (funcall value datum)))
      (make-hash-table :test #'equal)))

(defun json-names (names)
  (map 'vector #'json-name names))

(defun file-text (format list rows &rest members)
  "A vector file: FORMAT and version 1, MEMBERS (an alist of name and JSON value), then ROWS in
the member LIST, one a line."
  (let ((stack-json:*json-backend* nil))
    (format nil "{\"format\":~A,\"version\":1,~%~:{\"~A\":~A,~%~}\"~A\":[~%~{~A~^,~%~}~%]}~%"
            (stack-json:encode format)
            (loop for (name . value) in members collect (list name (stack-json:encode value)))
            list
            (mapcar #'stack-json:encode rows))))

(defun style-rows (theme cases)
  (loop for (component variant states) in cases
        collect `(("theme" . ,(json-name (theme-name theme)))
                  ("component" . ,(json-name component))
                  ("variant" . ,(json-name variant))
                  ("states" . ,(json-names states))
                  ("style" . ,(json-object (plain-style theme component states variant))))))

(defun component-style-text ()
  (file-text "theme-component-style" "rows"
             (append (style-rows *rules-theme* (rules-cases))
                     (style-rows *default-theme* (default-cases)))
             (cons "rules" (theme-document *rules-theme*))))

(defun part-row (part)
  (destructuring-bind (name component &optional variant) part
    `(("part" . ,(json-name name))
      ("component" . ,(json-name component))
      ,@(if (consp variant)
            `(("variant-by" . (("prop" . ,(json-name (first variant)))
                               ("values" . ,(map 'vector
                                                 (lambda (row)
                                                   (vector (json-datum (first row))
                                                           (json-name (second row))))
                                                 (rest variant))))))
            `(("variant" . ,(json-name (or variant :base))))))))

(defun widgets-text ()
  (file-text "theme-widgets" "widgets"
             (loop for (kind . parts) in (theme-widgets)
                   collect `(("kind" . ,(json-name kind))
                             ("parts" . ,(map 'vector #'part-row parts))))))

(defun widget-theme-text ()
  (file-text "theme-widget-theme" "rows"
             (loop for (title kind props states part component variant theme-states) in *widget-cases*
                   collect `(("note" . ,title)
                             ("kind" . ,(json-name kind))
                             ("props" . ,(json-object props))
                             ("given" . ,(json-object states))
                             ("part" . ,(if (consp part) (json-datum part) (json-name part)))
                             ("component" . ,(json-name component))
                             ("variant" . ,(json-name variant))
                             ("states" . ,(json-names
                                           (remove-if-not (lambda (state) (member state theme-states))
                                                          (theme-states *default-theme*))))))))

(defparameter *generic-families*
  '("system-ui" "ui-sans-serif" "ui-serif" "ui-monospace" "sans-serif" "serif" "monospace")
  "Names that every platform has a font for.")

;;; (NOTE FAMILIES INSTALLED PLATFORM USE)
(defparameter *font-cases*
  '(("the first that is installed" ("Segoe UI" "Roboto") ("Roboto" "Segoe UI") "windows" "Segoe UI")
    ("the list's order, not the system's" ("Roboto" "Segoe UI") ("Segoe UI" "Roboto") "windows"
     "Roboto")
    ("one that is missing is passed over" ("Inter" "Roboto") ("Roboto") "linux" "Roboto")
    ("without case" ("segoe ui") ("Segoe UI") "windows" "Segoe UI")
    ("a generic name always exists" ("system-ui" "Segoe UI") ("Segoe UI") "windows" "system-ui")
    ("a generic name after one that is missing" ("Menlo" "monospace") ("Consolas") "windows"
     "monospace")
    ("an Apple name on another platform" ("-apple-system" "Roboto") ("Roboto") "linux" "Roboto")
    ("an Apple name on Apple's" ("-apple-system" "Roboto") ("Roboto") "apple" "-apple-system")
    ("none: the platform's UI font" ("Inter" "Fira Code") ("Segoe UI") "windows" nil)))

(defun fonts-text ()
  (file-text "theme-fonts" "rows"
             (loop for (note families installed platform use) in *font-cases*
                   collect `(("note" . ,note)
                             ("families" . ,(coerce families 'vector))
                             ("installed" . ,(coerce installed 'vector))
                             ("platform" . ,platform)
                             ("use" . ,(or use :null))))
             (cons "generic" (coerce *generic-families* 'vector))))

(defun default-theme-text ()
  (format nil "~A~%" (theme-json *default-theme*)))

(defparameter *vector-files*
  '(("component-style.json" . component-style-text)
    ("default-theme.json" . default-theme-text)
    ("fonts.json" . fonts-text)
    ("widget-theme.json" . widget-theme-text)
    ("widgets.json" . widgets-text)))

(defun write-vector-files ()
  "Write every file of vectors/ anew. For a maintainer, after a change that is meant."
  (loop for (name . text) in *vector-files*
        do (with-open-file (out (theme-vectors-pathname name)
                                :direction :output :if-exists :supersede
                                :external-format :utf-8)
             (write-string (funcall text) out))
        collect name))
