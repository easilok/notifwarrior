;;;; notifwarrior.lisp

(in-package #:notifwarrior)

;;; Configuration
(defvar *config* nil)

(defparameter *task-reports*
  '((:today . ((:filter . "status:pending -BLOCKED \\( prio:H or due.before:tomorrow or scheduled.before:tomorrow or +next or +ACTIVE \\)")
               (:title . "Daily tasks")
               (:header . "Here's what you should aim to complete today.")
               (:empty . "You're free of tasks for today 🎉. Do something fun 😎!")))
    (:progress . ((:filter . "end.after:yesterday +completed")
                  (:title . "Completed tasks")
                  (:header . "Here's what you were able to completed. Great Job!")
                  (:empty . "You had no work completed 😢. Let's go change this 💪!")))))

(defun get-task-report-field (report-name &optional field)
  (let ((report (cdr (assoc report-name *task-reports*))))
    (if (and report field) 
      (cdr (assoc field report))
      report)))


(defun main (&optional args)
  "Application entrypoint. Parses today tasks and notify configured channels with pretty list."
  ;; Get command line arguments if not provided
  (vom:config t :debug)
  (unless args (setf args (uiop:command-line-arguments)))

  (setf *config* (load-config-file (get-cli-option
                                     args
                                     "--config"
                                     :default (resolve-config-file))))

  (let* ((report-selection (get-cli-option args "--report" :default "today"))
         (filter (get-task-report-field (string->keyword report-selection) :filter)))
    (if filter
        (let ((tasks (taskwarrior-get-tasks filter)))
            (vom:info (format nil "Sending notifications for ~a tasks...~%"
                              (if tasks (length tasks) 0)))
            (send-notifications tasks 
                                (get-task-report-field (string->keyword report-selection))
                                *config*))
        (vom:error (format nil "Invalid report type: '~a'~%" report-selection)))))
