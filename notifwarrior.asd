;;;; notifwarrior.asd

(asdf:defsystem #:notifwarrior
  :description "Notifier application for taskwarrior"
  :author "Luís Pereira"
  :license  "WTFPL"
  :version "0.0.1"
  :serial t
  ; replace drakma + babel with dexador?
  :depends-on (#:cl-json #:uiop #:drakma #:babel #:cl-smtp #:vom)
  :pathname "src"
  :components ((:file "package")
               (:file "utils")
               (:file "config-utils")
               (:file "actions")
               (:file "taskwarrior")
               (:file "notifications")
               (:file "notifwarrior")))
