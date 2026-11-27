import QtQuick
import QtQuick.Controls as QQC2

Item {
    id: root

    property var tok
    required property string label
    required property string detail
    required property string glyph
    required property string kind
    property bool connected: false
    property bool radioOn: false
    property bool available: true
    property int strength: 0

    signal selected()
    signal toggleRequested()

    readonly property int litBars: !root.connected || !root.radioOn || root.strength <= 0
        ? 0 : Math.max(1, Math.min(4, Math.ceil((root.strength / 100) * 4)))

    implicitHeight: 60
    opacity: available ? 1 : 0.52
    scale: body.down || radioBtn.down ? 0.985 : 1
    transformOrigin: Item.Center
    Behavior on scale { NumberAnimation { duration: 90; easing.type: Easing.OutQuad } }

    Rectangle {
        id: plate
        anchors.fill: parent
        radius: 9
        color: root.connected ? root.tok.bone : body.hovered ? root.tok.tint10 : root.tok.paperLift
        border.width: 1
        border.color: root.connected ? root.tok.bone : root.tok.lineSoft

        Behavior on color { ColorAnimation { duration: 110 } }
        Behavior on border.color { ColorAnimation { duration: 110 } }
    }

    // Main body -> opens detail page (Wi-Fi networks / Bluetooth devices)
    QQC2.AbstractButton {
        id: body
        anchors.left: parent.left
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        anchors.right: radioBtn.left
        hoverEnabled: true
        enabled: root.available
        onClicked: root.selected()
        background: Item {}

        contentItem: Item {
            Text {
                id: icon
                anchors.left: parent.left
                anchors.leftMargin: 12
                anchors.verticalCenter: parent.verticalCenter
                width: 22
                height: 22
                text: root.glyph
                color: root.connected ? root.tok.inkOnBone : (root.radioOn ? root.tok.ink : root.tok.inkDim)
                font.family: "Material Symbols Rounded"
                font.pixelSize: 20
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                Behavior on color { ColorAnimation { duration: 110 } }
            }

            Column {
                anchors.left: icon.right
                anchors.leftMargin: 10
                anchors.right: parent.right
                anchors.rightMargin: 4
                anchors.verticalCenter: parent.verticalCenter
                spacing: 2

                Text {
                    width: parent.width
                    text: root.label
                    color: root.connected ? root.tok.inkOnBone : root.tok.ink
                    font.family: root.tok.ui
                    font.pixelSize: 14
                    font.weight: Font.DemiBold
                    elide: Text.ElideRight
                    Behavior on color { ColorAnimation { duration: 110 } }
                }

                Text {
                    width: parent.width
                    text: root.detail
                    color: root.connected ? root.tok.inkOnBoneDim : root.tok.inkMuted
                    font.family: root.tok.ui
                    font.pixelSize: 12
                    elide: Text.ElideRight
                    Behavior on color { ColorAnimation { duration: 110 } }
                }
            }
        }

        HoverHandler { cursorShape: root.available ? Qt.PointingHandCursor : Qt.ArrowCursor }
    }

    // Right-side radio toggle button (signal bars / dot + subtle pill on hover)
    QQC2.AbstractButton {
        id: radioBtn
        anchors.right: parent.right
        anchors.rightMargin: 6
        anchors.verticalCenter: parent.verticalCenter
        width: 34
        height: 44
        hoverEnabled: true
        enabled: root.available
        onClicked: root.toggleRequested()

        background: Rectangle {
            radius: 7
            color: radioBtn.down
                ? (root.connected ? root.tok.lineOnBone : root.tok.tint16)
                : radioBtn.hovered
                    ? (root.connected ? Qt.rgba(root.tok.inkOnBone.r, root.tok.inkOnBone.g, root.tok.inkOnBone.b, 0.12) : root.tok.tint10)
                    : "transparent"
            Behavior on color { ColorAnimation { duration: 90 } }
        }

        contentItem: Item {
            // Signal bars for connected Wi-Fi
            Row {
                visible: root.kind === "wifi" && root.connected
                anchors.centerIn: parent
                spacing: 2
                Repeater {
                    model: 4
                    delegate: Rectangle {
                        required property int index
                        anchors.bottom: parent ? parent.bottom : undefined
                        width: 3
                        height: 4 + index * 3
                        radius: 1.5
                        color: (index < root.litBars)
                            ? root.tok.inkOnBone
                            : root.tok.lineOnBone
                    }
                }
            }

            // Radio dot when not connected or Bluetooth
            Rectangle {
                visible: root.kind !== "wifi" || !root.connected
                anchors.centerIn: parent
                width: 9
                height: 9
                radius: 4.5
                color: root.connected ? root.tok.inkOnBone
                     : root.radioOn ? root.tok.sun
                     : root.tok.lineSoft
            }
        }

        HoverHandler { cursorShape: Qt.PointingHandCursor }
    }
}
