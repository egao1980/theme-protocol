(in-package #:theme-protocol)

;;; From a widget to the theme: which component, variant and states a part has. The kinds and
;;; props are ui-protocol's, as keywords; this system does not depend on it.
;;; Contract: cl-stack docs/capabilities/theme.md, "The widget table".
;;;
;;; A row is (KIND (PART COMPONENT [VARIANT])...).
;;;   VARIANT  a variant of the component (default :base), or (PROP (VALUE VARIANT)...):
;;;            chosen by the prop's value, :base when no row fits
;;; A part with a COMPONENT of NIL has no component of its own in the theme.

(defparameter *theme-widgets*
  '((:window (:self :page) (:track nil) (:scroll-thumb nil))
    (:text (:self :text))
    (:heading (:self :heading (:level (1 :h1) (2 :h2) (3 :h3) (4 :h4))))
    (:button (:self :button))
    (:submit-button (:self :button :primary))
    (:link (:self :link))
    (:checkbox (:self :label :check) (:box :checkbox) (:label :label :check) (:hint :hint))
    (:switch (:self :label :check) (:box :checkbox) (:label :label :check) (:hint :hint))
    (:radio-group (:self :fieldset) (:legend :legend) (:option :label :check) (:box :radio)
                  (:hint :hint))
    (:slider (:self :slider) (:label :label) (:control :slider) (:thumb :slider) (:hint :hint))
    (:progress (:self :progress) (:label :label) (:control :progress))
    (:text-input (:self :field) (:label :label) (:control :field) (:text :field) (:hint :hint))
    (:textarea (:self :field :multi-line) (:label :label) (:control :field :multi-line)
               (:text :field :multi-line) (:hint :hint) (:track nil) (:scroll-thumb nil))
    (:number-input (:self :field) (:label :label) (:control :field) (:text :field)
                   (:up :field :select) (:down :field :select) (:hint :hint))
    (:date-input (:self :field) (:label :label) (:control :field) (:text :field)
                 (:up :field :select) (:down :field :select) (:hint :hint))
    (:select-input (:self :field :select) (:label :label) (:control :field :select)
                   (:text :field :select) (:arrow :field :select) (:list :menu) (:option :menu-item)
                   (:hint :hint))
    (:combobox (:self :field :select) (:label :label) (:control :field :select)
               (:text :field :select) (:arrow :field :select) (:list :menu) (:option :menu-item)
               (:hint :hint))
    (:option (:self :tree-item))
    (:listbox (:self :table) (:label :label) (:row :table-row) (:track nil) (:scroll-thumb nil))
    (:tree (:self :tree) (:label :label) (:row :tree-item) (:toggle :tree-item) (:track nil)
           (:scroll-thumb nil))
    (:tree-item (:self :tree-item))
    (:table (:self :table) (:caption :table-caption) (:header :table-header) (:row :table-row)
            (:cell :table-cell) (:pager :pager) (:previous :button) (:next :button) (:track nil)
            (:scroll-thumb nil))
    (:stack (:self nil))
    (:collection (:self nil))
    (:grid (:self nil))
    (:form (:self nil))
    (:card (:self :card) (:title :heading :h3) (:footer :card-footer))
    (:fieldset (:self :fieldset) (:legend :legend))
    (:details (:self :details) (:summary :summary))
    (:tabs (:self :tab-strip) (:tab :tab) (:pane :tab-panel))
    (:scroll (:self nil) (:label :label) (:track nil) (:scroll-thumb nil))
    (:split (:self :split) (:first :pane) (:divider :divider) (:second :pane))
    (:toolbar (:self :toolbar))
    (:status-bar (:self :status))
    (:item-list (:self :text) (:marker :text))
    (:kv-list (:self :pair-list) (:key :pair-key) (:value :text))
    (:badge (:self :badge (:status (:info :info) (:ok :ok) (:warn :warn) (:error :error))))
    (:separator (:self :separator))
    (:code-block (:self :code :block) (:track nil) (:scroll-thumb nil))
    (:image (:self nil))
    (:icon (:self :icon))
    (:chart (:self nil) (:caption :figure-caption))
    (:menu-bar (:self :menu-bar))
    (:menu (:self :menu) (:title :menu-item))
    (:menu-item (:self :menu-item) (:shortcut :text :muted))
    (:menu-separator (:self :separator :menu))
    (:popover (:self :menu))
    (:dialog (:self :dialog) (:title :heading :h2) (:track nil) (:scroll-thumb nil))
    (:alert (:self :alert (:kind (:error :error) (:warning :warning))) (:title :heading :h2)
            (:message :text :muted) (:button :button))
    (:file-chooser (:self :dialog) (:title :heading :h2) (:control :field) (:text :field)
                   (:choose :button :primary) (:cancel :button))
    (:drawing-view (:self nil))
    (:tray (:self nil))))

(defun theme-widgets ()
  "A fresh copy of the table: a row (KIND (PART COMPONENT [VARIANT])...) per node class of
ui-protocol. VARIANT may be (PROP (VALUE VARIANT)...)."
  (copy-tree *theme-widgets*))

(defun %part-group (part)
  "The part that carries the states of PART: a field's text is as focused as its control."
  (case part
    ((:text :arrow :up :down) :control)
    (:box :option)
    (t part)))

(defun %state-on-part-p (state part index)
  "True when STATE, T or (PART INDEX), is about the part PART INDEX. T is the whole node:
each part that is not one of a row."
  (cond ((null state) nil)
        ((eq state t) (null index))
        (t (and (eq (%part-group (first state)) (%part-group part))
                (eql (second state) index)))))

(defun %disabled-p (props states part index)
  "True when the node or something above it is not enabled, or its row at INDEX is not."
  (or (getf states :disabled)
      (not (getf props :enabled t))
      (and (member part '(:row :option :toggle)) (member index (getf props :off-rows)))))

(defun %selected-p (kind props state part index)
  "True when the caller's :SELECTED, STATE, is this very part, or it is the box of something
checked. The label beside a chosen box is not selected: no %PART-GROUP here."
  (or (if (consp state)
          (and (eq (first state) part) (eql (second state) index))
          (and state (null index)))
      (and (eq part :box) (member kind '(:checkbox :switch)) (getf props :checked))))

(defun %widget-variant (kind props states part index variant)
  "The variant of the part; VARIANT is what its row in the table says."
  (cond ((consp variant)
         (destructuring-bind (prop . rows) variant
           (or (second (assoc (getf props prop) rows)) :base)))
        ((and (eq part :hint) (getf props :error)) :error)
        ((and (eq part :divider) (getf props :on-change)) :resizable)
        ((and (eq kind :button) (getf states :primary)) :primary)
        ((and (eq kind :alert) (eq part :button) (eql index 0)) :primary)
        (t (or variant :base))))

(defun widget-theme (kind props states &optional (part :self))
  "The theme's component, its variant (:BASE for none) and the theme's states of PART, a name
or (NAME INDEX), of a widget: three values, for COMPONENT-STYLE. The component is NIL when the
theme says nothing of the part.

STATES is a plist of what the caller knows and PROPS do not say: :HOVER, :PRESSED, :FOCUSED
and :SELECTED (a row, tab, radio button or sorted header), each T for the whole node or
(PART INDEX); :DISABLED when something above the node is; :TOOLBAR for a child of a toolbar;
:PRIMARY for the button that Enter presses. Others are ignored."
  (destructuring-bind (part &optional index) (if (consp part) part (list part))
    (destructuring-bind (&optional component variant)
        (rest (assoc part (rest (assoc kind *theme-widgets*))))
      (let ((component (if (and (eq component :button) (getf states :toolbar))
                           :toolbar-button
                           component))
            (entry-p (member component '(:field :checkbox :radio :slider))))
        (flet ((on-part-p (state)
                 (%state-on-part-p (getf states state) part index)))
          (values component
                  (%widget-variant kind props states part index variant)
                  (append
                   (when (%disabled-p props states part index) '(:disabled))
                   (when (on-part-p :hover) '(:hover))
                   (when (on-part-p :pressed) '(:pressed))
                   (when (on-part-p :focused) '(:focused))
                   (when (%selected-p kind props (getf states :selected) part index) '(:selected))
                   (when (and entry-p (getf props :error)) '(:invalid))
                   (when (and entry-p (getf props :read-only)) '(:read-only)))))))))
