;;;; notifwarrior.lisp

(in-package #:notifwarrior)

;;; Configuration
(defvar *config* nil)

(defun load-config (&optional (file-path "config.json"))
  (with-open-file (config file-path :direction :input)
    (when config
      (cl-json:decode-json config))))


(defparameter *task-filters*
  '((:today . "status:pending -BLOCKED \\( prio:H or due.before:tomorrow or scheduled.before:tomorrow or +next or +ACTIVE \\)")))

(defun format-tags (tags)
  "Format task tags list as comma-separated string with emoji"
  (if (and tags (listp tags) (not (null tags)))
      (format nil "🏷️~{~a~^, ~}" tags)
      ""))

(defun format-project (project)
  "Format project with emoji"
  (if (and project (not (string= project "")))
      (format nil "📁 ~a" project)
      ""))

(defun format-date ()
  "Format current date for display"
  (multiple-value-bind (sec min hour date month year day-of-week dst-p tz)
      (get-decoded-time)
    (declare (ignore sec min hour dst-p tz))
    (let ((day-names #("Monday" "Tuesday" "Wednesday" "Thursday" "Friday" "Saturday" "Sunday"))
          (month-names #("" "January" "February" "March" "April" "May" "June"
                        "July" "August" "September" "October" "November" "December")))
      (format nil "~a, ~a ~d, ~d"
              (aref day-names day-of-week)
              (aref month-names month)
              date
              year))))

(defun format-task (task)
  "Formats a task into a notification readable line"
  (let* ((description (get-task-field task :description "No description"))
         (project (get-task-field task :project ""))
         (tags (get-task-field task :tags nil))
         (project-line (format-project project))
         (tags-line (format-tags tags))
         (task-line ""))
    (setq task-line
          (format nil "- ~a~a~a"
                  description
                  (if (not (string= project-line ""))
                    (format nil " ~a" project-line)
                    "")
                  (if (not (string= tags-line ""))
                    (format nil " (~a)" tags-line)
                    "")))))

(defun get-notification-body (tasks)
  "Format tasks as plain text with emojis"
  (if (null tasks)
      "🎉 No tasks for today! Good job, it time to relax."
      (let ( (task-count (length tasks))
            (task-lines
             (loop for task in tasks
                   collect
                   (format-task task))))
        (format nil "📅 Tasks for ~a~%~a~%~%📊 Total: ~d task~a~%~%~{~a~%~}"
                (format-date)
                (make-string 50 :initial-element #\=)
                task-count
                (if (= task-count 1) "" "s")
                task-lines))))

(defun main ()
  "Main function"
  (format t "🔍 Fetching today's tasks from TaskWarrior...~%")
  (let ((tasks (get-today-tasks)))
    (if tasks
        (format t "📋 Found ~d task~a~%"
                (length tasks)
                (if (= (length tasks) 1) "" "s"))
        (format t "📋 No tasks found~%"))
    (format t "📤 Sending notifications...~%")
    (format t "--- DEBUG:: Task Parsed ---~%")
    (format t "~a~%" (get-notification-body tasks))
    (format t "--- DEBUG:: End ---~%")
    (format t "✨ Done!~%")))

