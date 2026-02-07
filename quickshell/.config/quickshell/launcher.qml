import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

ShellRoot {
    // --- CONFIGURATION ---
    property string geminiApiKey: "YOUR_API_KEY_HERE"
    
    // --- THEME ---
    property color bgMain: "#cc131313"       
    property color bgSidebar: "#e6000000"    
    property color borderCol: "#333333"      
    property color textPrimary: "#FFFFFF"
    property color textSecondary: "#909090"
    property color accentColor: "#FF6363"    
    
    // --- STATE ---
    property int currentMode: 0 

    PanelWindow {
        id: rootWindow
        
        // Wayland Layer Shell Setup
        WlrLayershell.layer: WlrLayershell.Layer.Overlay
        WlrLayershell.namespace: "launcher"
        
        // CRITICAL: Exclusive focus is required to type
        WlrLayershell.keyboardFocus: WlrLayershell.KeyboardFocus.Exclusive
        
        anchors {
            top: true
            bottom: true
            left: true
            right: true
        }
        
        color: "transparent"

        // --- DATA MODELS ---
        ListModel { id: appsModel }
        ListModel { id: filesModel }
        ListModel { id: chatModel }

        // --- BACKEND 1: APP SCANNER ---
        Process {
            id: appScanner
            command: ["sh", "-c", "grep -E '^Name=|^Exec=' -r /usr/share/applications ~/.local/share/applications/*.desktop 2>/dev/null | cut -d: -f2- | awk -F= '{if($1==\"Name\") n=$2; else if($1==\"Exec\") {print n \"|\" $2; n=\"\"}}' | sort -u | head -n 150"]
            running: true
            stdout: function(output) {
                var lines = output.split("\n");
                appsModel.clear();
                for (var i = 0; i < lines.length; i++) {
                    var parts = lines[i].split("|");
                    if (parts.length >= 2) {
                        var name = parts[0];
                        var cmd = parts[1].replace(/ %[a-zA-Z]/g, "").trim();
                        if (name && cmd) {
                            appsModel.append({ "name": name, "cmd": cmd, "icon": "🚀", "type": "app" });
                        }
                    }
                }
            }
        }

        // --- BACKEND 2: FILE SEARCH ---
        Process {
            id: fileSearcher
            command: [] 
            stdout: function(output) {
                var lines = output.split("\n");
                filesModel.clear();
                for (var i = 0; i < lines.length; i++) {
                    if (lines[i].trim() !== "") {
                        filesModel.append({ "name": lines[i], "cmd": "xdg-open '" + lines[i] + "'", "icon": "📄", "type": "file" });
                    }
                }
            }
        }

        function searchFiles(query) {
            if (query.length < 3) return; 
            fileSearcher.command = ["sh", "-c", "find ~ -iname '*" + query + "*' -not -path '*/.*' 2>/dev/null | head -n 30"];
            fileSearcher.running = true;
        }

        // --- BACKEND 3: GEMINI AI ---
        function sendToGemini(prompt) {
            chatModel.append({ "sender": "user", "text": prompt })
            
            var xhr = new XMLHttpRequest();
            var url = "https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash:generateContent?key=" + geminiApiKey;
            
            xhr.open("POST", url);
            xhr.setRequestHeader("Content-Type", "application/json");
            
            xhr.onreadystatechange = function() {
                if (xhr.readyState === XMLHttpRequest.DONE) {
                    if (xhr.status === 200) {
                        var response = JSON.parse(xhr.responseText);
                        var aiText = response.candidates[0].content.parts[0].text;
                        chatModel.append({ "sender": "ai", "text": aiText });
                    } else {
                        chatModel.append({ "sender": "ai", "text": "Error: " + xhr.status });
                    }
                    aiListView.positionViewAtEnd();
                }
            }
            
            xhr.send(JSON.stringify({ "contents": [{ "parts": [{ "text": prompt }] }] }));
        }

        // --- MAIN UI ---
        Rectangle {
            id: mainInterface
            width: 850
            height: 550
            anchors.centerIn: parent
            color: bgMain
            radius: 12
            border.color: borderCol
            border.width: 1
            clip: true

            RowLayout {
                anchors.fill: parent
                spacing: 0

                // === SIDEBAR ===
                Rectangle {
                    Layout.preferredWidth: 200
                    Layout.fillHeight: true
                    color: bgSidebar
                    
                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 12
                        spacing: 8
                        
                        Text { 
                            text: "Raycast Shell"
                            color: textSecondary
                            font.pixelSize: 10
                            font.bold: true
                            Layout.bottomMargin: 5
                        }

                        component SidebarBtn: Rectangle {
                            id: btnRoot
                            property string label
                            property string icon
                            property int index
                            Layout.fillWidth: true
                            Layout.preferredHeight: 36
                            radius: 6
                            color: currentMode === index ? "#333333" : "transparent"
                            
                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: 10
                                spacing: 10
                                Text { text: btnRoot.icon; font.pixelSize: 14 }
                                Text { text: btnRoot.label; color: textPrimary; font.bold: true }
                            }
                            MouseArea {
                                anchors.fill: parent
                                onClicked: { 
                                    currentMode = index;
                                    // Trigger timer logic again if switching tabs
                                    if(index === 0) appInput.forceActiveFocus();
                                    if(index === 1) fileInput.forceActiveFocus();
                                    if(index === 2) aiInput.forceActiveFocus();
                                }
                            }
                        }

                        SidebarBtn { label: "Applications"; icon: "🚀"; index: 0 }
                        SidebarBtn { label: "Find Files"; icon: "📂"; index: 1 }
                        SidebarBtn { label: "Ask Gemini"; icon: "✨"; index: 2 }

                        Item { Layout.fillHeight: true }
                        
                        Text {
                            text: "ESC to Close"
                            color: "#505050"
                            font.pixelSize: 10
                            Layout.alignment: Qt.AlignHCenter
                        }
                    }
                    Rectangle { width: 1; height: parent.height; color: borderCol; anchors.right: parent.right }
                }

                // === CONTENT STACK ===
                StackLayout {
                    id: contentStack
                    currentIndex: currentMode
                    Layout.fillWidth: true
                    Layout.fillHeight: true

                    // --- VIEW 0: APPS ---
                    Item {
                        ColumnLayout {
                            anchors.fill: parent; spacing: 0
                            
                            Rectangle {
                                Layout.fillWidth: true; Layout.preferredHeight: 60; color: "transparent"
                                RowLayout {
                                    anchors.fill: parent; anchors.margins: 20
                                    Text { text: "🔍"; color: textSecondary; font.pixelSize: 18 }
                                    TextField {
                                        id: appInput
                                        Layout.fillWidth: true; background: null
                                        color: textPrimary; font.pixelSize: 20
                                        placeholderText: "Search apps..."
                                        placeholderTextColor: textSecondary
                                        focus: true
                                        
                                        // --- FIX: DELAYED FOCUS ---
                                        // Forces focus 50ms after window appears to ensure it grabs input
                                        Timer {
                                            interval: 50
                                            running: true
                                            repeat: false
                                            onTriggered: appInput.forceActiveFocus()
                                        }
                                        // ---------------------------
                                        
                                        Keys.onReturnPressed: {
                                            var cmd = appsModel.get(appListView.currentIndex).cmd
                                            Quickshell.execDetached(["sh", "-c", cmd])
                                            Qt.quit()
                                        }
                                        Keys.onDownPressed: appListView.incrementCurrentIndex()
                                        Keys.onUpPressed: appListView.decrementCurrentIndex()
                                        Keys.onEscapePressed: Qt.quit()
                                    }
                                }
                            }
                            Rectangle { Layout.fillWidth: true; height: 1; color: borderCol }
                            
                            ListView {
                                id: appListView
                                Layout.fillWidth: true; Layout.fillHeight: true; Layout.margins: 10
                                model: appsModel
                                clip: true; spacing: 2
                                highlight: Rectangle { color: "#3A3A3A"; radius: 6 }
                                highlightMoveDuration: 80

                                delegate: Item {
                                    width: appListView.width
                                    property bool matches: model.name.toLowerCase().includes(appInput.text.toLowerCase())
                                    visible: matches
                                    height: matches ? 44 : 0

                                    MouseArea {
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        onEntered: appListView.currentIndex = index
                                        onClicked: { Quickshell.execDetached(["sh", "-c", cmd]); Qt.quit() }
                                    }
                                    RowLayout {
                                        anchors.fill: parent; anchors.leftMargin: 15; anchors.rightMargin: 15
                                        visible: parent.visible
                                        Text { text: model.icon; font.pixelSize: 18 }
                                        Text { text: model.name; color: textPrimary; font.bold: true; Layout.fillWidth: true }
                                    }
                                }
                            }
                        }
                    }

                    // --- VIEW 1: FILES ---
                    Item {
                        ColumnLayout {
                            anchors.fill: parent; spacing: 0
                            Rectangle {
                                Layout.fillWidth: true; Layout.preferredHeight: 60; color: "transparent"
                                RowLayout {
                                    anchors.fill: parent; anchors.margins: 20
                                    Text { text: "📂"; color: textSecondary; font.pixelSize: 18 }
                                    TextField {
                                        id: fileInput
                                        Layout.fillWidth: true; background: null
                                        color: textPrimary; font.pixelSize: 20
                                        placeholderText: "Type to search home..."
                                        placeholderTextColor: textSecondary
                                        
                                        onTextChanged: searchFiles(text)
                                        
                                        Keys.onReturnPressed: {
                                            var cmd = filesModel.get(fileListView.currentIndex).cmd
                                            Quickshell.execDetached(["sh", "-c", cmd])
                                            Qt.quit()
                                        }
                                        Keys.onDownPressed: fileListView.incrementCurrentIndex()
                                        Keys.onUpPressed: fileListView.decrementCurrentIndex()
                                        Keys.onEscapePressed: Qt.quit()
                                    }
                                }
                            }
                            Rectangle { Layout.fillWidth: true; height: 1; color: borderCol }
                            
                            ListView {
                                id: fileListView
                                Layout.fillWidth: true; Layout.fillHeight: true; Layout.margins: 10
                                model: filesModel
                                clip: true; spacing: 2
                                highlight: Rectangle { color: "#3A3A3A"; radius: 6 }
                                
                                delegate: Item {
                                    width: fileListView.width; height: 44
                                    MouseArea {
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        onEntered: fileListView.currentIndex = index
                                        onClicked: { Quickshell.execDetached(["sh", "-c", cmd]); Qt.quit() }
                                    }
                                    RowLayout {
                                        anchors.fill: parent; anchors.leftMargin: 15
                                        Text { text: model.icon }
                                        Text { text: model.name; color: textPrimary; elide: Text.ElideMiddle; Layout.fillWidth: true }
                                    }
                                }
                            }
                        }
                    }

                    // --- VIEW 2: GEMINI ---
                    Item {
                        ColumnLayout {
                            anchors.fill: parent; spacing: 0
                            
                            ListView {
                                id: aiListView
                                Layout.fillWidth: true; Layout.fillHeight: true
                                Layout.margins: 20; spacing: 15
                                model: chatModel
                                clip: true
                                
                                delegate: Column {
                                    width: aiListView.width
                                    spacing: 5
                                    Text { 
                                        text: model.sender === "user" ? "You" : "Gemini ✨"
                                        color: model.sender === "user" ? textSecondary : accentColor
                                        font.pixelSize: 11; font.bold: true 
                                    }
                                    Rectangle {
                                        width: Math.min(msgText.implicitWidth + 24, parent.width * 0.9)
                                        height: msgText.implicitHeight + 20
                                        color: model.sender === "user" ? "#333333" : "#252525"
                                        radius: 8
                                        Text {
                                            id: msgText
                                            anchors.centerIn: parent
                                            width: parent.width - 24
                                            text: model.text
                                            color: textPrimary
                                            wrapMode: Text.Wrap
                                            font.pixelSize: 14
                                        }
                                    }
                                }
                            }
                            
                            Rectangle { Layout.fillWidth: true; height: 1; color: borderCol }
                            
                            Rectangle {
                                Layout.fillWidth: true; Layout.preferredHeight: 60; color: "#111111"
                                RowLayout {
                                    anchors.fill: parent; anchors.margins: 15; spacing: 10
                                    Text { text: "✨"; font.pixelSize: 18 }
                                    TextField {
                                        id: aiInput
                                        Layout.fillWidth: true; background: null
                                        color: textPrimary; font.pixelSize: 16
                                        placeholderText: "Ask Gemini..."
                                        placeholderTextColor: textSecondary
                                        
                                        Keys.onReturnPressed: {
                                            if (text !== "") {
                                                sendToGemini(text)
                                                text = ""
                                            }
                                        }
                                        Keys.onEscapePressed: Qt.quit()
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
        
        MouseArea {
            anchors.fill: parent
            z: -1
            onClicked: Qt.quit()
        }
    }
}
