pragma ComponentBehavior: Bound

import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import Quickshell.Io
import QtQuick
import QtQuick.Layouts

PanelWindow {
    id: root

    property color colBg: "#1a1b26"
    property color colFg: "#a9b1d6"
    property color colMuted: "#444b6a"
    property color colCyan: "#0db9d7"
    property color colBlue: "#7aa2f7"
    property color colYellow: "#e0af68"
    property string fontFamily: "JetBrainsMono Nerd Font"
    property int fontSize: 14
    property int cpuUsage: 0

    anchors.top: true
    anchors.left: true
    anchors.right: true
    implicitHeight: 30
    color: root.colBg

    RowLayout {
        anchors.fill: parent
        anchors.margins: 8

        Repeater {
            model: 9

            Text {
                id: workspaceButton
                required property int index
                property var ws: Hyprland.workspaces.values.find(w => w.id === index + 1)
                property bool isActive: Hyprland.focusedWorkspace?.id === (index + 1)

                text: index + 1
                color: isActive ? root.colCyan : (ws ? root.colBlue : root.colMuted)
                font {
                    family: root.fontFamily
                    pixelSize: root.fontSize
                    bold: true
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: Hyprland.dispatch("workspace " + (workspaceButton.index + 1))
                }
            }
        }

        Item {
            Layout.fillWidth: true
        }

        Text {
            text: "CPU: " + root.cpuUsage + "%"
            color: root.cpuUsage > 80 ? root.colYellow : root.colFg
            font {
                family: root.fontFamily
                pixelSize: root.fontSize
            }
        }
    }

    Process {
        id: cpuProc
        command: ["sh", "-c", "head -1 /proc/stat"]

        property int lastCpuTotal: 0
        property int lastCpuIdle: 0

        stdout: SplitParser {
            onRead: data => {
                if (!data)
                    return;
                var p = data.trim().split(/\s+/);
                var idle = parseInt(p[4]) + parseInt(p[5]);
                var total = p.slice(1, 8).reduce((a, b) => a + parseInt(b), 0);
                if (cpuProc.lastCpuTotal > 0) {
                    root.cpuUsage = Math.round(100 * (1 - (idle - cpuProc.lastCpuIdle) / (total - cpuProc.lastCpuTotal)));
                }
                cpuProc.lastCpuTotal = total;
                cpuProc.lastCpuIdle = idle;
            }
        }

        Component.onCompleted: running = true
    }

    Timer {
        interval: 2000
        repeat: true
        running: true
        onTriggered: {
            cpuProc.running = true;
        }
    }
}
