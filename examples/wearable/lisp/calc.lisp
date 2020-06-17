(defpackage :calculator
  (:nicknames :clc)
  (:use :common-lisp :eql :qml)
  (:export
   #:back-pressed
   #:clear-pressed
   #:digit-pressed
   #:equal-pressed
   #:function-pressed
   #:point-pressed
   #:operation-pressed
   #:reci-pressed
   #:sign-pressed
   #:words-pressed))

(in-package :clc)

(defvar *precision* 0f0) ; f = float, d = double, l = long
(defvar *value1*    0)
(defvar *value2*    nil)
(defvar *reset*     nil)
(defvar *decimals*  nil)
(defvar *operation*)

(defvar *qml-float*    "float")
(defvar *qml-real-num* "real_num")
(defvar *qml-real-den* "real_den")
(defvar *qml-blah*     "blah")

(defun error-to-string (err)
  (let ((str (string-trim "#<a >" (write-to-string err :case :downcase))))
    (x:if-it (search "0x" str :from-end t)
             (subseq str 0 x:it)
             str)))

(defun funcall-protect (fun &rest args)
  (multiple-value-bind (val err)
      (ignore-errors (apply fun args))
    (or val
        (progn
          (qmsg (error-to-string err))
          0))))

(defun display-number (n)
  (flet ((str (x)
           (let ((str (format nil "~:D" x)))
             (when (<= (length str) 14)
               str))))
    (x:when-it (funcall-protect (lambda (x) (float x *precision*)) n)
      (q> |text| *qml-float* (princ-to-string x:it))
      (let ((s-num (str (numerator n)))
            (s-den (str (denominator n))))
        (q> |text| *qml-real-num* (or (and s-den s-num) "-"))
        (q> |text| *qml-real-den* (or (and s-num s-den) "-")))
      (q> |enabled| *qml-blah* (= 1 (denominator n))))))

(defun clear-display ()
  (setf *value1* 0
        *decimals* nil)
  (display-number 0))

(defun words-pressed ()
  (qmsg (format nil "~R" *value1*)))

(defun digit-pressed (digit)
  (when *reset*
    (clear-display)
    (setf *reset* nil))
  (setf *value1* (if *decimals*
                     (+ (* digit (expt 10 (- (incf *decimals*))))
                        *value1*)
                     (+ digit
                        (* 10 *value1*))))
  (display-number *value1*))

(defun back-pressed ()
  (when (and *decimals* (zerop *decimals*))
    (setf *decimals* nil))
  (setf *value1* (if *decimals*
                     (let ((n (expt 10 (decf *decimals*))))
                       (/ (truncate (* n *value1*)) n))
                     (truncate (/ *value1* 10))))
  (display-number *value1*))

(defun invert (operation)
  (setf *value1* (funcall-protect operation *value1*))
  (display-number *value1*))

(defun sign-pressed ()
  (invert '-))

(defun reci-pressed ()
  (invert '/))

(defun point-pressed ()
  (setf *decimals* 0))

(defun clear-pressed ()
  (setf *value2* nil)
  (clear-display))

(defun operate ()
  (x:when-it (funcall-protect *operation* *value2* *value1*)
    (setf *value2* x:it)
    (display-number *value2*)))

(defun operation-pressed (fun)
  (if *value2*
      (operate)
      (setf *value2* *value1*))
  (setf *operation* fun
        *reset* t))

(defun function-pressed (fun)
  (when (eql 'pi fun)
    (setf *value1* pi
          fun      'identity))
  (x:when-it (funcall-protect fun *value1*)
    (if (complexp x:it)
        (qmsg (format nil "Can't display complex number:~%~A" x:it))
        (progn
          (setf *value1* (rationalize x:it)
                *value2* nil
                *reset*  t)
          (display-number *value1*)))))

(defun equal-pressed ()
  (when *value2*
    (operate)
    (shiftf *value1* *value2* nil)
    (setf *reset* t)))
