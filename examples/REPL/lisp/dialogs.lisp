(defpackage :dialogs
  (:use :cl :eql :qml)
  (:export
   #:query-dialog
   #:debug-dialog
   #:get-file-name
   #:exited
   #:push-dialog
   #:pop-dialog
   #:*file-name*))

(in-package :dialogs)

(defvar *file-name* nil)
(defvar *callback*  nil)

(defvar *qml-main*         "main")         ; StackView
(defvar *qml-query-text*   "query_text")
(defvar *qml-query-input*  "query_input")
(defvar *qml-debug-model*  "debug_model")
(defvar *qml-debug-input*  "debug_input")
(defvar *qml-debug-text*   "debug_text")
(defvar *qml-folder-model* "folder_model")
(defvar *qml-file-browser* "file_browser")
(defvar *qml-path*         "path")

;; '(js *qml-main* ...)': see JS functions in '../qml/repl.qml'

(defun push-dialog (name)
  (js *qml-main* "push~ADialog()" (string-capitalize name)))

(defun pop-dialog ()
  "Pops the currently shown dialog, returning T if there was a dialog to pop."
  (prog1
      (> (q< |depth| *qml-main*) 1)
    (js *qml-main* "popDialog()")
    (exited)))

(defun wait-while-transition ()
  ;; needed for evtl. recursive calls
  (x:while (q< |busy| *qml-main*)
    (qsleep 0.1)))

(defun query-dialog (query)
  (unless (x:empty-string query)
    (q> |text| *qml-query-text* (string-trim '(#\Newline) query)))
  (q! |clear| *qml-query-input*)
  (wait-while-transition)
  (push-dialog :query)
  (q! |forceActiveFocus| *qml-query-input*)
  (|show| (|inputMethod.QGuiApplication|)) ; needed on recursive calls
  (wait-for-closed)
  (pop-dialog)
  (qlater (lambda () (editor:ensure-focus :show)))
  (q< |text| *qml-query-input*))

(defun append-debug-output (text color bold)
  (js *qml-debug-model* "addBlock(~S, ~S, ~A)"
      text
      color
      (js-arg bold)))

(defun debug-dialog (messages)
  (q! |clear| *qml-debug-model*)
  (q> |text| *qml-debug-input* ":q")
  (dolist (text/color messages)
    (let* ((text (string-trim '(#\Newline) (car text/color)))
           (color (cdr text/color))
           (bold (not (string= "black" color)))) ; boolean
      (append-debug-output text color bold)))
  (wait-while-transition)
  (push-dialog :debug)
  (q! |forceActiveFocus| *qml-debug-input*)
  (qsingle-shot 500 (lambda () (q! |positionViewAtEnd| *qml-debug-text*)))
  (wait-for-closed)
  (pop-dialog)
  (qlater (lambda () (editor:ensure-focus :show)))
  (q< |text| *qml-debug-input*))

(let ((exited t))
  (defun wait-for-closed ()
    (setf exited nil)
    (x:while (not  exited) ; don't suspend the thread (busy waiting is more predictable)
      (qsleep 0.1)))
  (defun exited ()         ; called from QML
    (setf exited t)))

;; file browser

(let ((1st t))
  (defun get-file-name (&optional callback focus)
    #+android
    (ensure-android-permission) ; defaults to 'external storage'
    (|hide| (|inputMethod.QGuiApplication|))
    (when 1st
      (setf 1st nil)
      (set-file-browser-path ":data"))
    (setf *callback* callback)
    ;; force update
    (qlet ((none "QUrl")
           (curr (q< |folder| *qml-folder-model*)))
      (dolist (folder (list none curr))
        (q> |folder| *qml-folder-model* folder)))
    (q> |editMode| *qml-file-browser* nil)
    (push-dialog :file)
    (when focus
      (qsingle-shot 500 (lambda () (q! |forceActiveFocus| *qml-path*))))))

(defun directory-p (path)
  (qlet ((info "QFileInfo(QString)" path))
    (|isDir| info)))

(defun set-file-name (file-name) ; called from QML
  (let ((name (remove-if (lambda (ch) (find ch "*?\\")) file-name)))
    (if (directory-p name)
        (set-file-browser-path name)
        (progn
          (setf *file-name* name)
          (when *callback*
            (funcall *callback*))
          (qlater 'pop-dialog))))) ; QLATER: prevent crash (internal threads are a bitch)

(defun rename-file* (from to) ; called from QML
  (ignore-errors (rename-file from to)))

(defun sd-card-app-data-path ()
  "Tries to find app data path on external SD card (if available)"
  ;; this will create app data path (if not present) on external SD card (if available)
  (|standardLocations.QStandardPaths| |QStandardPaths.AppDataLocation|)
  ;; find SD card name
  (dolist (path (directory "/storage/*-*/"))
    (let ((name (first (last (pathname-directory path)))))
      (when (and (= #.(length "xxxx-xxxx") (length name))
                 (= 1 (count #\- name))
                 (= 4 (position #\- name)))
        (return-from sd-card-app-data-path
          (x:cc "/storage/" name "/Android/data/org.eql5.android.repl/files")))))
  "/storage") ; fallback

(defun location (name)
  (cond ((string= ":storage" name)
         #+android (sd-card-app-data-path)
         #-android "/")
        ((string= ":data" name)
         (first (|standardLocations.QStandardPaths| |QStandardPaths.GenericDataLocation|)))
        ((string= ":home" name)
         (namestring *default-pathname-defaults*))))

(defun set-file-browser-path (path) ; called from QML
  (let ((path* (x:cc "file://" (if (x:starts-with ":" path)
                                   (location path)
                                   path))))
    (qlet ((url "QUrl(QString)" (if (x:ends-with "/" path*)
                                    path*
                                    (x:cc path* "/"))))
      (q> |folder| *qml-folder-model* url))))
