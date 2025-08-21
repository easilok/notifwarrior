;;;; notifications.lisp

(in-package #:notifwarrior)

(defun format-tags (tags)
  "Format task tags list as comma-separated string with emoji"
  (if (and tags (listp tags) (not (null tags)))
      (format nil "🏷️ ~{~a~^, ~}" tags)
      ""))

(defun format-project (project)
  "Format project with emoji"
  (if (and project (not (string= project "")))
      (format nil "📁 ~a" project)
      ""))

(defun format-current-date ()
  "Format current date for display"
  (multiple-value-bind (sec min hour day month year day-of-week dst-p tz)
    (get-decoded-time)
    (let ((day-names #("Monday" "Tuesday" "Wednesday" "Thursday" "Friday" "Saturday" "Sunday"))
          (month-names #("January" "February" "March" "April" "May" "June"
                         "July" "August" "September" "October" "November" "December")))
      (format nil "~a, ~a ~d, ~d"
              (aref day-names day-of-week)
              (aref month-names (- month 1))
              day
              year))))

(defun format-task (task config)
  "Formats a task into a notification readable line"
  (let* ((enable-tags (get-config-value '(:enable-tags) config))
         (description (taskwarrior-get-task-field task :description "No description"))
         (project (taskwarrior-get-task-field task :project ""))
         (tags (taskwarrior-get-task-field task :tags nil))
         (project-line (format-project project))
         (tags-line (format-tags tags))
         (task-line ""))
    (setq task-line
          (format nil "- ~a~a~a"
                  description
                  (if (not (string= project-line ""))
                    (format nil " ~a" project-line)
                    "")
                  (if (and enable-tags
                           (not (string= tags-line "")))
                    (format nil " (~a)" tags-line)
                    "")))))

(defun get-notification-title (tasks config)
  (let ((task-count (length tasks))
        (title (or (get-config-value '(:report :title) config)
                   "Daily Tasks")))
    (format nil "~a - ~a (~d ~a)"
                title
                (format-current-date)
                task-count
                (if (= task-count 1) "task" "tasks"))))

(defun get-notification-body (tasks config)
  "Format tasks as plain text with emojis"
  (if (null tasks)
    (format nil "~a~%~%~a~%"
            (make-string 30 :initial-element #\=)
            (or (get-config-value '(:report :empty) config)
                "You have no tasks!"))
    (let ((header (or (get-config-value '(:report :header) config) ""))
          (task-count (length tasks))
          (task-lines (mapcar (lambda (task) 
                                (format-task task config))
                              tasks)))
      (format nil "~a~%~%~a~%~%📅 Total: ~d ~a~%~%~{~a~%~}"
              (make-string 30 :initial-element #\=)
              header
              task-count
              (if (= task-count 1) "task" "tasks")
              task-lines))))

(defun send-notifications (tasks report config)
  "Send notifications via enabled channels"
  (let ((email-config (append (get-config-value '(:email) config)
                              `((:report . ,report))))
        (ntfy-config (append (get-config-value '(:ntfy) config)
                             `((:report . ,report)))))
    (if (get-config-value '(:enabled) email-config)
      (send-email (get-notification-title tasks email-config)
                  (get-notification-body tasks email-config)
                  email-config))
    (if (get-config-value '(:enabled) ntfy-config)
      (send-ntfy (get-notification-title tasks ntfy-config)
                 (get-notification-body tasks ntfy-config)
                 ntfy-config))))

