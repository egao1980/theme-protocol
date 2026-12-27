(in-package #:theme-protocol)

;;; CANVAS-ERROR is the root of canvas-protocol's conditions too, which imports it: a handler
;;; for it catches a theme's error as it always did.

(define-condition canvas-error (error)
  ((message :initarg :message :initform nil :reader canvas-error-message))
  (:report (lambda (c s)
             (format s "Canvas error~@[: ~A~]" (canvas-error-message c)))))

(define-condition canvas-theme-error (canvas-error) ()
  (:documentation "A theme that does not hold together, a colour text that is not #rrggbb, a
state the theme lacks, or a document PARSE-THEME-JSON cannot read as a theme."))

(define-condition canvas-unknown-token (canvas-theme-error)
  ((name :initarg :name :initform nil :reader canvas-unknown-token-name
         :documentation "The name that was asked for."))
  (:documentation "THEME-VALUE / THEME-CSS-VALUE of a name the theme has no token for.
Restart USE-VALUE: its value is returned as the function's own result.")
  (:report (lambda (c s)
             (format s "Canvas error: the theme has no token ~S~@[: ~A~]"
                     (canvas-unknown-token-name c) (canvas-error-message c)))))

(defun %theme-error (control &rest args)
  (error 'canvas-theme-error :message (let ((*print-pretty* nil))
                                        (apply #'format nil control args))))
