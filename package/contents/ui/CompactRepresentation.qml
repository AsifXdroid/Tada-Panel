import QtQuick
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami

Item {
    id: compactRoot
    property var plasmoidItem: null

    readonly property bool caffeineOn: plasmoidItem ? plasmoidItem.caffeineEnabled : false

    implicitWidth: Kirigami.Units.iconSizes.smallMedium + 8
    implicitHeight: Kirigami.Units.iconSizes.smallMedium + 8

    Rectangle {
        anchors.fill: parent
        radius: 6
        color: mouseArea.containsMouse ? Qt.rgba(1, 1, 1, 0.12) : "transparent"
        Behavior on color { ColorAnimation { duration: 150 } }
    }

    Text {
        anchors.centerIn: parent
        text: "tune"
        color: Qt.rgba(1, 1, 1, 0.82)
        font.family: "Material Symbols Rounded"
        font.pixelSize: Kirigami.Units.iconSizes.smallMedium - 2
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    // Caffeine indicator dot
    Rectangle {
        visible: compactRoot.caffeineOn
        anchors.top: parent.top
        anchors.right: parent.right
        anchors.topMargin: 3
        anchors.rightMargin: 3
        width: 7
        height: 7
        radius: 3.5
        color: "#a1c9fd"
        border.width: 1.5
        border.color: "#1a1b1e"
    }

    MouseArea {
        id: mouseArea
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: {
            if (compactRoot.plasmoidItem) {
                compactRoot.plasmoidItem.expanded = !compactRoot.plasmoidItem.expanded;
            }
        }
    }
}
