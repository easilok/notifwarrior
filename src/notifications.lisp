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
  (let ((task-count (length tasks)))
    (format nil "Daily Tasks - ~a (~d ~a)"
                (format-current-date)
            task-count
            (if (= task-count 1) "task" "tasks"))))

(defun get-notification-body (tasks config)
  "Format tasks as plain text with emojis"
    (if (null tasks)
      "🎉 No tasks for today! Good job, it time to relax."
      (let ((task-count (length tasks))
            (task-lines (mapcar (lambda (task) 
                                  (format-task task config))
                                tasks)))
        (format nil "📅 Tasks for ~a~%~a~%~%📊 Total: ~d ~a~%~%~{~a~%~}"
                (format-current-date)
                (make-string 30 :initial-element #\=)
                task-count
                (if (= task-count 1) "task" "tasks")
                task-lines))))

(defun send-notifications (tasks config)
  "Send notifications via enabled channels"
  (let ((email-config (get-config-value '(:email) config))
        (ntfy-config (get-config-value '(:ntfy) config)))
    (if (get-config-value '(:enabled) email-config)
      (send-email (get-notification-title tasks email-config)
                  (get-notification-body tasks email-config)
                  email-config))
    (if (get-config-value '(:enabled) ntfy-config)
      (send-ntfy (get-notification-title tasks ntfy-config)
                 (get-notification-body tasks ntfy-config)
                 ntfy-config))))

