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
(defvar *qml-debug-text*   "debug_text")
(defvar *qml-debug-input*  "debug_input")
(defvar *qml-folder-model* "folder_model")

;; '(js *qml-main* ...)': see JS functions in '../qml/repl.qml'

(defun push-dialog (name)
  (js *qml-main* "push~ADialog()" (string-capitalize name)))

(defun pop-dialog ()
  "Pops the currently shown dialog, returning T if there was a dialog to pop."
  (prog1
      (> (qml-get *qml-main* "depth") 1)
    (js *qml-main* "popDialog()")
    (exited)))

(defun wait-while-transition ()
  ;; needed for evtl. recursive calls
  (x:while (qml-get *qml-main* "busy")
    (qsleep 0.1)))

(defun query-dialog (query)
  (unless (x:empty-string query)
    (qml-set *qml-query-text* "text" (string-trim '(#\Newline) query)))
  (qml-call *qml-query-input* "clear")
  (wait-while-transition)
  (push-dialog :query)
  (qml-call *qml-query-input* "forceActiveFocus")
  (|show| (|inputMethod.QGuiApplication|)) ; needed on recursive calls
  (wait-for-closed)
  (pop-dialog)
  (qml-get *qml-query-input* "text"))

(defun debug-dialog (messages)
  (qml-call *qml-debug-text* "clear")
  (qml-set *qml-debug-input* "text" ":q")
  (dolist (text/color messages)
    (let* ((color (cdr text/color))
           (bold (string/= "black" color)))
      (qml-call *qml-debug-text* "append"
                (format nil "<pre><font face='Hack' color='~A'>~A~A~A</font></pre>"
                        color
                        (if bold "<b>" "")
                        (x:string-substitute "<br>" (string #\Newline)
                                             (qescape (string-trim '(#\Newline) (car text/color))))
                        (if bold "</b>" "")))))
  (wait-while-transition)
  (push-dialog :debug)
  (qml-call *qml-debug-input* "forceActiveFocus")
  (wait-for-closed)
  (pop-dialog)
  (qlater (lambda () (editor:ensure-focus :show)))
  (qml-get *qml-debug-input* "text"))

(let ((exited t))
  (defun wait-for-closed ()
    (setf exited nil)
    (x:while (not  exited) ; don't suspend the thread (busy waiting is more predictable)
      (qsleep 0.1)))
  (defun exited ()         ; called from QML
    (setf exited t)))

;; file browser

(let ((1st t))
  (defun get-file-name (&optional callback)
    #+android
    (ensure-android-permission) ; defaults to 'external storage'
    (|hide| (|inputMethod.QGuiApplication|))
    (when 1st
      (setf 1st nil)
      (set-file-browser-path ":data"))
    (setf *callback* callback)
    ;; force update
    (qlet ((none "QUrl")
           (curr (qml-get *qml-folder-model* "folder")))
      (dolist (folder (list none curr))
        (qml-set *qml-folder-model* "folder" folder)))
    (push-dialog :file)))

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
      (qml-set *qml-folder-model* "folder" url))))
