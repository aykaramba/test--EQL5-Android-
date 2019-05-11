(in-package :editor)

(defparameter *code-font* (qnew "QFont(QString,int)"
                                #+darwin  "Monaco"      #+darwin  12
                                #+linux   "Monospace"   #+linux   15
                                #+windows "Courier New" #+windows 10))

(dolist (item (list *qml-edit* *qml-command* *qml-output*))
  (qml-set item "font" *code-font*))
