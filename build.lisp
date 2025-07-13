;; build.lisp

(ql:quickload :notifwarrior)

(save-lisp-and-die "notifwarrior"
                   :executable t :toplevel
                 ; :compression 9
                   #'notifwarrior::main)
