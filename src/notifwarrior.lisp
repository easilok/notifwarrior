;;;; notifwarrior.lisp

(in-package #:notifwarrior)

;;; Configuration
(defvar *config* nil)

(defparameter *task-filters*
  '((:today . "status:pending -BLOCKED \\( prio:H or due.before:tomorrow or scheduled.before:tomorrow or +next or +ACTIVE \\)")
    (:progress . "end.after:yesterday completed")))

(defun get-task-filter (filter-name)
  (cdr (assoc filter-name *task-filters*)))

(defun main (&optional args)
  "Application entrypoint. Parses today tasks and notify configured channels with pretty list."
  ;; Get command line arguments if not provided
  (vom:config t :debug)
  (unless args (setf args (uiop:command-line-arguments)))

  (setf *config* (load-config-file (get-cli-option
                                     args
                                     "--config"
                                     :default (resolve-config-file))))

  (let* ((report (get-cli-option args "--report" :default "today"))
         (filter (get-task-filter (string->keyword report))))
    (if filter
        (let ((tasks (taskwarrior-get-tasks filter)))
            (format t "🔍 Fetching '~a' tasks from TaskWarrior...~%" report)
            (vom:info (format nil "Sending notifications for ~a tasks...~%"
                              (if tasks (length tasks) 0)))
            (send-notifications tasks *config*))
        (vom:error (format nil "Invalid report type: '~a'~%" report)))))
