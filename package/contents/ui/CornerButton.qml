import QtQuick
import QtQuick.Controls as QQC2

QQC2.AbstractButton {
    id: root

    required property string glyph
    property var tok
    property bool subtle: true
    property bool activeState: false
    property int size: 28

    implicitWidth: size
    implicitHeight: size
    hoverEnabled: true

    scale: down ? 0.92 : 1
    Behavior on scale { NumberAnimation { duration: 90; easing.type: Easing.OutQuad } }

    background: Rectangle {
        radius: 6
        color: root.activeState ? root.tok.bone
            : root.down ? root.tok.tint16
            : root.hovered ? root.tok.tint10
            : root.subtle ? "transparent" : root.tok.tint5
        border.width: root.activeState || !root.subtle ? 1 : 0
        border.color: root.activeState ? root.tok.bone : root.tok.lineSoft

        Behavior on color { ColorAnimation { duration: 90 } }
    }

    contentItem: Text {
        text: root.glyph
        color: root.activeState ? root.tok.inkOnBone : (root.enabled ? root.tok.inkDim : root.tok.inkFaint)
        font.family: "Material Symbols Rounded"
        font.pixelSize: 16
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        Behavior on color { ColorAnimation { duration: 90 } }
    }

    HoverHandler { cursorShape: root.enabled ? Qt.PointingHandCursor : Qt.ArrowCursor }
}
