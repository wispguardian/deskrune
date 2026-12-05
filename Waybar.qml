import QtQuick
import QtQuick.Layouts

import Quickshell
import Quickshell.Hyprland
import Quickshell.Services.UPower
import Quickshell.Services.SystemTray
import Quickshell.Widgets
import Quickshell.Io


// ============================================================
//                         WAYBAR
// ============================================================

PanelWindow {
    id: bar

    required property var modelData
    screen: modelData

    property bool dialogVisible: false
    property int dialogHeight: 190
    property int liftAmount: dialogVisible ? dialogHeight : 0

    Behavior on liftAmount {
        NumberAnimation {
            duration: 300
            easing.type: Easing.OutCubic
        }
    }

    signal powerMenuRequested()

    anchors {
        bottom: true
        left: true
        right: true
    }
    margins.bottom: liftAmount

    // ============================================================
    //                         SIZE
    // ============================================================

    // 2px верхний border
    // 26px содержимое
    // 2px нижний border
    implicitHeight: 40

    exclusiveZone: implicitHeight

    color: "#000000"


    // ============================================================
    //                       TOP BORDER
    // ============================================================

    Rectangle {
        anchors {
            top: parent.top
            left: parent.left
            right: parent.right
        }

        height: 2
        color: "#332033"

        z: 100
    }


    // ============================================================
    //                     BOTTOM BORDER
    // ============================================================

    Rectangle {
        anchors {
            bottom: parent.bottom
            left: parent.left
            right: parent.right
        }

        height: 2
        color: "#332033"

        z: 100
    }


    // ============================================================
    //                      SYSTEM / BATTERY
    // ============================================================

    readonly property var battery: UPower.displayDevice

    readonly property real batteryFraction: {
        if (!battery || !battery.ready)
            return 0.0

        return battery.percentage
    }

    // ============================================================
    //                      POWER MODE
    // ============================================================

    // true  = performance (intel_pstate active)
    // false = economy     (intel_pstate passive)
    property bool perfMode: false

    Process {
        id: modeReader
        command: ["cat", "/sys/devices/system/cpu/intel_pstate/status"]
        stdout: StdioCollector {
            onStreamFinished: bar.perfMode = (text.trim() === "active")
        }
    }

    Process {
        id: modeSetter
        property string target: "perf"
        command: ["sudo", "-n", Config.powerModeScript, target]
        onExited: modeReader.running = true
    }

    // синхронизация состояния (на случай, если режим изменили снаружи)
    Timer {
        interval: 5000
        running: Config.powerModeEnabled
        repeat: true
        triggeredOnStart: true
        onTriggered: if (!modeReader.running) modeReader.running = true
    }


    // ============================================================
    //                  DELTARUNE HP SETTINGS
    // ============================================================

    readonly property int krisMaxHP: 240
    readonly property int susieMaxHP: 240
    readonly property int ralseiMaxHP: 210


    // ============================================================
    //                       CURRENT HP
    // ============================================================

    readonly property int krisHP:
        Math.round(krisMaxHP * batteryFraction)

    readonly property int susieHP:
        Math.round(susieMaxHP * batteryFraction)

    readonly property int ralseiHP:
        Math.round(ralseiMaxHP * batteryFraction)


    // ============================================================
    //                      CONTENT AREA
    // ============================================================

    Item {
        id: content

        anchors {
            top: parent.top
            bottom: parent.bottom
            left: parent.left
            right: parent.right

            topMargin: 2
            bottomMargin: 2
        }


        // ========================================================
        //                       MAIN LAYOUT
        // ========================================================

        RowLayout {
            id: mainLayout

            anchors.fill: parent

            anchors.leftMargin: 4
            anchors.rightMargin: 4

            spacing: 12


            // ====================================================
            //                     HP PARTY
            // ====================================================

            RowLayout {
                id: hpParty

                spacing: 18

                Layout.alignment: Qt.AlignVCenter


// =================================================
//                         KRIS
// =================================================

RowLayout {
    spacing: 3
    Layout.alignment: Qt.AlignVCenter

    // -------------------------------------------------
    // ICON
    // -------------------------------------------------

    Image {
        source:
            Qt.resolvedUrl("assets/icons/kris-hade.png")

        width: 28
        height: 20

        fillMode: Image.PreserveAspectFit
        smooth: false

        Layout.alignment: Qt.AlignVCenter
    }


    // -------------------------------------------------
    // NAME
    // -------------------------------------------------

    Text {
        text: "KRIS"

        color: "#ffffff"


        font.bold: true
        font.pixelSize: 11

        Layout.alignment: Qt.AlignVCenter
    }


    // -------------------------------------------------
    // HP SECTION
    // -------------------------------------------------

    Column {
        spacing: 1

        // Вся HP-секция имеет ширину самого бара.
        // Поэтому число всегда центрируется именно относительно бара.
        width: 80

        Layout.alignment: Qt.AlignVCenter


        // -------------------------------------------------
        // HP NUMBER
        // -------------------------------------------------

        Text {
            width: 80
            height: 12

            text:
                bar.krisHP +
                " / " +
                bar.krisMaxHP

            color: "#ffffff"

            font.bold: true
            font.pixelSize: 9

            horizontalAlignment:
                Text.AlignRight

            verticalAlignment:
                Text.AlignVCenter
        }


        // -------------------------------------------------
        // HP BAR ROW
        // -------------------------------------------------

        Row {
            spacing: 3

            height: 8


            // -------------------------------------------------
            // HP LABEL
            // -------------------------------------------------

            Text {
                text: "HP"

                width: 17
                height: 8

                color: "#ffffff"

                font.bold: true
                font.pixelSize: 9

                horizontalAlignment:
                    Text.AlignLeft

                verticalAlignment:
                    Text.AlignVCenter
            }


            // -------------------------------------------------
            // HP BAR
            // -------------------------------------------------

            Rectangle {
                id: krisBar

                width: 60
                height: 8

                color: "#800000"

                clip: true


                // -------------------------------------------------
                // CURRENT HP
                // -------------------------------------------------

                Rectangle {
                    width:
                        parent.width *
                        bar.batteryFraction

                    height: parent.height

                    color: "#00eaff"


                    Behavior on width {
                        NumberAnimation {
                            duration: 350
                            easing.type:
                                Easing.OutCubic
                        }
                    }
                }
            }
        }
    }
}


// =================================================
//                         SUSIE
// =================================================

RowLayout {
    spacing: 3
    Layout.alignment: Qt.AlignVCenter

    // -------------------------------------------------
    // ICON
    // -------------------------------------------------

    Image {
        source:
            Qt.resolvedUrl("assets/icons/susie.png")

        width: 28
        height: 20

        fillMode: Image.PreserveAspectFit
        smooth: false

        Layout.alignment: Qt.AlignVCenter
    }


    // -------------------------------------------------
    // NAME
    // -------------------------------------------------

    Text {
        text: "SUSIE"

        color: "#ffffff"

        font.bold: true
        font.pixelSize: 11

        Layout.alignment: Qt.AlignVCenter
    }


    // -------------------------------------------------
    // HP SECTION
    // -------------------------------------------------

    Column {
        spacing: 1

        width: 80

        Layout.alignment: Qt.AlignVCenter


        // -------------------------------------------------
        // HP NUMBER
        // -------------------------------------------------

        Text {
            width: 80
            height: 12

            text:
                bar.susieHP +
                " / " +
                bar.susieMaxHP

            color: "#ffffff"


            font.bold: true
            font.pixelSize: 9

            horizontalAlignment:
                Text.AlignRight

            verticalAlignment:
                Text.AlignVCenter
        }


        // -------------------------------------------------
        // HP BAR ROW
        // -------------------------------------------------

        Row {
            spacing: 3

            height: 8


            // -------------------------------------------------
            // HP LABEL
            // -------------------------------------------------

            Text {
                text: "HP"

                width: 17
                height: 8

                color: "#ffffff"

    
                font.bold: true
                font.pixelSize: 9

                horizontalAlignment:
                    Text.AlignLeft

                verticalAlignment:
                    Text.AlignVCenter
            }


            // -------------------------------------------------
            // HP BAR
            // -------------------------------------------------

            Rectangle {
                id: susieBar

                width: 60
                height: 8

                color: "#800000"

                clip: true


                // -------------------------------------------------
                // CURRENT HP
                // -------------------------------------------------

                Rectangle {
                    width:
                        parent.width *
                        bar.batteryFraction

                    height: parent.height

                    color: "#ff00e6"


                    Behavior on width {
                        NumberAnimation {
                            duration: 350
                            easing.type:
                                Easing.OutCubic
                        }
                    }
                }
            }
        }
    }
}


// =================================================
//                        RALSEI
// =================================================

RowLayout {
    spacing: 3
    Layout.alignment: Qt.AlignVCenter

    // -------------------------------------------------
    // ICON
    // -------------------------------------------------

    Image {
        source:
            Qt.resolvedUrl("assets/icons/ralsei-hade.png")

        width: 28
        height: 20

        fillMode: Image.PreserveAspectFit
        smooth: false

        Layout.alignment: Qt.AlignVCenter
    }


    // -------------------------------------------------
    // NAME
    // -------------------------------------------------

    Text {
        text: "RALSEI"

        color: "#ffffff"

        font.bold: true
        font.pixelSize: 11

        Layout.alignment: Qt.AlignVCenter
    }


    // -------------------------------------------------
    // HP SECTION
    // -------------------------------------------------

    Column {
        spacing: 1

        width: 80

        Layout.alignment: Qt.AlignVCenter


        // -------------------------------------------------
        // HP NUMBER
        // -------------------------------------------------

        Text {
            width: 80
            height: 12

            text:
                bar.ralseiHP +
                " / " +
                bar.ralseiMaxHP

            color: "#ffffff"


            font.bold: true
            font.pixelSize: 9

            horizontalAlignment:
                Text.AlignRight

            verticalAlignment:
                Text.AlignVCenter
        }


        // -------------------------------------------------
        // HP BAR ROW
        // -------------------------------------------------

        Row {
            spacing: 3

            height: 8


            // -------------------------------------------------
            // HP LABEL
            // -------------------------------------------------

            Text {
                text: "HP"

                width: 17
                height: 8

                color: "#ffffff"

    
                font.bold: true
                font.pixelSize: 9

                horizontalAlignment:
                    Text.AlignLeft

                verticalAlignment:
                    Text.AlignVCenter
            }


            // -------------------------------------------------
            // HP BAR
            // -------------------------------------------------

            Rectangle {
                id: ralseiBar

                width: 60
                height: 8

                color: "#800000"

                clip: true


                // -------------------------------------------------
                // CURRENT HP
                // -------------------------------------------------

                Rectangle {
                    width:
                        parent.width *
                        bar.batteryFraction

                    height: parent.height

                    color: "#00ff00"


                    Behavior on width {
                        NumberAnimation {
                            duration: 350
                            easing.type:
                                Easing.OutCubic
                        }
                    }
                }
            }
        }
    }
}
            }


            // ====================================================
            //                  FREE SPACE
            // ====================================================

            Item {
                Layout.fillWidth: true
            }


// ====================================================
//                  DATE + TIME
// ====================================================

SystemClock {
    id: clock

    precision: SystemClock.Minutes
}

Text {
    text: Qt.formatDateTime(
        clock.date,
        "dd.MM.yyyy  HH:mm"
    )

    color: '#00c036'

    font.bold: true
    font.pixelSize: 13

    Layout.alignment: Qt.AlignVCenter
}


            // ====================================================
            //                        TRAY
            // ====================================================

            RowLayout {
                id: tray

                spacing: 6

                Layout.alignment: Qt.AlignVCenter


                Repeater {
                    model: SystemTray.items


                    delegate: Item {
                        id: trayItem

                        width: 18
                        height: 18

                        required property var modelData


                        // ---------------------------------------------
                        // ICON
                        // ---------------------------------------------

                        IconImage {
                            id: icon

                            anchors.fill: parent

                            source: modelData.icon

                            asynchronous: true

                            visible:
                                status === Image.Ready
                        }


                        // ---------------------------------------------
                        // MOUSE
                        // ---------------------------------------------

                        MouseArea {
                            anchors.fill: parent

                            acceptedButtons:
                                Qt.LeftButton |
                                Qt.RightButton |
                                Qt.MiddleButton

                            onEntered: {
                                AudioManager.select() 
                            }


                            onClicked: function(mouse) {

                                if (
                                    mouse.button ===
                                    Qt.RightButton
                                ) {

                                    const p =
                                        bar.mapFromItem(
                                            trayItem,
                                            trayItem.width / 2 - 10,
                                            trayItem.height - 20
                                        )

                                    modelData.display(
                                        bar,
                                        Math.round(p.x),
                                        Math.round(p.y)
                                    )

                                } else if (
                                    mouse.button ===
                                    Qt.LeftButton
                                ) {

                                    modelData.activate()

                                } else if (
                                    mouse.button ===
                                    Qt.MiddleButton
                                ) {

                                    modelData.secondaryActivate()
                                }
                            }
                        }
                    }
                }
            }

// ====================================================
//                  POWER MODE BUTTON
// ====================================================

Rectangle {
    id: modeButton

    // Кнопка нужна только при включённом powerModeEnabled в Config.qml
    visible: Config.powerModeEnabled

    width: 24
    height: 24
    radius: 4
    color: "#111111"

    Layout.alignment: Qt.AlignVCenter

    Text {
        id: modeIcon
        anchors.centerIn: parent

        // bolt = производительность, leaf = экономия
        text: bar.perfMode ? "\uf0e7" : "\uf06c"
        color: bar.perfMode ? "#ffff00" : "#00ff00"

        font.family: "Symbols Nerd Font"
        font.pixelSize: 15
    }

    MouseArea {
        anchors.fill: parent
        hoverEnabled: true

        onEntered: AudioManager.menumove()

        onClicked: {
            if (modeSetter.running)
                return

            modeSetter.target = bar.perfMode ? "save" : "perf"
            modeSetter.running = true
            AudioManager.select()
        }
    }
}


// ====================================================
//                     POWER BUTTON
// ====================================================

Rectangle {
    id: powerButton

    width: 24
    height: 24

    radius: 4

    color: "#111111"

    Layout.alignment: Qt.AlignVCenter


    Text {
        id: textPower
        anchors.centerIn: parent

        text: ""

        color: "#ffffff"

        font.family: "Symbols Nerd Font"
        font.pixelSize: 17
    }


    MouseArea {
        anchors.fill: parent

        hoverEnabled: true

        onEntered: {
            textPower.color = '#ffff00'

            AudioManager.menumove()   
        }
        onExited:
            textPower.color = '#ffffff'

        onClicked: {
            bar.powerMenuRequested()
            AudioManager.select()   
        }
    }
}
        }


        // ========================================================
        //                  WORKSPACES — CENTER
        // ========================================================

        // Отдельно от RowLayout!
        // Поэтому anchors.horizontalCenter безопасен.

        Row {
            id: workspaces

            anchors.horizontalCenter: parent.horizontalCenter
            anchors.verticalCenter: parent.verticalCenter

            spacing: 4


            Repeater {
    model: Hyprland.workspaces

    delegate: Rectangle {

        required property var modelData


        width: 42
        height: 30
        radius: 4

        color: '#000000'

        border.width: modelData.focused ? 2 : 2
        border.color:
            modelData.focused
            ? '#ffff00'
            : '#ff7f27'

        Text {
            anchors.centerIn: parent

            text: modelData.id

            color:
                modelData.focused
                ? '#ffff00'
                : '#ffffff'

            font.bold: true
            font.pixelSize: 11
        }

        MouseArea {
            anchors.fill: parent

            onClicked: {
                modelData.activate()
                AudioManager.menumove()   
            }
        }
    }
}
Connections {
    target: Hyprland

    function onFocusedWorkspaceChanged() {
        AudioManager.menumove()
    }
}
        }
    }
}