;;;; notifwarrior.asd

(asdf:defsystem #:notifwarrior
  :description "Notifier application for taskwarrior"
  :author "Luís Pereira"
  :license  "WTFPL"
  :version "0.0.1"
  :serial t
  :depends-on (#:cl-json #:uiop)
  :pathname "src"
  :components ((:file "package")
               (:file "config-utils")
               (:file "taskwarrior")
               (:file "notifwarrior")))
