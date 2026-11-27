import QtQuick
import org.kde.kirigami as Kirigami

Item {
    id: compactRoot
    property var plasmoidItem: null

    implicitWidth: Kirigami.Units.iconSizes.smallMedium + 8
    implicitHeight: Kirigami.Units.iconSizes.smallMedium + 8

    Rectangle {
        anchors.fill: parent
        radius: 6
        color: mouseArea.containsMouse ? Qt.rgba(1, 1, 1, 0.12) : "transparent"
        Behavior on color { ColorAnimation { duration: 150 } }
    }

    Kirigami.Icon {
        anchors.centerIn: parent
        width: Kirigami.Units.iconSizes.smallMedium
        height: Kirigami.Units.iconSizes.smallMedium
        source: "equalizer"
        fallback: "configure"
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
