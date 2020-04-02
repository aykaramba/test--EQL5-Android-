import QtQuick 2.10
import QtQuick.Controls 2.10

Button {
    width: main.isPhone ? 35 : 55
    height: width
    font.pixelSize: main.isPhone ? 24 : 30
    focusPolicy: Qt.NoFocus
    flat: true
}
