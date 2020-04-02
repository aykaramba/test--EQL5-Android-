import QtQuick 2.10
import EQL5 1.0

SequentialAnimation {
    onRunningChanged: Lisp.call("qsoko:animation-change", running)
}

