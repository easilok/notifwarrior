;;;; notifwarrior.lisp

(in-package #:notifwarrior)

;;; Configuration
(defvar *config* nil)

(defparameter *task-filters*
  '((:today . "status:pending -BLOCKED \\( prio:H or due.before:tomorrow or scheduled.before:tomorrow or +next or +ACTIVE \\)")))

(defun get-task-filter (filter-name)
  (cdr (assoc filter-name *task-filters*)))

(defun main ()
  "Application entrypoint. Parses today tasks and notify configured channels with pretty list."
  (setf *config* (load-config-file "config.json"))

  (format t "🔍 Fetching today's tasks from TaskWarrior...~%")
  (let ((tasks (taskwarrior-get-tasks (get-task-filter :today))))
    (if tasks
        (format t "📋 Found ~d task~a~%"
                (length tasks)
                (if (= (length tasks) 1) "" "s"))
        (format t "📋 No tasks found~%"))

    (format t "📤 Sending notifications...~%")
    (send-notifications tasks *config*)
    ; (format t "--- DEBUG:: Task Parsed ---~%")
    ; (format t "~a~%" (get-notification-body tasks *config*))
    ; (format t "--- DEBUG:: End ---~%")
    (format t "✨ Done!~%")))
