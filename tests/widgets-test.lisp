(in-package #:theme-protocol/tests)

;;; From a widget to the theme. Contract: cl-stack docs/capabilities/theme.md, "The widget
;;; table". The kinds are the node classes of ui-protocol 0.29.0; that every class has a row is
;;; tested in ui-backend-rendered, which knows the classes.

(deftest the-widget-table
  (let ((table (theme-widgets)))
    (ok (= 52 (length table)))
    (ok (= (length table) (length (remove-duplicates table :key #'first))) "one row a kind")
    (loop for (kind . parts) in table
          do (ok (eq :self (first (first parts))) (format nil "~(~A~) starts with itself" kind))
             (ok (= (length parts) (length (remove-duplicates parts :key #'first))))
             (loop for (part component) in parts
                   do (ok (or (null component)
                              (member component (theme-components *default-theme*)))
                          (format nil "~(~A ~A~): a component of the theme" kind part))))
    (testing "a caller's copy is its own"
      (setf (second (second (second table))) :broken)
      (ok (not (equal table (theme-widgets)))))))

(deftest the-variants-of-the-widget-table
  ;; a variant that no fact names would be a silent misspelling
  (let ((facts (theme-styles *default-theme*)))
    (loop for (kind . parts) in (theme-widgets)
          do (loop for (part component variant) in parts
                   do (dolist (name (if (consp variant)
                                        (mapcar #'second (rest variant))
                                        (and variant (list variant))))
                        (ok (find-if (lambda (fact)
                                       (and (eq component (first fact)) (eq name (second fact))))
                                     facts)
                            (format nil "~(~A ~A: ~A ~A~)" kind part component name)))))))

;;; One list for the test and for vectors/widget-theme.json:
;;; (TITLE KIND PROPS STATES PART COMPONENT VARIANT THEME-STATES).
(defparameter *widget-cases*
  '(("button" :button (:label "Go") () :self :button :base ())
    ("hovered" :button (:label "Go") (:hover t) :self :button :base (:hover))
    ("held" :button (:label "Go") (:hover t :pressed t) :self :button :base (:hover :pressed))
    ("focused by key" :button (:label "Go") (:focused t) :self :button :base (:focused))
    ("disabled by an ancestor" :button (:label "Go") (:disabled t :hover t) :self
     :button :base (:disabled :hover))
    ("disabled itself" :button (:label "Go" :enabled nil) () :self :button :base (:disabled))
    ("busy is no state of the theme" :button (:label "Go") (:busy t) :self :button :base ())
    ("in a toolbar" :button (:label "Go") (:toolbar t) :self :toolbar-button :base ())
    ("the button Enter presses" :button (:label "Go") (:primary t) :self :button :primary ())
    ("submit button" :submit-button (:label "Go") () :self :button :primary ())
    ("badge" :badge (:text "x" :status :warn) () :self :badge :warn ())
    ("neutral badge" :badge (:text "x" :status :neutral) () :self :badge :base ())
    ("heading" :heading (:text "x" :level 3) () :self :heading :h3 ())
    ("checked box" :checkbox (:checked t) () :box :checkbox :base (:selected))
    ("mixed box" :checkbox (:checked :mixed) () :box :checkbox :base (:selected))
    ("its label is not selected" :checkbox (:checked t) () :label :label :check ())
    ("box that is off" :switch (:checked nil) () :box :checkbox :base ())
    ("chosen radio" :radio-group () (:selected (:box 1)) (:box 1) :radio :base (:selected))
    ("the other one" :radio-group () (:selected (:box 1)) (:box 0) :radio :base ())
    ("the label of the chosen one" :radio-group () (:selected (:box 1)) (:option 1)
     :label :check ())
    ("a box is as hovered as its option" :radio-group () (:hover (:option 1)) (:box 1)
     :radio :base (:hover))
    ("invalid field" :text-input (:error "Bad") (:focused t) :control :field :base
     (:focused :invalid))
    ("a field's text is as focused as its control" :text-input () (:focused t) :text
     :field :base (:focused))
    ("its hint" :text-input (:error "Bad") () :hint :hint :error ())
    ("a description" :text-input (:description "Why") () :hint :hint :base ())
    ("read-only field" :text-input (:read-only t) () :control :field :base (:read-only))
    ("textarea" :textarea () () :control :field :multi-line ())
    ("select" :select-input () () :control :field :select ())
    ("active tab" :tabs () (:selected (:tab 1)) (:tab 1) :tab :base (:selected))
    ("hovered tab" :tabs () (:hover (:tab 0) :selected (:tab 1)) (:tab 0) :tab :base (:hover))
    ("selected row" :table () (:selected (:row 1)) (:row 1) :table-row :base (:selected))
    ("a row of a hovered table is not hovered" :table () (:hover t) (:row 1) :table-row :base ())
    ("a row that is off" :listbox (:off-rows (2)) (:hover (:row 2)) (:row 2) :table-row :base
     (:disabled :hover))
    ("sorted header" :table () (:selected (:header 0)) (:header 0) :table-header :base (:selected))
    ("resizable divider" :split (:on-change "resize") () :divider :divider :resizable ())
    ("fixed divider" :split () () :divider :divider :base ())
    ("error alert" :alert (:kind :error) () :self :alert :error ())
    ("first alert button" :alert () () (:button 0) :button :primary ())
    ("second alert button" :alert () () (:button 1) :button :base ())
    ("scroll bar" :scroll () () :scroll-thumb nil :base ())
    ("a kind with no row" :no-such-kind () () :self nil :base ())))

(deftest-parametrize a-widget-is-mapped-to-the-theme
    ((title kind props states part component variant theme-states) :rows *widget-cases*)
  (testing title
    (multiple-value-bind (its-component its-variant its-states)
        (widget-theme kind props states part)
      (ok (eq its-component component))
      (ok (eq its-variant variant))
      (ok (null (set-exclusive-or its-states theme-states)) (princ-to-string its-states)))))

(deftest the-states-of-a-widget-are-the-themes
  ;; what WIDGET-THEME answers is what COMPONENT-STYLE takes
  (loop for (title kind props states part) in *widget-cases*
        do (multiple-value-bind (component variant theme-states)
               (widget-theme kind props states part)
             (ok (listp (component-style *default-theme* component
                                         :variant variant :states theme-states))
                 title))))
