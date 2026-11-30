import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2

Item {
    id: popupContent
    property var plasmoidItem: null

    property string currentPage: "controls" // "controls" | "wifi" | "bluetooth"

    implicitWidth: 440
    implicitHeight: mainCol.implicitHeight + 32
    Layout.minimumWidth: 420
    Layout.preferredWidth: 440
    Layout.minimumHeight: mainCol.implicitHeight + 32
    Layout.preferredHeight: mainCol.implicitHeight + 32

    // Live Ryoku Token system (reads ~/.cache/ryoku/colors.json via plasmoidItem.colors)
    QtObject {
        id: tok

        readonly property var c: (popupContent.plasmoidItem && popupContent.plasmoidItem.colors) ? popupContent.plasmoidItem.colors : ({})
        function role(k, fallback) {
            return (c && typeof c[k] === "string" && c[k].length > 0) ? c[k] : fallback;
        }

        readonly property color paper: role("surface", "#111418")
        readonly property color paperLift: role("surfaceContainerLow", "#191c20")
        readonly property color ink: role("onSurface", "#e1e2e8")
        readonly property color inkDim: role("onSurfaceVariant", "#c3c6cf")
        readonly property color inkMuted: Qt.rgba(inkDim.r, inkDim.g, inkDim.b, 0.88)
        readonly property color inkFaint: Qt.rgba(inkDim.r, inkDim.g, inkDim.b, 0.68)

        readonly property color bone: role("inverseSurface", "#e1e2e8")
        readonly property color inkOnBone: role("inverseOnSurface", "#2e3135")
        readonly property color inkOnBoneDim: Qt.rgba(inkOnBone.r, inkOnBone.g, inkOnBone.b, 0.62)
        readonly property color lineOnBone: Qt.rgba(inkOnBone.r, inkOnBone.g, inkOnBone.b, 0.26)

        readonly property color primaryContainer: role("primaryContainer", "#1b4975")
        readonly property color onPrimaryContainer: role("onPrimaryContainer", "#d2e4ff")
        readonly property color secondary: role("secondary", "#bbc7db")
        readonly property color tertiary: role("tertiary", "#d7bee4")

        readonly property color sun: role("primary", "#a1c9fd")
        readonly property color alert: "#e2342a"

        readonly property color line: Qt.rgba(ink.r, ink.g, ink.b, 0.26)
        readonly property color lineSoft: Qt.rgba(ink.r, ink.g, ink.b, 0.13)
        readonly property color tint5: Qt.rgba(ink.r, ink.g, ink.b, 0.05)
        readonly property color tint10: Qt.rgba(ink.r, ink.g, ink.b, 0.10)
        readonly property color tint16: Qt.rgba(ink.r, ink.g, ink.b, 0.16)

        readonly property string display: "Fraunces"
        readonly property string ui: "Space Grotesk"
        readonly property string mono: "SpaceMono Nerd Font"
    }

    // Convenience state getters
    readonly property string userName: plasmoidItem ? plasmoidItem.userName : "Asif"
    readonly property string hostName: plasmoidItem ? plasmoidItem.hostName : "arch"
    readonly property int uptimeSec: plasmoidItem ? plasmoidItem.uptimeSec : 0
    readonly property string loadAvg: plasmoidItem ? plasmoidItem.loadAvg : "0.00"
    readonly property int cpuVal: plasmoidItem ? plasmoidItem.cpuVal : 15
    readonly property var cpuHistory: plasmoidItem ? plasmoidItem.cpuHistory : [10, 14, 18, 12, 16]
    readonly property string cpuGhz: plasmoidItem ? plasmoidItem.cpuGhz : "1.20"
    readonly property int cpuTemp: plasmoidItem ? plasmoidItem.cpuTemp : 50
    readonly property int memPct: plasmoidItem ? plasmoidItem.memPct : 40
    readonly property string memUsed: plasmoidItem ? plasmoidItem.memUsed : "4.5"
    readonly property string memTotal: plasmoidItem ? plasmoidItem.memTotal : "11.4"
    readonly property int batPct: plasmoidItem ? plasmoidItem.batPct : 80
    readonly property string batStatus: plasmoidItem ? plasmoidItem.batStatus : "AC"
    readonly property bool batCharging: plasmoidItem ? plasmoidItem.batCharging : false

    property string connectingSsid: ""
    property string selectedSsidForPassword: ""
    property string enteredPassword: ""

    readonly property int volVal: plasmoidItem ? plasmoidItem.volVal : 100
    readonly property bool volMuted: plasmoidItem ? plasmoidItem.volMuted : false
    readonly property int briVal: plasmoidItem ? plasmoidItem.briVal : 100

    readonly property bool wifiRadio: plasmoidItem ? plasmoidItem.wifiRadio : true
    readonly property string wifiSsid: plasmoidItem ? plasmoidItem.wifiSsid : ""
    readonly property int wifiSig: plasmoidItem ? plasmoidItem.wifiSig : 0
    readonly property bool btEnabled: plasmoidItem ? plasmoidItem.btEnabled : true
    readonly property string btDev: plasmoidItem ? plasmoidItem.btDev : ""
    readonly property bool nightLightEnabled: plasmoidItem ? plasmoidItem.nightLightEnabled : false
    readonly property bool caffeineEnabled: plasmoidItem ? plasmoidItem.caffeineEnabled : false
    property bool dndEnabled: plasmoidItem ? plasmoidItem.dndEnabled : false
    readonly property string powerProfile: plasmoidItem ? plasmoidItem.powerProfile : "balanced"

    readonly property var wifiNetworks: plasmoidItem ? plasmoidItem.wifiNetworks : []
    readonly property var btDevices: plasmoidItem ? plasmoidItem.btDevices : []

    readonly property string mediaTitle: plasmoidItem ? plasmoidItem.mediaTitle : ""
    readonly property string mediaArtist: plasmoidItem ? plasmoidItem.mediaArtist : ""
    readonly property string mediaStatus: plasmoidItem ? plasmoidItem.mediaStatus : "Stopped"
    readonly property string mediaArt: plasmoidItem ? plasmoidItem.mediaArt : ""

    property date currentDate: new Date()
    Timer {
        interval: 10000
        running: true
        repeat: true
        onTriggered: popupContent.currentDate = new Date()
    }

    onCpuHistoryChanged: sparkline.requestPaint()

    function formatUptime(sec) {
        var mins = Math.max(0, Math.floor(sec / 60));
        if (mins < 60) return "Up " + mins + "m";
        var hrs = Math.floor(mins / 60);
        if (hrs < 24) return "Up " + hrs + "h " + (mins % 60) + "m";
        return "Up " + Math.floor(hrs / 24) + "d " + (hrs % 24) + "h";
    }

    function tempColor(t) {
        if (t < 60) return tok.ink;
        if (t >= 85) return tok.alert;
        return tok.sun;
    }

    function execCmd(cmd) {
        if (plasmoidItem) plasmoidItem.execCmd(cmd);
    }

    function closePopup() {
        popupContent.currentPage = "controls";
        if (plasmoidItem) plasmoidItem.expanded = false;
    }

    function openWifiPage() {
        popupContent.currentPage = "wifi";
        if (plasmoidItem) plasmoidItem.refreshWifiList();
    }

    function openBtPage() {
        popupContent.currentPage = "bluetooth";
        if (plasmoidItem) plasmoidItem.refreshBtList();
    }

    function setVolume(val) {
        if (plasmoidItem) plasmoidItem.setVolume(val);
    }

    function setBrightness(val) {
        if (plasmoidItem) plasmoidItem.setBrightness(val);
    }

    // Outer Card Frame (Ryoku SidebarFrame)
    Rectangle {
        anchors.fill: parent
        radius: 14
        color: Qt.rgba(tok.paper.r, tok.paper.g, tok.paper.b, 0.96)
        border.width: 1
        border.color: tok.lineSoft

        ColumnLayout {
            id: mainCol
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: 16
            anchors.bottomMargin: 16
            spacing: 12

            // 1. SidebarChrome Header
            RowLayout {
                Layout.fillWidth: true
                spacing: 6

                CornerButton {
                    visible: popupContent.currentPage !== "controls"
                    tok: tok
                    glyph: "arrow_back"
                    subtle: true
                    onClicked: popupContent.currentPage = "controls"
                }

                Text {
                    Layout.fillWidth: true
                    text: popupContent.currentPage === "wifi" ? "Wi-Fi Networks"
                        : popupContent.currentPage === "bluetooth" ? "Bluetooth Devices"
                        : "Controls"
                    color: tok.ink
                    font.family: tok.ui
                    font.pixelSize: 14
                    font.weight: Font.DemiBold
                }

                CornerButton {
                    tok: tok
                    glyph: "refresh"
                    subtle: true
                    onClicked: {
                        if (!popupContent.plasmoidItem) return;
                        if (popupContent.currentPage === "wifi") {
                            popupContent.plasmoidItem.execQuiet("nmcli dev wifi rescan");
                            popupContent.plasmoidItem.refreshWifiList();
                        } else if (popupContent.currentPage === "bluetooth") {
                            popupContent.plasmoidItem.execQuiet("bluetoothctl --timeout 4 scan on &");
                            popupContent.plasmoidItem.refreshBtList();
                        } else {
                            // Restart Plasma Shell — redraws desktop/panel without closing any apps, dynamically rebinding shortcut
                            popupContent.execCmd(
                                "systemctl --user restart plasma-plasmashell.service && sleep 3 && " +
                                "qdbus6 org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript " +
                                "'var ps = panels(); for (var i = 0; i < ps.length; i++) { " +
                                "var ws = ps[i].widgets(); for (var j = 0; j < ws.length; j++) { " +
                                "if (ws[j].type === \"org.tada.panel\") { ws[j].globalShortcut = \"Meta+Escape\"; } } }'"
                            );
                        }
                    }
                }
                CornerButton {
                    tok: tok
                    glyph: "tune"
                    subtle: true
                    onClicked: {
                        var p = popupContent.currentPage;
                        popupContent.closePopup();
                        if (p === "wifi") popupContent.execCmd("kcmshell6 kcm_networkmanagement &");
                        else if (p === "bluetooth") popupContent.execCmd("kcmshell6 kcm_bluetooth &");
                        else popupContent.execCmd("systemsettings &");
                    }
                }
                CornerButton {
                    tok: tok
                    glyph: "close"
                    subtle: true
                    onClicked: popupContent.closePopup()
                }
            }

            // =================================================================
            // PAGE 1: OVERVIEW ("controls")
            // =================================================================
            ColumnLayout {
                Layout.fillWidth: true
                visible: popupContent.currentPage === "controls"
                spacing: 12

                // 2. ControlsHero: Identity & Clock Row
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 10

                    Rectangle {
                        Layout.preferredWidth: 34
                        Layout.preferredHeight: 34
                        radius: 17
                        color: tok.primaryContainer

                        Text {
                            anchors.centerIn: parent
                            text: popupContent.userName.length > 0 ? popupContent.userName.slice(0, 1).toUpperCase() : "A"
                            color: tok.onPrimaryContainer
                            font.family: tok.ui
                            font.pixelSize: 14
                            font.weight: Font.DemiBold
                        }
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 2

                        Text {
                            Layout.fillWidth: true
                            text: popupContent.userName + "@" + popupContent.hostName
                            color: tok.ink
                            font.family: tok.ui
                            font.pixelSize: 15
                            font.weight: Font.Medium
                            elide: Text.ElideRight
                        }

                        Text {
                            Layout.fillWidth: true
                            text: popupContent.formatUptime(popupContent.uptimeSec) + " · Load " + popupContent.loadAvg
                            color: tok.inkMuted
                            font.family: tok.ui
                            font.pixelSize: 12
                            elide: Text.ElideRight
                        }
                    }

                    ColumnLayout {
                        spacing: 1
                        Layout.alignment: Qt.AlignRight | Qt.AlignVCenter

                        Text {
                            Layout.alignment: Qt.AlignRight
                            text: Qt.formatTime(popupContent.currentDate, "h:mm AP")
                            color: tok.ink
                            font.family: tok.display
                            font.pixelSize: 28
                            font.weight: Font.Light
                        }

                        Text {
                            Layout.alignment: Qt.AlignRight
                            text: Qt.formatDate(popupContent.currentDate, "ddd, MMM d")
                            color: tok.inkMuted
                            font.family: tok.mono
                            font.pixelSize: 10
                        }
                    }
                }

                // 3. ControlsHero: Vitals Card (CPU + Sparkline + Memory + Battery)
                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: vitalsRow.implicitHeight + 24
                    radius: 9
                    color: tok.paperLift
                    border.width: 1
                    border.color: tok.lineSoft

                    RowLayout {
                        id: vitalsRow
                        anchors.fill: parent
                        anchors.margins: 12
                        spacing: 14

                        ColumnLayout {
                            Layout.preferredWidth: 175
                            spacing: 6

                            RowLayout {
                                Layout.fillWidth: true
                                Text {
                                    text: "CPU"
                                    color: tok.inkMuted
                                    font.family: tok.mono
                                    font.pixelSize: 10
                                    font.letterSpacing: 1.4
                                    Layout.fillWidth: true
                                }

                                Rectangle {
                                    visible: popupContent.cpuTemp > 0
                                    implicitWidth: tempRow.implicitWidth + 10
                                    implicitHeight: 20
                                    radius: 5
                                    color: tok.tint5
                                    border.width: 1
                                    border.color: tok.lineSoft

                                    Row {
                                        id: tempRow
                                        anchors.centerIn: parent
                                        spacing: 4
                                        Rectangle {
                                            anchors.verticalCenter: parent.verticalCenter
                                            width: 5; height: 5; radius: 2.5
                                            color: popupContent.tempColor(popupContent.cpuTemp)
                                        }
                                        Text {
                                            text: popupContent.cpuTemp + "°C"
                                            color: popupContent.tempColor(popupContent.cpuTemp)
                                            font.family: tok.mono
                                            font.pixelSize: 10
                                        }
                                    }
                                }
                            }

                            RowLayout {
                                spacing: 8
                                Text {
                                    text: popupContent.cpuVal + "%"
                                    color: tok.ink
                                    font.family: tok.ui
                                    font.pixelSize: 30
                                    font.weight: Font.Light
                                }
                                Text {
                                    text: popupContent.cpuGhz + " GHz"
                                    color: tok.inkMuted
                                    font.family: tok.ui
                                    font.pixelSize: 12
                                    Layout.alignment: Qt.AlignBaseline
                                }
                            }

                            Canvas {
                                id: sparkline
                                Layout.fillWidth: true
                                Layout.preferredHeight: 30

                                onPaint: {
                                    var ctx = getContext("2d");
                                    ctx.clearRect(0, 0, width, height);
                                    var pts = popupContent.cpuHistory;
                                    if (!pts || pts.length < 2) return;

                                    var maxVal = 40;
                                    for (var j = 0; j < pts.length; j++) {
                                        if (pts[j] > maxVal) maxVal = pts[j];
                                    }

                                    var stepX = width / (pts.length - 1);
                                    function getY(idx) {
                                        var norm = Math.max(3, Math.min(maxVal, pts[idx])) / maxVal;
                                        return height - norm * (height - 8) - 4;
                                    }

                                    // Bezier smoothed spline curve
                                    ctx.beginPath();
                                    ctx.moveTo(0, getY(0));
                                    for (var i = 0; i < pts.length - 1; i++) {
                                        var x0 = i * stepX;
                                        var y0 = getY(i);
                                        var x1 = (i + 1) * stepX;
                                        var y1 = getY(i + 1);
                                        var cpX = (x0 + x1) / 2;
                                        ctx.bezierCurveTo(cpX, y0, cpX, y1, x1, y1);
                                    }
                                    ctx.lineCap = "round";
                                    ctx.lineJoin = "round";
                                    ctx.strokeStyle = tok.sun;
                                    ctx.lineWidth = 2.0;
                                    ctx.stroke();

                                    // Gradient fill under the curve
                                    ctx.lineTo(width, height);
                                    ctx.lineTo(0, height);
                                    ctx.closePath();
                                    var grad = ctx.createLinearGradient(0, 0, 0, height);
                                    grad.addColorStop(0, Qt.rgba(tok.sun.r, tok.sun.g, tok.sun.b, 0.28));
                                    grad.addColorStop(1, Qt.rgba(tok.sun.r, tok.sun.g, tok.sun.b, 0.01));
                                    ctx.fillStyle = grad;
                                    ctx.fill();
                                }
                            }
                        }

                        Rectangle {
                            Layout.preferredWidth: 1
                            Layout.fillHeight: true
                            color: tok.lineSoft
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 12

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 4
                                RowLayout {
                                    Layout.fillWidth: true
                                    Text {
                                        text: "MEMORY"
                                        color: tok.inkMuted
                                        font.family: tok.mono
                                        font.pixelSize: 10
                                        font.letterSpacing: 1.4
                                        Layout.fillWidth: true
                                    }
                                    Text {
                                        text: popupContent.memPct + "%"
                                        color: tok.ink
                                        font.family: tok.mono
                                        font.pixelSize: 11
                                        font.weight: Font.Medium
                                    }
                                }
                                Rectangle {
                                    Layout.fillWidth: true
                                    height: 5
                                    radius: 2.5
                                    color: tok.tint10
                                    Rectangle {
                                        width: parent.width * (Math.min(100, popupContent.memPct) / 100)
                                        height: parent.height
                                        radius: parent.radius
                                        color: tok.secondary
                                        Behavior on width { NumberAnimation { duration: 300; easing.type: Easing.OutCubic } }
                                    }
                                }
                                Text {
                                    text: popupContent.memUsed + " / " + popupContent.memTotal + " GB"
                                    color: tok.inkMuted
                                    font.family: tok.ui
                                    font.pixelSize: 11
                                }
                            }

                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: 4
                                    RowLayout {
                                        Layout.fillWidth: true
                                        Row {
                                            Layout.fillWidth: true
                                            spacing: 4
                                            Text {
                                                text: "BATTERY"
                                                color: tok.inkMuted
                                                font.family: tok.mono
                                                font.pixelSize: 10
                                                font.letterSpacing: 1.4
                                                anchors.verticalCenter: parent.verticalCenter
                                            }
                                            Text {
                                                visible: popupContent.batCharging
                                                text: "bolt"
                                                color: tok.sun
                                                font.family: "Material Symbols Rounded"
                                                font.pixelSize: 13
                                                anchors.verticalCenter: parent.verticalCenter
                                            }
                                        }
                                        Text {
                                            text: popupContent.batPct + "%"
                                            color: tok.ink
                                            font.family: tok.mono
                                            font.pixelSize: 11
                                            font.weight: Font.Medium
                                        }
                                    }
                                    Rectangle {
                                        Layout.fillWidth: true
                                        height: 5
                                        radius: 2.5
                                        color: tok.tint10
                                        Rectangle {
                                            width: parent.width * (Math.min(100, popupContent.batPct) / 100)
                                            height: parent.height
                                            radius: parent.radius
                                            color: popupContent.batCharging ? tok.sun : (popupContent.batPct <= 20 ? tok.alert : tok.tertiary)
                                            Behavior on width { NumberAnimation { duration: 300; easing.type: Easing.OutCubic } }
                                        }
                                    }
                                    Text {
                                        text: popupContent.batCharging ? "Charging" : popupContent.batStatus
                                        color: popupContent.batCharging ? tok.sun : tok.inkMuted
                                        font.family: tok.ui
                                        font.pixelSize: 11
                                    }
                                }
                        }
                    }
                }

                // 4. ControlsConnections (Body opens detail page, right pill toggles radio)
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8

                    ConnectionTile {
                        Layout.fillWidth: true
                        tok: tok
                        label: "Wi-Fi"
                        detail: !popupContent.wifiRadio ? "Radio off"
                            : popupContent.wifiSsid !== "" ? popupContent.wifiSsid + " · " + popupContent.wifiSig + "%"
                            : "Not connected"
                        glyph: popupContent.wifiRadio ? "wifi" : "wifi_off"
                        kind: "wifi"
                        connected: popupContent.wifiRadio && popupContent.wifiSsid !== ""
                        radioOn: popupContent.wifiRadio
                        strength: popupContent.wifiSig
                        onSelected: popupContent.openWifiPage()
                        onToggleRequested: {
                            var cmd = popupContent.wifiRadio ? "nmcli radio wifi off" : "nmcli radio wifi on";
                            popupContent.execCmd(cmd);
                        }
                    }

                    ConnectionTile {
                        Layout.fillWidth: true
                        tok: tok
                        label: "Bluetooth"
                        detail: !popupContent.btEnabled ? "Radio off"
                            : popupContent.btDev !== "" ? popupContent.btDev
                            : "On · Tap to view"
                        glyph: popupContent.btEnabled ? "bluetooth" : "bluetooth_disabled"
                        kind: "bluetooth"
                        connected: popupContent.btEnabled && popupContent.btDev !== ""
                        radioOn: popupContent.btEnabled
                        onSelected: popupContent.openBtPage()
                        onToggleRequested: {
                            var cmd = popupContent.btEnabled ? "bluetoothctl power off" : "bluetoothctl power on";
                            popupContent.execCmd(cmd);
                        }
                    }
                }

                // 5. PowerProfileControl (Segmented Pill)
                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: profileCol.implicitHeight + 20
                    radius: 9
                    color: tok.paperLift
                    border.width: 1
                    border.color: tok.lineSoft

                    ColumnLayout {
                        id: profileCol
                        anchors.fill: parent
                        anchors.margins: 10
                        spacing: 8

                        RowLayout {
                            Layout.fillWidth: true
                            Text {
                                text: "Power Profile"
                                color: tok.ink
                                font.family: tok.ui
                                font.pixelSize: 14
                                font.weight: Font.DemiBold
                                Layout.fillWidth: true
                            }
                            Text {
                                text: "SYSTEM POWER"
                                color: tok.inkMuted
                                font.family: tok.mono
                                font.pixelSize: 9
                                font.letterSpacing: 1.4
                            }
                        }

                        Rectangle {
                            Layout.fillWidth: true
                            height: 30
                            radius: 6
                            color: tok.tint5
                            border.width: 1
                            border.color: tok.lineSoft

                            RowLayout {
                                anchors.fill: parent
                                anchors.margins: 2
                                spacing: 2

                                Repeater {
                                    model: [
                                        { id: "power-saver", label: "Power Saver" },
                                        { id: "balanced", label: "Balanced" },
                                        { id: "performance", label: "Performance" }
                                    ]

                                    delegate: QQC2.AbstractButton {
                                        id: profBtn
                                        required property var modelData
                                        readonly property bool active: popupContent.powerProfile === modelData.id
                                        Layout.fillWidth: true
                                        Layout.fillHeight: true
                                        hoverEnabled: true
                                        onClicked: {
                                            if (popupContent.plasmoidItem) popupContent.plasmoidItem.powerProfile = modelData.id;
                                            popupContent.execCmd("powerprofilesctl set " + modelData.id);
                                        }

                                        background: Rectangle {
                                            radius: 4
                                            color: profBtn.active ? tok.bone : (profBtn.hovered ? tok.tint10 : "transparent")
                                            Behavior on color { ColorAnimation { duration: 110 } }
                                        }
                                        contentItem: Text {
                                            text: modelData.label
                                            color: profBtn.active ? tok.inkOnBone : tok.inkDim
                                            font.family: tok.ui
                                            font.pixelSize: 12
                                            font.weight: profBtn.active ? Font.DemiBold : Font.Medium
                                            horizontalAlignment: Text.AlignHCenter
                                            verticalAlignment: Text.AlignVCenter
                                        }
                                        HoverHandler { cursorShape: Qt.PointingHandCursor }
                                    }
                                }
                            }
                        }
                    }
                }

                // 6. ControlsMedia
                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: 64
                    radius: 9
                    color: tok.paperLift
                    border.width: 1
                    border.color: tok.lineSoft

                    RowLayout {
                        anchors.fill: parent
                        anchors.margins: 10
                        spacing: 10

                        Rectangle {
                            Layout.preferredWidth: 44
                            Layout.preferredHeight: 44
                            radius: 6
                            color: tok.tint10
                            clip: true

                            Image {
                                id: coverArt
                                anchors.fill: parent
                                source: popupContent.mediaArt
                                fillMode: Image.PreserveAspectCrop
                                visible: status === Image.Ready
                            }
                            Text {
                                anchors.centerIn: parent
                                visible: coverArt.status !== Image.Ready
                                text: "music_note"
                                color: tok.inkMuted
                                font.family: "Material Symbols Rounded"
                                font.pixelSize: 22
                            }
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 2

                            Text {
                                Layout.fillWidth: true
                                text: popupContent.mediaTitle !== "" ? popupContent.mediaTitle : "Nothing playing"
                                color: tok.ink
                                font.family: tok.ui
                                font.pixelSize: 14
                                font.weight: Font.DemiBold
                                elide: Text.ElideRight
                            }
                            Text {
                                Layout.fillWidth: true
                                text: popupContent.mediaArtist !== "" ? popupContent.mediaArtist : "Media controls appear when playing"
                                color: tok.inkMuted
                                font.family: tok.ui
                                font.pixelSize: 12
                                elide: Text.ElideRight
                            }
                        }

                        Row {
                            spacing: 4
                            CornerButton {
                                tok: tok
                                glyph: "skip_previous"
                                subtle: true
                                onClicked: popupContent.execCmd("playerctl previous")
                            }
                            CornerButton {
                                tok: tok
                                glyph: popupContent.mediaStatus === "Playing" ? "pause" : "play_arrow"
                                subtle: false
                                activeState: popupContent.mediaStatus === "Playing"
                                onClicked: popupContent.execCmd("playerctl play-pause")
                            }
                            CornerButton {
                                tok: tok
                                glyph: "skip_next"
                                subtle: true
                                onClicked: popupContent.execCmd("playerctl next")
                            }
                        }
                    }
                }

                // 7. ControlsLevels (Volume + Brightness LevelSliders)
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 10

                    LevelSlider {
                        Layout.fillWidth: true
                        tok: tok
                        label: "Volume"
                        glyph: popupContent.volMuted ? "volume_off" : "volume_up"
                        value: popupContent.volVal
                        fromVal: 0
                        muted: popupContent.volMuted
                        muteEnabled: true
                        onAdjusted: val => popupContent.setVolume(val)
                        onMuteRequested: popupContent.execCmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle")
                    }

                    LevelSlider {
                        Layout.fillWidth: true
                        tok: tok
                        label: "Brightness"
                        glyph: "brightness_6"
                        value: popupContent.briVal
                        fromVal: 5
                        muted: false
                        muteEnabled: false
                        onAdjusted: val => popupContent.setBrightness(val)
                    }
                }

                // 8. Quick Toggles Row (Caffeine, Night Light, Do Not Disturb)
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 6

                    QQC2.AbstractButton {
                        id: caffeineBtn
                        Layout.fillWidth: true
                        implicitHeight: 56
                        hoverEnabled: true
                        onClicked: {
                            var wasEnabled = popupContent.caffeineEnabled;
                            if (popupContent.plasmoidItem) popupContent.plasmoidItem.caffeineEnabled = !wasEnabled;
                            var cmd = wasEnabled
                                ? "pkill -f ryoku_caffeine_inhibit"
                                : "systemd-inhibit --what=idle:sleep --who='Tada Panel' --why='Caffeine mode' bash -c 'exec -a ryoku_caffeine_inhibit sleep infinity' >/dev/null 2>&1 &";
                            popupContent.execCmd(cmd);
                        }
                        background: Rectangle {
                            radius: 10
                            color: popupContent.caffeineEnabled ? tok.primaryContainer : (caffeineBtn.hovered ? tok.tint10 : tok.paperLift)
                            border.width: 1
                            border.color: popupContent.caffeineEnabled ? Qt.rgba(tok.sun.r, tok.sun.g, tok.sun.b, 0.4) : tok.lineSoft
                            Behavior on color { ColorAnimation { duration: 150 } }
                        }
                        contentItem: Column {
                            anchors.centerIn: parent
                            spacing: 5
                            Text {
                                anchors.horizontalCenter: parent.horizontalCenter
                                text: "coffee"
                                color: popupContent.caffeineEnabled ? tok.onPrimaryContainer : tok.inkDim
                                font.family: "Material Symbols Rounded"
                                font.pixelSize: 20
                                Behavior on color { ColorAnimation { duration: 150 } }
                            }
                            Text {
                                anchors.horizontalCenter: parent.horizontalCenter
                                text: "Caffeine"
                                color: popupContent.caffeineEnabled ? tok.onPrimaryContainer : tok.inkMuted
                                font.family: tok.ui
                                font.pixelSize: 11
                                font.weight: popupContent.caffeineEnabled ? Font.DemiBold : Font.Normal
                                Behavior on color { ColorAnimation { duration: 150 } }
                            }
                        }
                        HoverHandler { cursorShape: Qt.PointingHandCursor }
                    }

                    QQC2.AbstractButton {
                        id: nightBtn
                        Layout.fillWidth: true
                        implicitHeight: 56
                        hoverEnabled: true
                        onClicked: {
                            var nextState = !popupContent.nightLightEnabled;
                            if (popupContent.plasmoidItem) popupContent.plasmoidItem.nightLightEnabled = nextState;
                            popupContent.execCmd("kwriteconfig6 --file kwinrc --group NightColor --key Active " + nextState + " && qdbus6 org.kde.KWin /KWin reconfigure");
                        }
                        background: Rectangle {
                            radius: 10
                            color: popupContent.nightLightEnabled ? tok.primaryContainer : (nightBtn.hovered ? tok.tint10 : tok.paperLift)
                            border.width: 1
                            border.color: popupContent.nightLightEnabled ? Qt.rgba(tok.sun.r, tok.sun.g, tok.sun.b, 0.4) : tok.lineSoft
                            Behavior on color { ColorAnimation { duration: 150 } }
                        }
                        contentItem: Column {
                            anchors.centerIn: parent
                            spacing: 5
                            Text {
                                anchors.horizontalCenter: parent.horizontalCenter
                                text: popupContent.nightLightEnabled ? "bedtime" : "light_mode"
                                color: popupContent.nightLightEnabled ? tok.onPrimaryContainer : tok.inkDim
                                font.family: "Material Symbols Rounded"
                                font.pixelSize: 20
                                Behavior on color { ColorAnimation { duration: 150 } }
                            }
                            Text {
                                anchors.horizontalCenter: parent.horizontalCenter
                                text: "Night Light"
                                color: popupContent.nightLightEnabled ? tok.onPrimaryContainer : tok.inkMuted
                                font.family: tok.ui
                                font.pixelSize: 11
                                font.weight: popupContent.nightLightEnabled ? Font.DemiBold : Font.Normal
                                Behavior on color { ColorAnimation { duration: 150 } }
                            }
                        }
                        HoverHandler { cursorShape: Qt.PointingHandCursor }
                    }

                    QQC2.AbstractButton {
                        id: dndBtn
                        Layout.fillWidth: true
                        implicitHeight: 56
                        hoverEnabled: true
                        onClicked: {
                            if (popupContent.plasmoidItem) {
                                popupContent.plasmoidItem.dndEnabled = !popupContent.plasmoidItem.dndEnabled;
                            }
                            popupContent.execCmd("qdbus6 org.kde.kglobalaccel /component/plasmashell org.kde.kglobalaccel.Component.invokeShortcut \"toggle do not disturb\"");
                        }
                        background: Rectangle {
                            radius: 10
                            color: popupContent.dndEnabled ? tok.primaryContainer : (dndBtn.hovered ? tok.tint10 : tok.paperLift)
                            border.width: 1
                            border.color: popupContent.dndEnabled ? Qt.rgba(tok.sun.r, tok.sun.g, tok.sun.b, 0.4) : tok.lineSoft
                            Behavior on color { ColorAnimation { duration: 150 } }
                        }
                        contentItem: Column {
                            anchors.centerIn: parent
                            spacing: 5
                            Text {
                                anchors.horizontalCenter: parent.horizontalCenter
                                text: popupContent.dndEnabled ? "notifications_off" : "notifications"
                                color: popupContent.dndEnabled ? tok.onPrimaryContainer : tok.inkDim
                                font.family: "Material Symbols Rounded"
                                font.pixelSize: 20
                                Behavior on color { ColorAnimation { duration: 150 } }
                            }
                            Text {
                                anchors.horizontalCenter: parent.horizontalCenter
                                text: "DND"
                                color: popupContent.dndEnabled ? tok.onPrimaryContainer : tok.inkMuted
                                font.family: tok.ui
                                font.pixelSize: 11
                                font.weight: popupContent.dndEnabled ? Font.DemiBold : Font.Normal
                                Behavior on color { ColorAnimation { duration: 150 } }
                            }
                        }
                        HoverHandler { cursorShape: Qt.PointingHandCursor }
                    }
                }

                // 9. Grouped Power & Session Bar (Hold-to-confirm)
                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: 46
                    radius: 9
                    color: tok.paperLift
                    border.width: 1
                    border.color: tok.lineSoft

                    RowLayout {
                        anchors.fill: parent
                        anchors.margins: 3
                        spacing: 2

                        HoldButton {
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            tok: tok
                            grouped: true
                            glyph: "lock"
                            label: "Lock"
                            onHeld: {
                                popupContent.closePopup();
                                popupContent.execCmd("loginctl lock-session");
                            }
                        }
                        Rectangle { Layout.preferredWidth: 1; Layout.preferredHeight: 16; color: tok.lineSoft }
                        HoldButton {
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            tok: tok
                            grouped: true
                            glyph: "dark_mode"
                            label: "Sleep"
                            onHeld: {
                                popupContent.closePopup();
                                popupContent.execCmd("systemctl suspend");
                            }
                        }
                        Rectangle { Layout.preferredWidth: 1; Layout.preferredHeight: 16; color: tok.lineSoft }
                        HoldButton {
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            tok: tok
                            grouped: true
                            glyph: "logout"
                            label: "Logout"
                            onHeld: {
                                popupContent.closePopup();
                                popupContent.execCmd("qdbus6 org.kde.Shutdown /Shutdown logout");
                            }
                        }
                        Rectangle { Layout.preferredWidth: 1; Layout.preferredHeight: 16; color: tok.lineSoft }
                        HoldButton {
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            tok: tok
                            grouped: true
                            glyph: "restart_alt"
                            label: "Restart"
                            onHeld: {
                                popupContent.closePopup();
                                popupContent.execCmd("systemctl reboot");
                            }
                        }
                        Rectangle { Layout.preferredWidth: 1; Layout.preferredHeight: 16; color: tok.lineSoft }
                        HoldButton {
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            tok: tok
                            grouped: true
                            glyph: "power_settings_new"
                            label: "Power"
                            danger: true
                            onHeld: {
                                popupContent.closePopup();
                                popupContent.execCmd("systemctl poweroff");
                            }
                        }
                    }
                }
            }

            // =================================================================
            // PAGE 2: DETAILED WI-FI PAGE ("wifi")
            // =================================================================
            ColumnLayout {
                Layout.fillWidth: true
                visible: popupContent.currentPage === "wifi"
                spacing: 10

                // Radio Toggle Card
                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: 52
                    radius: 9
                    color: popupContent.wifiRadio ? tok.bone : tok.paperLift
                    border.width: 1
                    border.color: popupContent.wifiRadio ? tok.bone : tok.lineSoft

                    RowLayout {
                        anchors.fill: parent
                        anchors.margins: 12
                        spacing: 10

                        Text {
                            text: popupContent.wifiRadio ? "wifi" : "wifi_off"
                            color: popupContent.wifiRadio ? tok.inkOnBone : tok.inkDim
                            font.family: "Material Symbols Rounded"
                            font.pixelSize: 20
                        }
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 1
                            Text {
                                text: popupContent.wifiRadio ? "Wi-Fi Enabled" : "Wi-Fi Disabled"
                                color: popupContent.wifiRadio ? tok.inkOnBone : tok.ink
                                font.family: tok.ui
                                font.pixelSize: 14
                                font.weight: Font.DemiBold
                            }
                            Text {
                                text: popupContent.wifiSsid !== "" ? "Connected to " + popupContent.wifiSsid : "Tap to toggle radio"
                                color: popupContent.wifiRadio ? tok.inkOnBoneDim : tok.inkMuted
                                font.family: tok.ui
                                font.pixelSize: 11
                            }
                        }
                    }
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            var cmd = popupContent.wifiRadio ? "nmcli radio wifi off" : "nmcli radio wifi on";
                            popupContent.execCmd(cmd);
                            if (popupContent.plasmoidItem) popupContent.plasmoidItem.refreshWifiList();
                        }
                    }
                }

                // Connecting Status Banner
                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: 34
                    radius: 7
                    color: tok.tint10
                    border.width: 1
                    border.color: tok.lineSoft
                    visible: popupContent.connectingSsid !== ""

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 10
                        anchors.rightMargin: 10
                        spacing: 8

                        Text {
                            text: "sync"
                            color: tok.sun
                            font.family: "Material Symbols Rounded"
                            font.pixelSize: 16
                            RotationAnimation on rotation {
                                from: 0; to: 360; duration: 1000; loops: Animation.Infinite; running: popupContent.connectingSsid !== ""
                            }
                        }
                        Text {
                            Layout.fillWidth: true
                            text: "Connecting to " + popupContent.connectingSsid + "…"
                            color: tok.ink
                            font.family: tok.ui
                            font.pixelSize: 12
                        }
                        Text {
                            text: "Cancel"
                            color: tok.inkMuted
                            font.family: tok.ui
                            font.pixelSize: 11
                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: popupContent.connectingSsid = ""
                            }
                        }
                    }
                }

                // Networks List
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 320
                    radius: 9
                    color: tok.paperLift
                    border.width: 1
                    border.color: tok.lineSoft
                    clip: true

                    ListView {
                        anchors.fill: parent
                        anchors.margins: 6
                        spacing: 4
                        clip: true
                        model: popupContent.wifiNetworks

                        delegate: Rectangle {
                            id: wifiDelegate
                            required property var modelData
                            readonly property bool isSelectedForPassword: popupContent.selectedSsidForPassword === modelData.ssid
                            width: ListView.view.width
                            implicitHeight: isSelectedForPassword ? 90 : 46
                            radius: 7
                            color: modelData.active ? tok.tint16 : (wifiHeaderBtn.hovered ? tok.tint10 : "transparent")
                            border.width: modelData.active ? 1 : 0
                            border.color: tok.lineSoft
                            Behavior on implicitHeight { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }

                            ColumnLayout {
                                anchors.fill: parent
                                anchors.margins: 6
                                spacing: 6

                                QQC2.AbstractButton {
                                    id: wifiHeaderBtn
                                    Layout.fillWidth: true
                                    Layout.preferredHeight: 34
                                    hoverEnabled: true
                                    background: Item {}
                                    contentItem: RowLayout {
                                        anchors.fill: parent
                                        spacing: 8

                                        Text {
                                            text: modelData.active ? "check_circle" : (modelData.secured ? "wifi_lock" : "wifi")
                                            color: modelData.active ? tok.sun : (modelData.secured ? tok.inkDim : tok.inkMuted)
                                            font.family: "Material Symbols Rounded"
                                            font.pixelSize: 18
                                        }

                                        ColumnLayout {
                                            Layout.fillWidth: true
                                            spacing: 1
                                            Text {
                                                Layout.fillWidth: true
                                                text: modelData.ssid
                                                color: tok.ink
                                                font.family: tok.ui
                                                font.pixelSize: 13
                                                font.weight: modelData.active ? Font.DemiBold : Font.Medium
                                                elide: Text.ElideRight
                                            }
                                            Text {
                                                text: modelData.active ? ("Connected · " + (modelData.sec || "Open"))
                                                    : modelData.saved ? ("Saved · " + (modelData.sec || "Open"))
                                                    : (modelData.secured ? "Secured · Tap to connect" : "Open network · Tap to connect")
                                                color: modelData.active ? tok.sun : tok.inkMuted
                                                font.family: tok.ui
                                                font.pixelSize: 11
                                            }
                                        }

                                        Text {
                                            text: modelData.signal + "%"
                                            color: tok.inkMuted
                                            font.family: tok.mono
                                            font.pixelSize: 11
                                        }
                                    }
                                    onClicked: {
                                        if (modelData.active) return;
                                        if (modelData.saved || !modelData.secured) {
                                            popupContent.connectingSsid = modelData.ssid;
                                            popupContent.execCmd("nmcli dev wifi connect \"" + modelData.ssid + "\"");
                                            if (popupContent.plasmoidItem) popupContent.plasmoidItem.refreshWifiList();
                                        } else {
                                            popupContent.selectedSsidForPassword = (popupContent.selectedSsidForPassword === modelData.ssid ? "" : modelData.ssid);
                                        }
                                    }
                                    HoverHandler { cursorShape: Qt.PointingHandCursor }
                                }

                                // Inline Password Input Row
                                RowLayout {
                                    Layout.fillWidth: true
                                    Layout.preferredHeight: 32
                                    visible: wifiDelegate.isSelectedForPassword
                                    spacing: 6

                                    QQC2.TextField {
                                        id: pwdInput
                                        Layout.fillWidth: true
                                        Layout.preferredHeight: 30
                                        placeholderText: "Enter password…"
                                        echoMode: TextInput.Password
                                        font.family: tok.ui
                                        font.pixelSize: 12
                                        color: tok.ink
                                        selectByMouse: true
                                        background: Rectangle {
                                            radius: 6
                                            color: tok.tint10
                                            border.width: 1
                                            border.color: pwdInput.activeFocus ? tok.sun : tok.lineSoft
                                        }
                                        onAccepted: submitBtn.clicked()
                                    }

                                    QQC2.AbstractButton {
                                        id: submitBtn
                                        Layout.preferredHeight: 30
                                        Layout.preferredWidth: 70
                                        hoverEnabled: true
                                        background: Rectangle {
                                            radius: 6
                                            color: submitBtn.down ? tok.sun : (submitBtn.hovered ? tok.bone : tok.tint16)
                                        }
                                        contentItem: Text {
                                            text: "Connect"
                                            color: submitBtn.hovered ? tok.inkOnBone : tok.ink
                                            font.family: tok.ui
                                            font.pixelSize: 12
                                            font.weight: Font.DemiBold
                                            horizontalAlignment: Text.AlignHCenter
                                            verticalAlignment: Text.AlignVCenter
                                        }
                                        onClicked: {
                                            if (pwdInput.text.length > 0) {
                                                popupContent.connectingSsid = modelData.ssid;
                                                popupContent.execCmd("nmcli dev wifi connect \"" + modelData.ssid + "\" password \"" + pwdInput.text + "\"");
                                                popupContent.selectedSsidForPassword = "";
                                                if (popupContent.plasmoidItem) popupContent.plasmoidItem.refreshWifiList();
                                            }
                                        }
                                        HoverHandler { cursorShape: Qt.PointingHandCursor }
                                    }
                                }
                            }
                        }

                        Text {
                            anchors.centerIn: parent
                            visible: popupContent.wifiNetworks.length === 0
                            text: popupContent.wifiRadio ? "Scanning for networks…" : "Wi-Fi is turned off"
                            color: tok.inkMuted
                            font.family: tok.ui
                            font.pixelSize: 13
                        }
                    }
                }

                // Wi-Fi Quick Settings Shortcut
                QQC2.AbstractButton {
                    Layout.fillWidth: true
                    implicitHeight: 34
                    hoverEnabled: true
                    onClicked: {
                        popupContent.closePopup();
                        popupContent.execCmd("kcmshell6 kcm_networkmanagement &");
                    }
                    background: Rectangle {
                        radius: 7
                        color: parent.hovered ? tok.tint10 : tok.tint5
                        border.width: 1
                        border.color: tok.lineSoft
                    }
                    contentItem: Row {
                        anchors.centerIn: parent
                        spacing: 6
                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: "settings"
                            color: tok.inkDim
                            font.family: "Material Symbols Rounded"
                            font.pixelSize: 15
                        }
                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: "More Network Settings…"
                            color: tok.ink
                            font.family: tok.ui
                            font.pixelSize: 12
                        }
                    }
                    HoverHandler { cursorShape: Qt.PointingHandCursor }
                }
            }

            // =================================================================
            // PAGE 3: DETAILED BLUETOOTH PAGE ("bluetooth")
            // =================================================================
            ColumnLayout {
                Layout.fillWidth: true
                visible: popupContent.currentPage === "bluetooth"
                spacing: 10

                // Bluetooth Radio Card
                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: 52
                    radius: 9
                    color: popupContent.btEnabled ? tok.bone : tok.paperLift
                    border.width: 1
                    border.color: popupContent.btEnabled ? tok.bone : tok.lineSoft

                    RowLayout {
                        anchors.fill: parent
                        anchors.margins: 12
                        spacing: 10

                        Text {
                            text: popupContent.btEnabled ? "bluetooth" : "bluetooth_disabled"
                            color: popupContent.btEnabled ? tok.inkOnBone : tok.inkDim
                            font.family: "Material Symbols Rounded"
                            font.pixelSize: 20
                        }
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 1
                            Text {
                                text: popupContent.btEnabled ? "Bluetooth Enabled" : "Bluetooth Disabled"
                                color: popupContent.btEnabled ? tok.inkOnBone : tok.ink
                                font.family: tok.ui
                                font.pixelSize: 14
                                font.weight: Font.DemiBold
                            }
                            Text {
                                text: popupContent.btDev !== "" ? "Connected to " + popupContent.btDev : "Tap to toggle radio"
                                color: popupContent.btEnabled ? tok.inkOnBoneDim : tok.inkMuted
                                font.family: tok.ui
                                font.pixelSize: 11
                            }
                        }
                    }
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            var cmd = popupContent.btEnabled ? "bluetoothctl power off" : "bluetoothctl power on";
                            popupContent.execCmd(cmd);
                            if (popupContent.plasmoidItem) popupContent.plasmoidItem.refreshBtList();
                        }
                    }
                }

                // Paired Devices List
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 320
                    radius: 9
                    color: tok.paperLift
                    border.width: 1
                    border.color: tok.lineSoft
                    clip: true

                    ListView {
                        anchors.fill: parent
                        anchors.margins: 6
                        spacing: 4
                        clip: true
                        model: popupContent.btDevices

                        delegate: QQC2.AbstractButton {
                            id: btItemBtn
                            required property var modelData
                            width: ListView.view.width
                            height: 46
                            hoverEnabled: true
                            onClicked: {
                                var action = modelData.connected ? "disconnect" : "connect";
                                popupContent.execCmd("bluetoothctl " + action + " " + modelData.mac);
                                if (popupContent.plasmoidItem) popupContent.plasmoidItem.refreshBtList();
                            }

                            background: Rectangle {
                                radius: 7
                                color: modelData.connected ? tok.tint16 : (btItemBtn.hovered ? tok.tint10 : "transparent")
                                border.width: modelData.connected ? 1 : 0
                                border.color: tok.lineSoft
                            }

                            contentItem: RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: 10
                                anchors.rightMargin: 10
                                spacing: 10

                                Text {
                                    text: modelData.glyph || (modelData.connected ? "bluetooth_connected" : "bluetooth")
                                    color: modelData.connected ? tok.sun : tok.inkDim
                                    font.family: "Material Symbols Rounded"
                                    font.pixelSize: 19
                                }
                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: 1
                                    Text {
                                        Layout.fillWidth: true
                                        text: modelData.name
                                        color: tok.ink
                                        font.family: tok.ui
                                        font.pixelSize: 13
                                        font.weight: modelData.connected ? Font.DemiBold : Font.Medium
                                        elide: Text.ElideRight
                                    }
                                    Text {
                                        text: modelData.connected ? "Connected · Tap to disconnect" : "Paired · Tap to connect"
                                        color: modelData.connected ? tok.sun : tok.inkMuted
                                        font.family: tok.ui
                                        font.pixelSize: 11
                                    }
                                }

                                Rectangle {
                                    width: 7; height: 7; radius: 3.5
                                    color: modelData.connected ? tok.sun : tok.tint16
                                }
                            }
                            HoverHandler { cursorShape: Qt.PointingHandCursor }
                        }

                        Text {
                            anchors.centerIn: parent
                            visible: popupContent.btDevices.length === 0
                            text: popupContent.btEnabled ? "No paired devices found" : "Bluetooth is turned off"
                            color: tok.inkMuted
                            font.family: tok.ui
                            font.pixelSize: 13
                        }
                    }
                }

                // Bluetooth Quick Settings Shortcut
                QQC2.AbstractButton {
                    Layout.fillWidth: true
                    implicitHeight: 34
                    hoverEnabled: true
                    onClicked: {
                        popupContent.closePopup();
                        popupContent.execCmd("kcmshell6 kcm_bluetooth &");
                    }
                    background: Rectangle {
                        radius: 7
                        color: parent.hovered ? tok.tint10 : tok.tint5
                        border.width: 1
                        border.color: tok.lineSoft
                    }
                    contentItem: Row {
                        anchors.centerIn: parent
                        spacing: 6
                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: "bluetooth_searching"
                            color: tok.inkDim
                            font.family: "Material Symbols Rounded"
                            font.pixelSize: 15
                        }
                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: "Pair New Device / Bluetooth Settings…"
                            color: tok.ink
                            font.family: tok.ui
                            font.pixelSize: 12
                        }
                    }
                    HoverHandler { cursorShape: Qt.PointingHandCursor }
                }
            }
        }
    }
}
