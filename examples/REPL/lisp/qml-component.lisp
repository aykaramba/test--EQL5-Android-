;;; dynamically load/create QML item from file, add it as parent
;;; of the root item, and show it on top of all other items

(in-package :eql)

(defvar *qml-component* nil)
(defvar *qml-instance*  nil)

(defun new-component (file)
  (qnew "QQmlComponent(QQmlEngine*,QUrl)"
        (|engine| qml:*quick-view*)
        (|fromLocalFile.QUrl| file)))

(defun component-instance (component)
  (qt-object-? (|create| component)))

(defun qml-item-from-file (file &optional (name "my"))
  (qdel *qml-instance*)  ; delete old one, may have changed
  (qdel *qml-component*) ; see above
  (setf *qml-component* (new-component file))
  (let ((item (component-instance *qml-component*)))
    (|setObjectName| item name)
    (|setParent| item (qml:root-item))
    (|setParentItem| item (qml:root-item))
    (qml:q> |z| item 100) ; stay on top
    (setf *qml-instance* item)))

(export 'qml-item-from-file)

