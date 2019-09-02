;;; Original file by Sylvain Ageneau for ECL.
;;;
;;; This is a much simplified version for EQL5.
;;; If you are on 64 bit Linux, you should not need to modify/adapt anything.
;;;
;;; requires NDK 10e standalone toolchain
;;;
;;; (See examples 'my' and 'REPL' for integrating with ASDF/Quicklisp)

(pushnew :android *features*)

(require :cmp)

(defpackage :cross
  (:use :common-lisp)
  (:export
   #:compile-file*
   #:build-static-library*))

(in-package :cross)

(defmacro with-android-env (() &body body)
  `(let* ((toolchain (ext:getenv "ANDROID_NDK_TOOLCHAIN_32"))
          (ecl-android (ext:getenv "ECL_ANDROID"))
          (compiler::*ecl-include-directory* (x:cc ecl-android "/include/"))
          (compiler::*ecl-library-directory* (x:cc ecl-android "/lib/"))
          ;; arm (32bit)
          (compiler::*cc* (x:cc toolchain "/bin/arm-linux-androideabi-gcc"))
          (compiler::*ld* (x:cc toolchain "/bin/arm-linux-androideabi-ld"))
          (compiler::*ar* (x:cc toolchain "/bin/arm-linux-androideabi-ar"))
          (compiler::*ranlib* (x:cc toolchain "/bin/arm-linux-androideabi-ranlib"))
          (compiler::*cc-flags* (x:join (list "-DANDROID -DPLATFORM_ANDROID"
                                              "-O2 -fPIC -fno-common -D_THREAD_SAFE"
                                              (x:cc "-I" ecl-android "/build/gmp")))))
     ,@body))

(defun compile-file* (file &optional (system-p t))
  (with-android-env ()
    (compile-file file :system-p system-p)))

(defun build-static-library* (name &rest arguments)
  (with-android-env ()
    (apply 'c:build-static-library name arguments)))

(format t "~%*** cross compiling for 'arm' ***~%")
