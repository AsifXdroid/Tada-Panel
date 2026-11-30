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

    implicitHeight: 52

    readonly property string dynamicGlyph: {
        if (root.muted) return "volume_off";
        var v = Math.round(slider.value);
        if (root.label === "Volume") {
            if (v <= 0) return "volume_mute";
            if (v < 50) return "volume_down";
            return "volume_up";
        } else if (root.label === "Brightness") {
            if (v < 35) return "brightness_low";
            if (v < 70) return "brightness_medium";
            return "brightness_high";
        }
        return root.glyph;
    }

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

    // Mute/icon button on the left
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
            radius: 10
            color: root.muted ? root.tok.primaryContainer
                : iconButton.down ? root.tok.tint16
                : iconButton.hovered ? root.tok.tint10
                : root.tok.tint5
            border.width: 1
            border.color: root.muted ? Qt.rgba(root.tok.sun.r, root.tok.sun.g, root.tok.sun.b, 0.4) : root.tok.lineSoft
            Behavior on color { ColorAnimation { duration: 150 } }
        }
        contentItem: Text {
            text: root.dynamicGlyph
            color: root.muted ? root.tok.onPrimaryContainer : (iconButton.hovered ? root.tok.ink : root.tok.inkDim)
            font.family: "Material Symbols Rounded"
            font.pixelSize: 22
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            Behavior on color { ColorAnimation { duration: 150 } }
        }
        HoverHandler { cursorShape: root.muteEnabled ? Qt.PointingHandCursor : Qt.ArrowCursor }
    }

    // Right-side: label row + slider track
    Item {
        anchors.left: iconButton.right
        anchors.leftMargin: 10
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.bottom: parent.bottom

        // Top: label + percent
        Item {
            id: labelRow
            anchors.top: parent.top
            anchors.topMargin: 6
            anchors.left: parent.left
            anchors.right: parent.right
            height: labelTxt.implicitHeight

            Text {
                id: labelTxt
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                text: root.label
                color: root.tok.ink
                font.family: root.tok.ui
                font.pixelSize: 13
                font.weight: Font.Medium
            }

            Text {
                id: percentTxt
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                text: root.muted ? "Muted" : Math.round(slider.value) + "%"
                color: root.muted ? root.tok.inkMuted : root.tok.inkDim
                font.family: root.tok.mono
                font.pixelSize: 12
                font.weight: Font.Medium
            }
        }

        // Bottom: track slider
        QQC2.Slider {
            id: slider
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 6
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
                height: 6
                radius: 3
                color: root.tok.tint10

                Rectangle {
                    width: slider.visualPosition * parent.width
                    height: parent.height
                    radius: parent.radius
                    color: root.muted ? root.tok.inkMuted : root.tok.bone
                    Behavior on color { ColorAnimation { duration: 150 } }
                }
            }

            handle: Rectangle {
                x: slider.leftPadding + slider.visualPosition * (slider.availableWidth - width)
                y: slider.topPadding + slider.availableHeight / 2 - height / 2
                width: 16
                height: 16
                radius: 8
                color: root.tok.bone
                border.width: 2
                border.color: root.tok.paperLift
                scale: slider.pressed ? 1.25 : slider.hovered ? 1.12 : 1.0
                Behavior on scale { NumberAnimation { duration: 100; easing.type: Easing.OutCubic } }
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
}
