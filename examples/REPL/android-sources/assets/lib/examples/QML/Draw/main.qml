import QtQuick 2.10
import QtQuick.Controls 2.10
import EQL5 1.0

Rectangle {
  id: main
  anchors.horizontalCenter: parent.horizontalCenter
  width: canvas.width
  height: column.height
  z: 100
  color: "lightyellow"
  border.width: 1
  border.color: "black"
  radius: 15
  opacity: 0.7

  Column {
    id: column
    width: parent.width
    spacing: 10
    padding: 10

    Button {
      id: close
      anchors.horizontalCenter: parent.horizontalCenter
      text: "Close"
      onClicked: main.visible = false
    }

    Canvas {
      id: canvas
      objectName: "canvas"
      anchors.horizontalCenter: parent.horizontalCenter
      width: 200
      height: width

      property var painter

      function drawLine(x1, y1, x2, y2) {
        painter.moveTo(x1, y1)
        painter.lineTo(x2, y2)
      }

      onPaint: {
        var ctx = getContext("2d")
        painter = ctx
        ctx.reset()
        ctx.strokeStyle = "navy"
        ctx.lineWidth = 2
        ctx.translate(0, height / 2)

        Lisp.call("eql-user:paint")

        ctx.stroke()
      }
    }
  }
}
