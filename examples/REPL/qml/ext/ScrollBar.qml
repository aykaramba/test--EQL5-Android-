// This is a modified version taken from the QML sources

import QtQuick 2.10
import QtQuick.Controls 2.5

ScrollBar {
    id: control
    implicitWidth: main.isPhone ? 15 : 22
    implicitHeight: implicitWidth
    padding: 1

    contentItem: Rectangle {
        implicitWidth: main.isPhone ? 4 : 8
        implicitHeight: implicitWidth
        radius: width / 2
        color: control.pressed ? "#202020" : "#909090"
        opacity: 0.0

        states: State {
            name: "active"
            when: (control.active && control.size < 1.0)
            PropertyChanges { target: control.contentItem; opacity: 0.75 }
        }

        transitions: Transition {
            from: "active"
            SequentialAnimation {
                PauseAnimation { duration: 450 }
                NumberAnimation { target: control.contentItem; duration: 200; property: "opacity"; to: 0.0 }
            }
        }
    }
}
