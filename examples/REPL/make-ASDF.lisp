;;; hack to collect all file names from ASDF system for cross-compiling

;; redefine LOAD

(ext:package-lock :common-lisp nil)

(defvar *load-orig* (symbol-function 'load))
(defvar *files*     nil)

(defun load (&rest args)
  (let* ((str (namestring (first args)))
         (name (subseq str 0 (position #\. str :from-end t))))
    (when (search ".cache/" name)
      (push (print name) *files*)))
  (apply *load-orig* args))

(ext:package-lock :common-lisp t)

(push "./" asdf:*central-registry*)

;;; load here (not earlier)

(load "../../utils/EQL5-symbols")
(load "dependencies")

;; dummy load to collect all file names

(asdf:load-system :repl)

;; extract file names from their compile cache name and safe file list

(with-open-file (s "files.txt" :direction :output :if-exists :supersede)
  (setf *files* (nreverse *files*))
  (dolist (file *files*)
    (let* ((cache (search ".cache/" file))
           (start (search (subseq file 0 cache) file :from-end t)))
      (write-line (subseq file start) s))))

(progn
  (format t "~%~D files~%~%" (length *files*))
  (ext:quit))
