import QtQuick 2.10

Rectangle {
    objectName: "main"
    width: 210
    height: 210
    radius: width / 2
    color: "black"
    border.width: 5
    border.color: "#e04040"

    Column {
        anchors.centerIn: parent

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            objectName: "heart_rate"
            color: "white"
            font.weight: Font.DemiBold
            font.pixelSize: 32
            text: "60"
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            objectName: "accuracy"
            color: "white"
            font.pixelSize: 14
            text: "demo"
        }

        Image {
            id: heart
            width: 100
            height: width
            source: "img/heart.png"

            SequentialAnimation {
                id: animation
                objectName: "animation"
                running: true

                ScaleAnimator {
                    id: scaleIn
                    objectName: "zoom_in"
                    target: heart
                    from: 0.8; to: 1.2
                    duration: 500
                    easing.type: Easing.InCubic
                }

                ScaleAnimator {
                    id: scaleOut
                    objectName: "zoom_out"
                    target: heart
                    from: 1.2; to: 0.8
                    duration: 500
                    easing.type: Easing.OutCubic
                }
            }
        }
    }
}
