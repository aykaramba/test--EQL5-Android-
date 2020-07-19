(in-package :heart-rate)

(qrequire :quick)

(defvar *qml-main*       "main")
(defvar *qml-heart-rate* "heart_rate")
(defvar *qml-accuracy*   "accuracy")
(defvar *qml-animation*  "animation")
(defvar *qml-zoom-in*    "zoom_in")
(defvar *qml-zoom-out*   "zoom_out")

(defun run ()
  (when (ensure-android-permission "android.permission.BODY_SENSORS")
    (ini-sensors))
  (qlater 'update-heart-rate))

;; initially, a demo mode will be running; only when real data starts to
;; arrive, the border will turn green and real sensor data will be shown

(defun round* (n)
  (truncate (+ 0.5 n)))

(let ((demo-mode t))
  (defun update-heart-rate ()
    (q! |stop| *qml-animation*)
    (let ((bpm (heart-rate))
          (iv 1000))
      (if (and bpm (not (zerop bpm)))
          (progn
            (when demo-mode
              (setf demo-mode nil)
              (q> |border.color| *qml-main* "#40c040"))
            (let ((ms (round* (/ 60000 bpm 2))))
              (q> |duration| *qml-zoom-in*  ms)
              (q> |duration| *qml-zoom-out* ms)
              (q> |text| *qml-heart-rate* (princ-to-string bpm))
              (q> |text| *qml-accuracy*   (princ-to-string (heart-rate-accuracy)))
              (setf iv (* 2 ms)))))
      (q! |start| *qml-animation*)
      (qsingle-shot iv 'update-heart-rate))))

