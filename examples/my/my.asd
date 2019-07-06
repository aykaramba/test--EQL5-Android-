;;; see also 'dependencies.lisp'

(defsystem :my
  :serial t
  ;; just here as an example for integrating Quicklisp libraries
  :depends-on (:iterate)
  :components ((:file "lisp/qml-lisp")
               (:file "package")
               (:file "lisp/ini")
               (:file "lisp/eval")
               (:file "lisp/dialogs")
               (:file "lisp/thread-safe")
               (:file "lisp/my-ini")
               (:file "lisp/my")))
