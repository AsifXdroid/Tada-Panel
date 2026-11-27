import QtQuick
import QtQuick.Controls as QQC2

Item {
    id: root

    property var tok
    required property string label
    required property string glyph
    property int value: 0
    property int fromVal: 0
    property bool muted: false
    property bool muteEnabled: false

    signal adjusted(int nextValue)
    signal muteRequested()

    implicitHeight: 46

    Timer {
        id: cooldownTimer
        interval: 600
        repeat: false
    }

    onValueChanged: {
        if (!slider.pressed && !cooldownTimer.running) {
            slider.value = Math.max(root.fromVal, Math.min(100, root.value));
        }
    }

    Component.onCompleted: {
        slider.value = Math.max(root.fromVal, Math.min(100, root.value));
    }

    QQC2.AbstractButton {
        id: iconButton
        anchors.left: parent.left
        anchors.verticalCenter: parent.verticalCenter
        width: 44
        height: 44
        enabled: root.muteEnabled
        hoverEnabled: true
        onClicked: root.muteRequested()

        background: Rectangle {
            radius: 6
            color: root.muted ? root.tok.bone
                : iconButton.down ? root.tok.tint16
                : iconButton.hovered ? root.tok.tint10
                : root.tok.tint5
            border.width: 1
            border.color: root.muted ? root.tok.bone : root.tok.lineSoft
            Behavior on color { ColorAnimation { duration: 90 } }
        }
        contentItem: Text {
            text: root.glyph
            color: root.muted ? root.tok.inkOnBone : root.tok.inkDim
            font.family: "Material Symbols Rounded"
            font.pixelSize: 22
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
        }
        HoverHandler { cursorShape: root.muteEnabled ? Qt.PointingHandCursor : Qt.ArrowCursor }
    }

    Text {
        id: labelText
        anchors.left: iconButton.right
        anchors.leftMargin: 12
        anchors.top: parent.top
        anchors.topMargin: 2
        text: root.label
        color: root.tok.ink
        font.family: root.tok.ui
        font.pixelSize: 14
        font.weight: Font.Medium
        elide: Text.ElideRight
    }

    Text {
        id: percentLabel
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.topMargin: 3
        text: root.muted ? "Muted" : Math.round(slider.value) + "%"
        color: root.muted ? root.tok.inkFaint : root.tok.ink
        font.family: root.tok.mono
        font.pixelSize: 11
    }

    QQC2.Slider {
        id: slider
        anchors.left: iconButton.right
        anchors.leftMargin: 12
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        height: 24
        from: root.fromVal
        to: 100
        stepSize: 1
        snapMode: QQC2.Slider.SnapAlways

        onMoved: {
            cooldownTimer.restart();
            root.adjusted(Math.round(value));
        }

        background: Rectangle {
            x: slider.leftPadding
            y: slider.topPadding + slider.availableHeight / 2 - height / 2
            width: slider.availableWidth
            height: 5
            radius: 2.5
            color: root.tok.tint10

            Rectangle {
                width: slider.visualPosition * parent.width
                height: parent.height
                radius: parent.radius
                color: root.muted ? root.tok.inkFaint : root.tok.bone
            }
        }

        handle: Rectangle {
            x: slider.leftPadding + slider.visualPosition * (slider.availableWidth - width)
            y: slider.topPadding + slider.availableHeight / 2 - height / 2
            width: 15
            height: 15
            radius: 7.5
            color: root.tok.bone
            border.width: 2
            border.color: root.tok.paper
            scale: slider.pressed ? 1.22 : slider.hovered ? 1.12 : 1
            Behavior on scale { NumberAnimation { duration: 90; easing.type: Easing.OutQuad } }
        }

        HoverHandler { cursorShape: Qt.PointingHandCursor }
        WheelHandler {
            onWheel: event => {
                cooldownTimer.restart();
                var dir = event.angleDelta.y >= 0 ? 1 : -1;
                var next = Math.max(root.fromVal, Math.min(100, Math.round(slider.value) + dir * 2));
                slider.value = next;
                root.adjusted(next);
                event.accepted = true;
            }
        }
    }
}
