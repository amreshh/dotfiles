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
        
        // --- WAYLAND CONFIGURATION (FIXED) ---
        // We use integers to bypass the "Undefined Property" errors.
        // 3 = Layer.Overlay (Topmost)
        // 1 = KeyboardFocus.Exclusive (Force keyboard capture)
        WlrLayershell.layer: 3 
        WlrLayershell.namespace: "launcher"
        WlrLayershell.keyboardFocus: 1
        
        anchors {
            top: true; bottom: true
            left: true; right: true
        }
        
        color: "transparent"

        // --- FOCUS TIMER ---
        // Ensures input capture after the window is drawn
        Timer {
            id: focusTimer
            interval: 100
            running: true
            repeat: false
            onTriggered: {
                if (currentMode === 0) appInput.forceActiveFocus()
            }
        }

        // --- DATA MODELS ---
        ListModel { id: appsModel }
        ListModel { id: filesModel }
        ListModel { id: chatModel }

        // --- BACKEND 1: APP SCANNER ---
        Process {
            id: appScanner
            // Simple scan command to ensure output
            command: ["bash", "-c", "find /usr/share/applications -name '*.desktop' | head -n 100"]
            running: true
            
            stdout: SplitParser {
                onRead: (data) => {
                    // Basic parsing logic
                    var name = data.split("/").pop().replace(".desktop", "")
                    if (name) {
                        appsModel.append({ 
                            "name": name, 
                            "cmd": "gtk-launch " + name, 
                            "icon": "🚀", 
                            "type": "app" 
                        });
                    }
                }
            }
        }

        // --- BACKEND 2: FILE SEARCH ---
        Process {
            id: fileSearcher
            command: [] 
            
            stdout: SplitParser {
                onRead: (data) => {
                    if (data.trim() !== "") {
                        filesModel.append({ 
                            "name": data, 
                            "cmd": "xdg-open '" + data + "'", 
                            "icon": "📄", 
                            "type": "file" 
                        });
                    }
                }
            }
        }

        function searchFiles(query) {
            if (query.length < 3) return; 
            fileSearcher.command = ["find", Qt.resolvedUrl("~").replace("file://", ""), "-iname", "*" + query + "*", "-maxdepth", "3"];
            fileSearcher.running = true;
            filesModel.clear();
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

            MouseArea {
                anchors.fill: parent
                hoverEnabled: false // Blocks click-through to close logic
            }

            RowLayout {
                anchors.fill: parent
                spacing: 0

                // SIDEBAR
                Rectangle {
                    Layout.preferredWidth: 200
                    Layout.fillHeight: true
                    color: bgSidebar
                    
                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 12
                        spacing: 8
                        Text { 
                            text: "Launcher"
                            color: textSecondary
                            font.pixelSize: 10
                            font.bold: true
                        }

                        // Navigation Buttons
                        Repeater {
                            model: [
                                { label: "Apps", icon: "🚀" },
                                { label: "Files", icon: "📂" },
                                { label: "Gemini", icon: "✨" }
                            ]
                            delegate: Rectangle {
                                Layout.fillWidth: true
                                Layout.preferredHeight: 36
                                radius: 6
                                color: currentMode === index ? "#333333" : "transparent"
                                RowLayout {
                                    anchors.fill: parent; anchors.leftMargin: 10; spacing: 10
                                    Text { text: modelData.icon }
                                    Text { text: modelData.label; color: textPrimary; font.bold: true }
                                }
                                MouseArea {
                                    anchors.fill: parent
                                    onClicked: {
                                        currentMode = index
                                        // Refocus based on index
                                        if(index===0) appInput.forceActiveFocus()
                                        if(index===1) fileInput.forceActiveFocus()
                                        if(index===2) aiInput.forceActiveFocus()
                                    }
                                }
                            }
                        }
                        Item { Layout.fillHeight: true }
                    }
                    Rectangle { width: 1; height: parent.height; color: borderCol; anchors.right: parent.right }
                }

                // CONTENT
                StackLayout {
                    currentIndex: currentMode
                    Layout.fillWidth: true
                    Layout.fillHeight: true

                    // 0: APPS
                    Item {
                        ColumnLayout {
                            anchors.fill: parent
                            TextField {
                                id: appInput
                                Layout.fillWidth: true; Layout.margins: 20
                                background: null; color: textPrimary; font.pixelSize: 20
                                placeholderText: "Search apps..."
                                placeholderTextColor: textSecondary
                                focus: true
                                Keys.onEscapePressed: Qt.quit()
                                Keys.onReturnPressed: {
                                    if (appListView.count > 0) {
                                        var cmd = appsModel.get(appListView.currentIndex).cmd
                                        Quickshell.execDetached(["sh", "-c", cmd])
                                        Qt.quit()
                                    }
                                }
                                Keys.onDownPressed: appListView.incrementCurrentIndex()
                                Keys.onUpPressed: appListView.decrementCurrentIndex()
                            }
                            ListView {
                                id: appListView
                                Layout.fillWidth: true; Layout.fillHeight: true
                                model: appsModel
                                clip: true; spacing: 2
                                highlight: Rectangle { color: "#333"; radius: 6 }
                                delegate: Item {
                                    width: appListView.width; height: 44
                                    visible: model.name.toLowerCase().includes(appInput.text.toLowerCase())
                                    RowLayout {
                                        anchors.fill: parent; anchors.margins: 10
                                        Text { text: model.icon }
                                        Text { text: model.name; color: textPrimary }
                                    }
                                    MouseArea {
                                        anchors.fill: parent
                                        onClicked: { Quickshell.execDetached(["sh", "-c", model.cmd]); Qt.quit() }
                                    }
                                }
                            }
                        }
                    }

                    // 1: FILES
                    Item {
                        ColumnLayout {
                            anchors.fill: parent
                            TextField {
                                id: fileInput
                                Layout.fillWidth: true; Layout.margins: 20
                                background: null; color: textPrimary; font.pixelSize: 20
                                placeholderText: "Search files..."
                                placeholderTextColor: textSecondary
                                onTextChanged: searchFiles(text)
                                Keys.onEscapePressed: Qt.quit()
                            }
                            ListView {
                                id: fileListView
                                Layout.fillWidth: true; Layout.fillHeight: true
                                model: filesModel
                                clip: true
                                delegate: Text { 
                                    text: model.name 
                                    color: textPrimary 
                                    padding: 10
                                }
                            }
                        }
                    }

                    // 2: GEMINI
                    Item {
                        ColumnLayout {
                            anchors.fill: parent
                            ListView {
                                id: aiListView
                                Layout.fillWidth: true; Layout.fillHeight: true
                                model: chatModel
                                clip: true
                                delegate: Text {
                                    text: (model.sender === "user" ? "You: " : "AI: ") + model.text
                                    color: textPrimary
                                    width: parent.width
                                    wrapMode: Text.Wrap
                                    padding: 10
                                }
                            }
                            TextField {
                                id: aiInput
                                Layout.fillWidth: true; Layout.margins: 20
                                placeholderText: "Ask AI..."
                                color: textPrimary
                                Keys.onReturnPressed: { sendToGemini(text); text = "" }
                                Keys.onEscapePressed: Qt.quit()
                            }
                        }
                    }
                }
            }
        }

        // Close on background click
        MouseArea {
            anchors.fill: parent
            z: -1
            onClicked: Qt.quit()
        }
    }
}
