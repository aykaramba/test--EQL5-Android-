import QtQuick 2.10
import QtQuick.Controls 2.10
import "." as Ext

Rectangle {
    id: menuBack
    width: main.width
    height: backButton.height
    color: "#f0f0f0"

    property string label

    signal pressed()

    Button {
        id: backButton

        background: Rectangle {
            Text {
                id: iconBack
                x: 10
                y: 3
                height: backButton.height
                text: "\uf104"
                font.pixelSize: 32
                font.family: fontAwesome.name
                color: "#007aff"
            }
            implicitWidth: 40
            implicitHeight: 40
            color: menuBack.color
        }

        onPressed: parent.pressed()
    }

    Text {
        anchors.centerIn: parent
        text: menuBack.label
        font.weight: Font.DemiBold
    }
}
