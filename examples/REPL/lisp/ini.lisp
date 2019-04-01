;;;
;;; Includes everything for Quicklisp and Swank.
;;; Requires 'assets/lib/*' to contain all precompiled ECL contribs.
;;;

(in-package :eql)

(defvar *assets-lib* "assets:/lib/")

(defun copy-asset-files (dir-name)
  "Copy all files from APK 'assets/lib/' to home path."
  (flet ((trim (name)
           (if (x:starts-with *assets-lib* name)
               (subseq name (length *assets-lib*))
               name)))
    (qlet ((dir "QDir(QString)" dir-name))
      (ensure-directories-exist (trim (x:cc dir-name "/")))
      (dolist (info (|entryInfoList| dir))
        (if (|isDir| info)
            (copy-asset-files (|filePath| info))
            (let* ((from (|filePath| info))
                   (to (trim from)))
              (cond ((probe-file to)
                       (delete-file to))
                    ((string= "eclrc" to)
                       (setf to (x:cc "." to))))
              (unless (or (probe-file to) ; e.g. ".eclrc"
                          (|copy.QFile| from to))
                (qmsg (format nil "Error copying asset file: ~S" from))
                (return-from copy-asset-files)))))))
  t)

(defun touch-file (name)
  (open name :direction :probe :if-does-not-exist :create))

(defun delayed-eval (msec string)
  (qsingle-shot msec (lambda () (funcall (sym 'eval* :editor) string))))

;; will be updated on every ECL/EQL5 upgrade
;; N.B. always increment by 2, so 32bit will be odd and 64bit even
(defconstant +app-version+ (+ 1 #+aarch64 1))

(let ((file ".app-version"))
  (defun app-version ()
    (if (probe-file file)
        (with-open-file (s file)
          (let ((str (make-string (file-length s))))
            (read-sequence str s)
            (values (parse-integer str))))
        0))
  (defun save-app-version ()
    (with-open-file (s file :direction :output :if-exists :supersede)
      (format s "~D" +app-version+))
    (values)))

(defun post-install ()
  (x:when-it (probe-file "profile.fas")
    (delete-file x:it)) ; might not be available (in update)
  (when (copy-asset-files *assets-lib*)
    (shell "chmod a+w .eclrc")         ; for early android versions
    (shell "chmod a+w settings/*")     ; (see above)
    (let ((*standard-output* nil))
      (ignore-errors (load ".eclrc"))) ; don't hang on startup
    (delayed-eval 1000 "(help t)")
    :done))

(defun ini ()
  (setf *standard-input* *query-io*)                   ; will use Input Dialog
  (si:install-bytecodes-compiler)
  (x:when-it (probe-file ".eclrc")
    (ignore-errors (load x:it)))                       ; don't hang on startup
  (delayed-eval 0 (if (/= +app-version+ (app-version)) ; both upgrade and downgrade
                      "(and (eql::post-install) (eql::save-app-version))"
                      "(help t)")))

;; Quicklisp setup (stolen from 'ecl-android')

(defun sym (symbol package)
  (intern (symbol-name symbol) package))

(defun quicklisp ()
  (unless (find-package :quicklisp)
    (when (and (require :ecl-quicklisp)
               (require :deflate)
               (require :ql-minitar))
      ;; replace interpreted function with precompiled one from DEFLATE
      (setf (symbol-function (sym 'gunzip :ql-gunzipper))
            (symbol-function (sym 'gunzip :deflate)))))
  :quicklisp)

(export 'quicklisp)

;; Swank setup (stolen from 'ecl-android')

(defun swank/create-server (port dont-close style)
  (funcall (sym 'create-server :swank)
                :port port
                :dont-close dont-close
                :style style))

(defun start-swank (&key (loopback "0.0.0.0") log-events
                      (load-contribs t) (setup t) (delete t) (quiet t)
                      (port 4005) (dont-close t) style)
  (unless (find-package :swank)
    (require :asdf)
    (funcall (sym 'load-system :asdf) :swank))
  (funcall (sym 'init :swank-loader)
           :load-contribs load-contribs
           :setup setup
           :delete delete
           :quiet quiet)
  (setf (symbol-value (sym '*loopback-interface* :swank)) loopback)
  (setf (symbol-value (sym '*log-events* :swank)) log-events)
  (eval (read-from-string "(swank/backend:defimplementation swank/backend:lisp-implementation-program () \"org.lisp.ecl\")"))
  (if (eql :spawn style)
      (swank/create-server port dont-close style)
      (mp:process-run-function
       "SLIME-listener"
       (lambda () (swank/create-server port dont-close style)))))

(defun stop-swank ()
  (when (find-package :swank)
    (funcall (sym 'stop-server :swank) 4005)
    :stopped))

(export 'start-swank)
(export 'stop-swank)

(defvar *jni* (qfind-child (qapp) "JNI"))

;; permissions (android api >= 23)

(defun ensure-android-permission (&optional (name "android.permission.WRITE_EXTERNAL_STORAGE"))
  "Check/request Android permission (for API level >= 23); the name defaults to \"android.permission.WRITE_EXTERNAL_STORAGE\". Returns T on granted permission."
  (! "checkPermission" (:qt *jni*) name)) ; see '../build/load.h'

(export 'ensure-android-permission)

;; update app

(defvar *qml-folder-model* "folder_model")

(let (name-filters)
  (defun install-update (&optional from)
    "Copies new version of 'libqtapp.so' in 'update/' directory. After restart of the app, the new version will be used."
    (if from
        (do-install-update from)
        (progn
          (unless name-filters
            (setf name-filters (qml:qml-get *qml-folder-model* "nameFilters")))
          (qml:qml-set *qml-folder-model* "nameFilters" (list "*.so"))
          (funcall (sym 'get-file-name :dialogs)
                   (lambda () (do-install-update (symbol-value (sym '*file-name* :dialogs))))))))
  (defun do-install-update (from)
    (unless (x:empty-string from)
      (let ((to "update/libqtapp.so"))
        (ensure-directories-exist to)
        (when (probe-file to)
          (delete-file to))
        (if (|copy.QFile| from to)
            (when (= |QMessageBox.Apply|
                     (|question.QMessageBox| nil "Update" "Update installed successfully.<br><br>Apply update, <b>restarting</b> the app now?"
                                             (logior |QMessageBox.Apply| |QMessageBox.Cancel|)))
              (! "restartApp" (:qt *jni*)) ; see ../build/load.h'
              (qquit))
            (qmsg "<b>Error</b> copying the update."))))
    (qml:qml-set *qml-folder-model* "nameFilters" name-filters))) ; reset (must stay here)

(export 'install-update)

;; shell

(defvar *output* nil)

(export '*output*)

(defun shell (command)
  "Run shell commands; examples:
  (shell \"ls -la\")
  (shell \"ifconfig\")"
  (let ((tmp "tmp.txt"))
    (with-open-file (s tmp :direction :output :if-exists :supersede)
      (ext:run-program "sh" (list "-c" command)
                       :output s)) ; we need a file stream here
    (with-open-file (s tmp)
      (let ((str (make-string (file-length s))))
        (read-sequence str s)
        (fresh-line)
        (princ str)
        (setf *output* (x:split (string-trim '(#\Newline) str) #\Newline))))
    (delete-file tmp))
  (values))

(export 'shell)

(defun file-text (file)
  "To use together with '#.' reader macro, for embedding text in compiled files."
  (with-open-file (s file)
    (let ((text (make-string (file-length s))))
      (read-sequence text s)
      text)))

(defun help (&optional startup)
  (flet ((output (text &optional pre)
           (qml:qml-call "output" "insert"
                         (qml:qml-get "output" "cursorPosition")
                         (if pre
                             (format nil "<pre><font face='Hack'>~A</font></pre>" text)
                             text))))
    (let* ((mini (and startup (qml:qml-get nil "isPhone")))
           (text (if mini
                     (format nil "~% <b>:h</b> for help")
                     (format nil "~% :a  (require :asdf)          ; see asdf:load-system~
                                  ~% :q  (quicklisp)              ; will install/load it~
                                  ~% :s  (start-swank)            ; PC: adb forward tcp:4005 tcp:4005~
                                  ~% :f  (dialogs:get-file-name)  ; see dialogs:*file-name*~
                                  ~% :?  (editor:find-text regex) ; :? prin[1c] ; [Return] for next match~
                                  ~% :c                           ; clear output window~
                                  ~% :k                           ; kill eval thread~
                                  ~% (shell \"ls -la\")             ; see *output*~
                                  ~%~
                                  ~% * tap and hold to select/copy/paste/eval s-exp (e.g. on 'defun')~
                                  ~% * tap on [Back] to hide keyboard / show cursor move buttons; hold them to move to beginning/end of line/file~
                                  ~% * double [Space] for auto-completion (e.g. m-v-b)~
                                  ~%~%"))))
      (output text t)
      (unless mini
        (output #.(file-text "lisp/htm/docu-links.htm")))))
  (values))

(export 'help)

(qlater 'ini)
