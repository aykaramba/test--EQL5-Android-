(in-package :eql-user)

(use-package :qml)

;; set here both function and range    

(defparameter *fun*
  (lambda (x)
    (+ 2 (- (expt x 3)
            (* x 3)))))

(defparameter *range* (list -3 3))
(defparameter *zero*  t)

(defvar *canvas* "canvas")

(defun draw-line (x1 y1 x2 y2)
  (js *canvas* "drawLine(~D, ~D, ~D, ~D)"
      (js-arg x1) (js-arg y1)
      (js-arg x2) (js-arg y2)))

(let (x* y*)
  (defun draw-line-to (x y)
    (when x*
      (draw-line x* y* x y))
    (shiftf x* x y* y))
  (defun reset-draw ()
    (setf x* nil y* nil)))

(defun y (x)
  (funcall *fun* x))

(defun paint () ; called from QML
  (reset-draw)
  (let* ((y-max 0)
         (w-can (q< |width| *canvas*))
         (y-can (/ (q< |height| *canvas*) 2))
         (x0 (first *range*))
         (dx (/ (- (second *range*) x0) w-can)))
    (flet ((fun (x)
             (- (y (+ x0 (* x dx))))))
      (dotimes (x w-can)
        (setf y-max (max (abs (fun x)) y-max)))
      (when *zero*
        (draw-line 0 0 w-can 0))
      (dotimes (x w-can)
        (draw-line-to x (* (/ y-can y-max) (fun x)))))))

