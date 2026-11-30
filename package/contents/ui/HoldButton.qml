import QtQuick
import QtQuick.Controls as QQC2

QQC2.AbstractButton {
    id: root

    property var tok
    required property string glyph
    required property string label
    property bool danger: false
    property bool grouped: false
    property real progress: 0

    signal held()

    implicitHeight: 36
    hoverEnabled: true
    scale: down ? 0.97 : 1.0
    Behavior on scale { NumberAnimation { duration: 90; easing.type: Easing.OutQuad } }

    onPressed: {
        progressAnim.restart();
    }
    onReleased: {
        if (progressAnim.running) {
            progressAnim.stop();
            resetAnim.restart();
        }
    }
    onCanceled: {
        progressAnim.stop();
        resetAnim.restart();
    }

    NumberAnimation {
        id: progressAnim
        target: root
        property: "progress"
        from: 0
        to: 1
        duration: 480
        easing.type: Easing.Linear
        onFinished: {
            root.progress = 0;
            root.held();
        }
    }

    NumberAnimation {
        id: resetAnim
        target: root
        property: "progress"
        to: 0
        duration: 160
        easing.type: Easing.OutCubic
    }

    background: Rectangle {
        radius: root.grouped ? 0 : 8
        color: root.hovered ? root.tok.tint10 : (root.grouped ? "transparent" : root.tok.tint5)
        border.width: root.grouped ? 0 : 1
        border.color: root.hovered ? root.tok.line : root.tok.lineSoft
        clip: true
        Behavior on color { ColorAnimation { duration: 90 } }

        Rectangle {
            anchors.left: parent.left
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            width: parent.width * root.progress
            color: root.danger ? root.tok.alert : root.tok.bone
            opacity: root.danger ? 0.88 : 0.94
        }
    }

    contentItem: Row {
        anchors.centerIn: parent
        spacing: root.grouped ? 4 : 5

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: root.glyph
            color: root.progress > 0.45 ? (root.danger ? "#ffffff" : root.tok.inkOnBone) : (root.danger ? root.tok.alert : root.tok.inkDim)
            font.family: "Material Symbols Rounded"
            font.pixelSize: root.grouped ? 15 : 16
            Behavior on color { ColorAnimation { duration: 90 } }
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: root.label
            color: root.progress > 0.45 ? (root.danger ? "#ffffff" : root.tok.inkOnBone) : root.tok.ink
            font.family: root.tok.ui
            font.pixelSize: root.grouped ? 11 : 12
            font.weight: Font.Medium
            Behavior on color { ColorAnimation { duration: 90 } }
        }
    }

    HoverHandler { cursorShape: Qt.PointingHandCursor }
}
