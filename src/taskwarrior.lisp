;;;; taskwarrior.lisp

(in-package #:notifwarrior)

(defun taskwarrior-get-tasks (filter)
  "Get tasks, from taskwarrior, matching the provided filter in json"
  (let ((cmd (format nil "task ~a export" filter)))
    (handler-case
        (let ((output (string-trim '(#\Space #\Tab #\Newline)
                                  (run-shell-program cmd :output :string))))
                                  ; (uiop:run-program cmd :output :string))))
          (if (string= output "")
              '()
              (cl-json:decode-json-from-string output)))
      (error (c)
        (format t "❌ Error running taskwarrior: ~a~%" c)
        '()))))

(defun taskwarrior-get-task-field (task field default)
  "Get a field from a task, returning default if not found"
  (let ((value (cdr (assoc field task))))
    (if value value default)))
