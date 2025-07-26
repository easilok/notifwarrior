;;;; config-utils.lisp

(in-package #:notifwarrior)

(defparameter *config-filepaths*
  '("config.json" "/config/config.json"))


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

(defun get-cli-option (args option &key default)
  "Gets the provided 'option' value out of 'args' if exists"
  (let ((value default)
        (args (or args '())))
    (when (> (length args) 0)
      ;; loops over every pair of args extracting the matching option value
      (loop for i from 0 below (length args) by 2
            do (when (and
                (string= (nth i args) option)
                (< (+ i 1) (length args)))
          (setf value (nth (+ i 1) args)))))
    value))

(defun resolve-config-file ()
  "Resolves the path for a configuration file from known locations"
  (loop for c in *config-filepaths*
        do (when (uiop:file-exists-p c)
             (return c))))

(defun resolve-smtp-protocol (protocol)
  "Converts the SMTP protocol from a configuration file into a valid keyword for cl-smtp"
  (let ((protocol (string-upcase protocol)))
    (if (position protocol '("TLS" "STARTTLS") :test #'string=)
      (intern protocol :keyword)
      (error "Invalid SMTP protocol provided"))))
