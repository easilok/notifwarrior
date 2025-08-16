;;;; config-utils.lisp

(in-package #:notifwarrior)

(defun string->keyword (str)
  "Converts a string to it's keyword equivalent"
  (intern (string-upcase str) :keyword))
