;; nix-build.lisp

(load (sb-ext:posix-getenv "ASDF"))
(push (truename ".") asdf:*central-registry*)
(asdf:load-system "notifwarrior")

(save-lisp-and-die "notifwarrior"
                   :executable t :toplevel
                 ; :compression 9
                   #'notifwarrior::main)
