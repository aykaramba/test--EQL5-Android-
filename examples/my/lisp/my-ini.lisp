(in-package :my)

(qrequire :quick)
(qrequire :network)

(defun start ()
  (eval:ini)
  (qml:ini-quick-view "qml/my.qml")
  (qconnect qml:*quick-view* "statusChanged(QQuickView::Status)" ; for reloading
            (lambda (status)
              (case status
                (#.|QQuickView.Ready|
                 (qml-reloaded))
                (#.|QQuickView.Error|
                 (qmsg (x:join (mapcar '|toString| (|errors| *quick-view*))
                               #.(make-string 2 :initial-element #\Newline)))))))
  (qlater (lambda () (eval:eval-in-thread "(help)" nil)))) ; show help

;;; REPL

(defvar *qml-repl* "repl_container")

(defun show-repl (show) ; called from QML
  (when show
    (qml-set *qml-repl* "opacity" 0)
    (qml-set *qml-repl* "visible" t))
  (dotimes (n 10)
    (qml-set *qml-repl* "opacity" (/ (if show (1+ n) (- 9 n)) 10))
    (qsleep 0.015))
  (unless show
    (qml-set *qml-repl* "visible" nil)))

(defvar *reload-url* "http://localhost:8080/")

(defun set-url (url)
  (when url
    (setf *reload-url* url)))

;;; load remote Lisp file

(defvar *network-manager* nil)
(defvar *event-loop*      nil)

(let ((ini t))
  (defun eql::load* (file &optional url)
    "Load Lisp file from an url."
    (set-url url)
    (when ini
      (setf ini nil)
      (setf *network-manager* (qnew "QNetworkAccessManager")
            *event-loop*      (qnew "QEventLoop"))
      (qconnect *network-manager* "finished(QNetworkReply*)" 'download-finished))
    (qlet ((url "QUrl(QString)" (x:cc *reload-url* file))
           (request "QNetworkRequest(QUrl)" url))
      (|get| *network-manager* request))
    ;; make LOAD* synchronous
    (|exec| *event-loop* |QEventLoop.ExcludeUserInputEvents|)
    (x:cc *reload-url* file)))

(export 'eql::load* :eql)

(defun download-finished (reply)
  (|deleteLater| reply) ; QNetworkReply*: heap result, delete manually
  (let ((error (|error| reply)))
    (if (= |QNetworkReply.NoError| error)
        (unwind-protect
            (load (make-string-input-stream (x:bytes-to-string (|readAll| reply))))
          (|exit| *event-loop*))
        (show-download-error error)))
  (|exit| *event-loop*))

(defun show-download-error (error)
  (let ((msg (x:when-it (find error (cdadr (qenums "QNetworkReply" "NetworkError")) :key 'cdr)
               (format nil "Download error:~%~A" (car x:it)))))
    (qmsg (or msg (tr "Unknown download error.")))))

;;; reload QML from remote

(defun reload-qml (&optional url)
  "Reload QML file(s) from an url."
  (set-url url)
  (let ((src (|toString| (|source| qml:*quick-view*))))
    (if (x:starts-with "qrc:/" src)
        (|setSource| qml:*quick-view* (qnew "QUrl(QString)"
                                            (x:string-substitute *reload-url* "qrc:/" src)))
        (qml:reload))
    (|toString| (|source| qml:*quick-view*))))

(defun qml-reloaded ()
  ;; re-ini
  )
