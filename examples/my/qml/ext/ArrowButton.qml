import QtQuick 2.7
import QtQuick.Controls 2.0

Button {
    width: main.isPhone ? 37 : 50
    height: width
    flat: true
    focusPolicy: Qt.NoFocus
    font.family: fontAwesome.name
    font.pixelSize: 1.2 * width
    opacity: 0.2
    scale: 1.2
}
