(in-package #:theme-protocol)

(defun theme-widgets ()
  (error "not implemented"))

(defun widget-theme (kind props states &optional (part :self))
  (declare (ignore kind props states part))
  (error "not implemented"))
