import QtQuick
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore

PlasmoidItem {
    id: root

    Plasmoid.icon: "equalizer"
    Plasmoid.status: PlasmaCore.Types.ActiveStatus
    toolTipMainText: "Tada Panel"
    toolTipSubText: "System vitals, connections, media & power"

    // Identity & Vitals
    property string userName: "Asif"
    property string hostName: "arch"
    property int uptimeSec: 0
    property string loadAvg: "0.00"
    property int cpuVal: 15
    property var cpuHistory: [12, 14, 15, 13, 16, 18, 15, 14, 17, 15]
    property string cpuGhz: "1.20"
    property int cpuTemp: 50
    property int memPct: 40
    property string memUsed: "4.5"
    property string memTotal: "11.4"
    property int batPct: 80
    property string batStatus: "Not charging"
    property bool batCharging: false

    // Audio & Brightness
    property int volVal: 100
    property bool volMuted: false
    property int briVal: 100

    // Connections & Power Profile
    property bool wifiRadio: true
    property string wifiSsid: ""
    property int wifiSig: 0
    property bool btEnabled: true
    property string btDev: ""
    property bool nightLightEnabled: false
    property bool caffeineEnabled: false
    property bool dndEnabled: false
    property string powerProfile: "balanced"

    // Detailed lists
    property var wifiNetworks: []
    property var btDevices: []

    // Media
    property string mediaTitle: ""
    property string mediaArtist: ""
    property string mediaStatus: "Stopped"
    property string mediaArt: ""

    // Live Ryoku Material You palette from ~/.cache/ryoku/colors.json
    property var colors: ({})

    Exec {
        id: execRunner
    }

    property int pendingVol: 100
    property int pendingBri: 100

    Timer {
        id: volDebounce
        interval: 45
        repeat: false
        onTriggered: {
            execRunner.run("wpctl set-volume @DEFAULT_AUDIO_SINK@ " + (root.pendingVol / 100).toFixed(2), null);
        }
    }

    Timer {
        id: briDebounce
        interval: 45
        repeat: false
        onTriggered: {
            execRunner.run("brightnessctl set " + root.pendingBri + "%", null);
        }
    }

    function setVolume(val) {
        root.volVal = val;
        root.pendingVol = val;
        volDebounce.restart();
    }

    function setBrightness(val) {
        root.briVal = val;
        root.pendingBri = val;
        briDebounce.restart();
    }

    function execCmd(command) {
        execRunner.run(command, function() {
            root.refreshStatus();
        });
    }

    function execQuiet(command) {
        execRunner.run(command, null);
    }

    function refreshWifiList() {
        var scriptPath = Qt.resolvedUrl("wifi_list.sh").toString().replace(/^file:\/\//, "");
        execRunner.run(scriptPath, function(res) {
            try {
                if (res.stdout && res.stdout.trim().startsWith("[")) {
                    root.wifiNetworks = JSON.parse(res.stdout.trim());
                }
            } catch (e) {}
        });
    }

    function refreshBtList() {
        var scriptPath = Qt.resolvedUrl("bt_list.sh").toString().replace(/^file:\/\//, "");
        execRunner.run(scriptPath, function(res) {
            try {
                if (res.stdout && res.stdout.trim().startsWith("[")) {
                    root.btDevices = JSON.parse(res.stdout.trim());
                }
            } catch (e) {}
        });
    }

    function refreshStatus() {
        var scriptPath = Qt.resolvedUrl("get_status.sh").toString().replace(/^file:\/\//, "");
        execRunner.run(scriptPath, function(res) {
            try {
                if (res.stdout && res.stdout.trim().startsWith("{")) {
                    var data = JSON.parse(res.stdout.trim());
                    root.userName = data.user || "user";
                    root.hostName = data.host || "arch";
                    root.uptimeSec = parseInt(data.uptime) || 0;
                    root.loadAvg = data.load || "0.00";
                    root.cpuVal = parseInt(data.cpu) || 0;

                    var hist = root.cpuHistory.slice();
                    hist.push(root.cpuVal);
                    if (hist.length > 28) hist.shift();
                    root.cpuHistory = hist;

                    root.cpuGhz = data.cpu_ghz || "0.00";
                    root.cpuTemp = parseInt(data.cpu_temp) || 0;
                    root.memPct = parseInt(data.mem_pct) || 0;
                    root.memUsed = data.mem_used || "0.0";
                    root.memTotal = data.mem_total || "0.0";
                    root.batPct = parseInt(data.bat_pct) || 100;
                    root.batStatus = data.bat_status || "AC";
                    root.batCharging = (data.bat_charging === 1 || data.bat_charging === "1");

                    if (!volDebounce.running) {
                        root.volVal = parseInt(data.vol) || 0;
                    }
                    root.volMuted = (data.vol_mute === 1 || data.vol_mute === "1");
                    if (!briDebounce.running) {
                        root.briVal = parseInt(data.bri) || 100;
                    }

                    root.wifiRadio = (data.wifi_radio === "1");
                    root.wifiSsid = data.wifi_ssid || "";
                    root.wifiSig = parseInt(data.wifi_sig) || 0;
                    root.btEnabled = (data.bt_on === "1");
                    root.btDev = data.bt_dev || "";
                    root.nightLightEnabled = (data.night === "true");
                    root.caffeineEnabled = (data.caffeine === "true");
                    root.dndEnabled = (data.dnd === "true");
                    root.powerProfile = data.power_profile || "balanced";

                    root.mediaTitle = data.media_title || "";
                    root.mediaArtist = data.media_artist || "";
                    root.mediaStatus = data.media_status || "Stopped";
                    root.mediaArt = data.media_art || "";

                    if (data.colors && typeof data.colors === "object") {
                        root.colors = data.colors;
                    }
                }
            } catch (e) {}
        });
    }

    Timer {
        id: statusTimer
        interval: 2000
        running: root.expanded
        repeat: true
        onTriggered: root.refreshStatus()
    }

    Component.onCompleted: {
        root.refreshStatus();
    }

    onExpandedChanged: {
        if (root.expanded) {
            root.refreshStatus();
        }
    }

    compactRepresentation: CompactRepresentation {
        plasmoidItem: root
    }

    fullRepresentation: FullRepresentation {
        plasmoidItem: root
    }
}
