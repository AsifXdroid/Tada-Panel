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

    implicitHeight: 34
    hoverEnabled: true
    scale: down ? 0.96 : 1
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
        duration: 500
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
        duration: 150
        easing.type: Easing.OutQuad
    }

    background: Rectangle {
        radius: 6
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
            opacity: root.danger ? 0.85 : 0.92
        }
    }

    contentItem: Row {
        anchors.centerIn: parent
        spacing: root.grouped ? 4 : 5

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: root.glyph
            color: root.progress > 0.4 ? (root.danger ? "#ffffff" : root.tok.inkOnBone) : (root.danger ? root.tok.alert : root.tok.inkDim)
            font.family: "Material Symbols Rounded"
            font.pixelSize: root.grouped ? 15 : 16
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: root.label
            color: root.progress > 0.4 ? (root.danger ? "#ffffff" : root.tok.inkOnBone) : root.tok.ink
            font.family: root.tok.ui
            font.pixelSize: root.grouped ? 11.5 : 12
            font.weight: Font.Medium
        }
    }

    HoverHandler { cursorShape: Qt.PointingHandCursor }
}
