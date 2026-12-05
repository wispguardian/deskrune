import QtQuick
import Quickshell

PopupWindow {
    id: popup

    signal dismissed()

    property var anchorWindow: null
    property string appName: ""
    property string appIcon: ""
    property string summary: ""
    property string body: ""

    // Выбор (необязательно): если пусто, это обычное уведомление
    property var actions: []
    property var notificationObject: null
    property int selectedIndex: 0

    readonly property bool hasChoices: !!actions && actions.length > 0
    readonly property int choiceRows: hasChoices ? Math.ceil(actions.length / 2) : 0
    property bool closing: false

    // У вопроса смысл обычно в заголовке, у обычного уведомления в теле
    readonly property string displayText: hasChoices
        ? (summary || appName) + (body ? "\n" + body : "")
        : body

    implicitWidth: 350
    implicitHeight: 100 + (hasChoices ? choiceRows * 40 + 4 : 0)

    color: "transparent"

    anchor {
        window: popup.anchorWindow
        rect {
            x: 0
            y: 20
            width: 1
            height: 1
        }
    }

    // ------------------------------------------------------------
    //                         ЛОГИКА
    // ------------------------------------------------------------

    function choose(index) {
        if (closing || !notificationObject)
            return

        const list = notificationObject.actions
        if (!list || index < 0 || index >= list.length)
            return

        list[index].invoke()
        notificationObject.tracked = false
        dismiss()
    }

    function chooseSelected() { choose(selectedIndex) }

    function cancel() {
        if (closing)
            return

        if (notificationObject)
            notificationObject.tracked = false

        dismiss()
    }

    function moveSelection(delta) {
        const n = actions ? actions.length : 0
        if (n === 0)
            return

        selectedIndex = (selectedIndex + delta + n) % n
        autoTimer.restart()
    }

    function dismiss() {
        if (closing)
            return

        closing = true
        autoTimer.stop()

        plate.x = popup.implicitWidth
        plate.opacity = 0

        Qt.callLater(function() {
            popup.dismissed()
            popup.destroy()
        })
    }

    // С выбором висит дольше, обычное уходит само
    Timer {
        id: autoTimer
        interval: popup.hasChoices ? 8000 : 5000
        running: true
        repeat: false
        onTriggered: popup.hasChoices ? popup.cancel() : popup.dismiss()
    }

    // ------------------------------------------------------------
    //                         ВНЕШНИЙ ВИД
    // ------------------------------------------------------------

    Image {
        anchors.fill: parent
        source: Qt.resolvedUrl("assets/border-talk.png")
        fillMode: popup.hasChoices ? Image.Stretch : Image.PreserveAspectCrop
        smooth: false
    }

    Rectangle {
        id: plate
        anchors.fill: parent
        radius: 12
        color: "transparent"

        opacity: 0
        x: popup.implicitWidth

        Component.onCompleted: {
            plate.x = 0
            plate.opacity = 1
        }

        Behavior on x { NumberAnimation { duration: 250; easing.type: Easing.OutCubic } }
        Behavior on opacity { NumberAnimation { duration: 200; easing.type: Easing.OutQuad } }

        // Фон: обычное уведомление закрывается кликом, выбор нет (там кнопки).
        // Правая кнопка отменяет выбор.
        MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            acceptedButtons: Qt.LeftButton | Qt.RightButton

            onPositionChanged: if (popup.hasChoices) autoTimer.restart()

            onClicked: function(mouse) {
                if (popup.hasChoices) {
                    if (mouse.button === Qt.RightButton)
                        popup.cancel()
                } else {
                    popup.dismiss()
                }
            }
        }

        // Иконка (прижата к верху, чтобы не уезжала при росте окна)
        Rectangle {
            id: iconContainer
            width: 48
            height: 48
            color: "transparent"
            anchors {
                left: parent.left
                leftMargin: 12
                top: parent.top
                topMargin: 26
            }

            Image {
                id: notificationIcon
                anchors.fill: parent
                fillMode: Image.PreserveAspectFit
                source: appIcon !== "" ? Quickshell.iconPath(appIcon, true) : ""
                visible: status === Image.Ready
            }

            Image {
                anchors.fill: parent
                fillMode: Image.PreserveAspectFit
                source: Qt.resolvedUrl("assets/miketrue.png")
                visible: notificationIcon.status !== Image.Ready
            }
        }

        // Текст
        Column {
            width: plate.width - iconContainer.width - 24
            anchors {
                left: iconContainer.right
                leftMargin: 12
                right: parent.right
                rightMargin: 12
            }
            y: 20

            Text {
                text: "* " + popup.displayText
                color: "#cccccc"
                font { pixelSize: 14; family: "Greater Determination Mono" }
                elide: Text.ElideRight
                maximumLineCount: 3
                wrapMode: Text.WordWrap
                width: parent.width
            }
        }

        // Варианты выбора: по два в ряд
        Flow {
            id: choices

            visible: popup.hasChoices
            x: 12
            y: 98
            width: plate.width - 24
            spacing: 8

            Repeater {
                model: popup.actions

                delegate: Item {
                    id: option

                    required property int index
                    required property var modelData

                    width: 150
                    height: 32

                    Text {
                        anchors.fill: parent
                        leftPadding: 4
                        verticalAlignment: Text.AlignVCenter
                        elide: Text.ElideRight

                        color: popup.selectedIndex === option.index ? "#ffff00" : "#ffffff"
                        font.family: "Greater Determination Mono"
                        font.pixelSize: 12

                        text: (popup.selectedIndex === option.index ? " " : " ")
                              + (option.modelData ? option.modelData.text : "")
                    }

                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true

                        onEntered: {
                            popup.selectedIndex = option.index
                            autoTimer.restart()
                        }
                        onClicked: popup.choose(option.index)
                    }
                }
            }
        }
    }
}