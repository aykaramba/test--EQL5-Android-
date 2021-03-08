## Note about calling JS from Lisp

It seems certainly neither very clean nor very efficient to call the JS
functions like it's done here (converting floats to strings and calling the JS
interpreter from Lisp).

Out of curiosity, I tried to make it faster, writing a small C++ extension in
order to make more direct calls, avoiding both the JS interpreter and the float
to string conversions.

The more direct, C++ aided calls were (in my tests) about 5 times faster than
the less optimized JS interpreter calls, and consing went down to a 1/10 of the
JS involved one.


### Conclusion

I will integrate a dynamic, fast version of direct JS calls into EQL5, because
it's certainly worth it.

Here the code that I used for testing (a simple, static version):


### cpp/lib.pro
```
QT          += widgets
TEMPLATE    = lib
CONFIG      += plugin release
DESTDIR     = ../
TARGET      = eql_cpp
OBJECTS_DIR = ./tmp/
MOC_DIR     = ./tmp/

win32 {
    include(../../src/windows.pri)
}

HEADERS += lib.h
SOURCES += lib.cpp
```


### cpp/lib.h
```
#ifndef LIB_H
#define LIB_H

#include <QtWidgets>

#ifdef Q_CC_MSVC
#define LIB_EXPORT __declspec(dllexport)
#else
#define LIB_EXPORT
#endif

QT_BEGIN_NAMESPACE

extern "C" { LIB_EXPORT QObject* ini(); }

class CPP : public QObject
{
    Q_OBJECT
public:
    Q_INVOKABLE void call(QObject*, const QString&, double = 0, double = 0, double = 0, double = 0);
};

QT_END_NAMESPACE

#endif
```


### cpp/lib.cpp
```
#include "lib.h"

QT_BEGIN_NAMESPACE

QObject* ini() {
    static QObject* cpp = 0;
    if(!cpp) {
        cpp = new CPP;
        cpp->setObjectName("Qt_EQL"); }
    return cpp; }

void CPP::call(QObject* object, const QString& name, double d1, double d2, double d3, double d4) {
    QMetaObject::invokeMethod(object, name.toLatin1(),
                              Q_ARG(QVariant, QVariant(d1)),
                              Q_ARG(QVariant, QVariant(d2)),
                              Q_ARG(QVariant, QVariant(d3)),
                              Q_ARG(QVariant, QVariant(d4))); }

QT_END_NAMESPACE
```


### Lisp calling JS
```
(defun draw-line (x1 y1 x2 y2)
  (js *canvas* "drawLine(~D, ~D, ~D, ~D)"
      (js-arg x1) (js-arg y1) (js-arg x2) (js-arg y2)))
```


### Lisp calling C++
```
(defvar *lib* (qload-c++ "eql_cpp"))

(defun call-js (name item &rest arguments)
  (apply 'qfun+ *lib* "call" (find-quick-item item) name arguments))

(defun draw-line (x1 y1 x2 y2)
  (call-js "drawLine" *canvas* x1 y1 x2 y2))
```

