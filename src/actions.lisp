;;;; actions.lisp

(in-package #:notifwarrior)

(defun http-get (url &key (parameters '()))
  "Drakma wrapper for http requests.
  Receives url and optional list of parameters and return a JSON response if request is successful."
  (multiple-value-bind (stream code)
    (drakma:http-request url :want-stream t :parameters parameters)
    (if (>= code 400)
      nil
      (cl-json:decode-json stream))))

(defun http-post-text (url &key (content "") (headers '()))
  "Drakma wrapper for http POST requests with text body.
  Receives url and optional body content and return a JSON response if request is successful."
  (let ((body (babel:string-to-octets content :encoding :utf-8)))
    (multiple-value-bind (stream code)
      (drakma:http-request url :method :post
                           :additional-headers headers
                           :want-stream t :content-type "text/plain; charset=utf-8"
                           :content body)
      (if (>= code 400)
        nil
        (cl-json:decode-json stream)))))

(defun send-email (subject body config)
  "Send an Email notification.
    - `subject` will be used as the email subject
    - `body` is the email content
    - `config` holds the SMTP server auth details, recipient and from emails."
  (let* ((host (get-config-value '(:host) config))
        (sender (get-config-value '(:sender) config))
        (recipient (get-config-value '(:recipient) config))
        (protocol (resolve-smtp-protocol (get-config-value '(:protocol) config)))
        (port (get-config-value '(:port) config))
        (auth `(,(get-config-value '(:username) config)
                ,(get-config-value '(:password) config))))
    (handler-case
        (progn
          (cl-smtp:send-email host sender recipient subject body
                      :ssl protocol :port port
                      :authentication auth)
          (format t "📧 Email sent successfully~%")
          t)
      (error (c)
        (format t "❌ Error sending email: ~a~%" c)
        nil))))

(defun send-ntfy (title body config)
  "Send a NTFY notification.
    - `title` will be used as the special NTFY title header
    - `body` is the notification content
    - `config` holds the server, topic and NTFY tags to use."
  (let* ((ntfy-url (format nil "~a/~a"
                           (get-config-value '(:server) config)
                           (get-config-value '(:topic) config)))
        (notification-tags (get-config-value '(:tags) config))
        (headers `((:title . ,title)
                   (:tags . ,(format nil "~{~a~^,~}" notification-tags)))))
    (handler-case
        (progn
          (http-post-text ntfy-url
                          :content (format nil "~a" body)
                          :headers headers)
          (format t "🔔 NTFY notification sent successfully~%")
          t)
      (error (c)
        (format t "❌ Error sending NTFY notification: ~a~%" c)
        nil))))

(defun run-shell-program (program &key (output nil))
  "Executes a shell external program with the provided arguments.
    Program can either be a string or a list of strings including arguments

    Output can be configured to:
    - `nil` (ignored)
    - <pathname> (redirect to a file overriding it)
    - :STRING (capture and return as string)"
    (let* ((program (if (stringp program)
                      (uiop:split-string program)
                      program))
           (cmd (car program))
           (arguments (cdr program)))
      (cond
        ;; Output to stdout
        ((null output)
         (sb-ext:run-program cmd arguments
                         :search t :output t :wait t))
        ;; Output to file
        ((pathnamep output)
         (sb-ext:run-program cmd arguments
                             :search t
                             :output output
                             :if-output-exists :supersede
                             :wait t))
        ;; Output to string
        ((eq output :string)
         (with-output-to-string (stream)
           (sb-ext:run-program cmd arguments
                               :search t :output stream :wait t)))
        (t
          (error "Unsupported :output option ~A" output)))))


