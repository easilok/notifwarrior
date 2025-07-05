;;;; config-utils.lisp

(in-package #:notifwarrior)

(defun load-config-file (&optional (file-path "config.json"))
  (with-open-file (config file-path :direction :input)
    (when config
      (cl-json:decode-json config))))

(defun get-config-value (keys config)
  "Get configuration value encoded into keys sequence"
  (let* ((key (car keys))
        (value (cdr (assoc key config))))
    (if (null (cdr keys))
      value
      (get-config-value (cdr keys) value))))


