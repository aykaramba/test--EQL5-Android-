(in-package :cl-user)

(defpackage :editor
  (:use :cl :eql :qml)
  (:export
   #:*file*
   #:*plain-text-search*
   #:append-output
   #:change-font
   #:close-all-parens
   #:eval*
   #:ensure-focus
   #:find-text
   #:reload-qml
   #:save-changes
   #:start))

