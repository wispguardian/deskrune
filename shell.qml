//@ pragma UseQApplication

import Quickshell
import QtQuick
import QtQuick.Window
import Quickshell.Services.Notifications
import Quickshell.Widgets
import Quickshell.Io


ShellRoot {
    id: shell

    property bool powerMenuVisible: false
    property bool choiceDialogVisible: false
    property bool workspaceSwitcherVisible: false

    property var activePopups: []

    // ============================================================
    //                       УВЕДОМЛЕНИЯ
    // ============================================================

    NotificationServer {
        id: server
        bodySupported: true
        bodyMarkupSupported: true
        imageSupported: true
        actionsSupported: true

        onNotification: function(notification) {
            // Приложения, чьи кнопки действий не нужно показывать как выбор
            const excludedFromChoice = [
                "firefox",
                "telegram"
            ]

            const appName = (notification.appName || "").toLowerCase()

            const isExcluded = excludedFromChoice.some(
                name => appName === name
            )

            const hasActions =
                !isExcluded &&
                notification.actions &&
                notification.actions.length > 0

            let comp = Qt.createComponent("NotificationPopup.qml")

            if (comp.status !== Component.Ready) {
                console.warn("Не удалось загрузить NotificationPopup.qml:", comp.errorString())
                return
            }

            let props = {
                "appName": notification.appName,
                "appIcon": notification.appIcon,
                "summary": notification.summary,
                "body": notification.body,
                "anchorWindow": notifAnchor
            }

            if (hasActions) {
                notification.tracked = true
                shell.choiceDialogVisible = false

                props["actions"] = notification.actions.map(action => ({
                    text: action.text,
                    identifier: action.identifier
                }))

                props["notificationObject"] = notification
            }

            let popup = comp.createObject(null, props)

            if (!popup) {
                console.warn("Не удалось создать окно уведомления")

                if (hasActions)
                    shell.choiceDialogVisible = false

                return
            }

            popup.dismissed.connect(function() {
                if (hasActions)
                    shell.choiceDialogVisible = false

                let idx = shell.activePopups.indexOf(popup)

                if (idx !== -1)
                    shell.activePopups.splice(idx, 1)

                shell.repositionPopups()
            })

            shell.activePopups.push(popup)
            popup.visible = true
            shell.repositionPopups()
        }
    }

    function repositionPopups() {
        let yOffset = 20

        for (let i = 0; i < activePopups.length; i++) {
            let p = activePopups[i]

            if (p && !p.destroyed && p.anchor) {
                p.anchor.rect.y = yOffset
                yOffset += p.implicitHeight + 8
            }
        }
    }

    function activeChoice() {
        for (let i = activePopups.length - 1; i >= 0; i--) {
            const p = activePopups[i]
            if (p && p.hasChoices)
                return p
        }
        return null
    }

    // Невидимый якорь для уведомлений
    PanelWindow {
        id: notifAnchor
        anchors.top: true
        anchors.right: true
        implicitWidth: 1
        implicitHeight: 1
        color: "transparent"
    }


    // ============================================================
    //                          IPC
    // ============================================================
    //   qs ipc call powermenu toggle
    //   qs ipc call workspaceswitcher toggle
    //   qs ipc call notifychoice left|right|accept|cancel
    //   qs ipc call audio menumove

    IpcHandler {
        target: "powermenu"

        function toggle(): void { shell.powerMenuVisible = !shell.powerMenuVisible }
        function open(): void   { shell.powerMenuVisible = true }
        function close(): void  { shell.powerMenuVisible = false }
    }

    IpcHandler {
        target: "workspaceswitcher"

        function toggle(): void { shell.workspaceSwitcherVisible = !shell.workspaceSwitcherVisible }
        function open(): void   { shell.workspaceSwitcherVisible = true }
        function close(): void  { shell.workspaceSwitcherVisible = false }
    }

    IpcHandler {
        target: "notifychoice"

        function left(): void   { const p = shell.activeChoice(); if (p) p.moveSelection(-1) }
        function right(): void  { const p = shell.activeChoice(); if (p) p.moveSelection(1) }
        function accept(): void { const p = shell.activeChoice(); if (p) p.chooseSelected() }
        function cancel(): void { const p = shell.activeChoice(); if (p) p.cancel() }
    }

    IpcHandler {
        target: "audio"

        function menumove(): void { AudioManager.menumove() }
    }


    // ============================================================
    //                   ИНТРО (ФОНТАН ПРИ ЗАПУСКЕ)
    // ============================================================
    // Чтобы отключить интро, поставь visible: false
    // (или удали этот блок вместе с FountainIntro.qml).
    // Пропустить: зажать клавишу C на 0.5 с (сканкод 54 — C на QWERTY).

    Window {
        id: introWindow

        title: "fountain-intro"
        width: Screen.width
        height: Screen.height
        x: 0
        y: 0

        color: "transparent"
        flags: Qt.FramelessWindowHint | Qt.WindowStaysOnTopHint
        visible: false

        Item {
            id: introInput
            anchors.fill: parent
            focus: true

            property bool cPressed: false

            Timer {
                id: skipTimer
                interval: 500
                repeat: false

                onTriggered: {
                    if (introInput.cPressed) {
                        introContent.stopScene()
                        introWindow.close()
                    }
                }
            }

            Keys.onPressed: function(event) {
                if (event.nativeScanCode === 54 && !event.isAutoRepeat) {
                    introInput.cPressed = true
                    skipTimer.start()
                    event.accepted = true
                }
            }

            Keys.onReleased: function(event) {
                if (event.nativeScanCode === 54) {
                    introInput.cPressed = false
                    skipTimer.stop()
                    event.accepted = true
                }
            }

            FountainIntro {
                id: introContent
                anchors.fill: parent

                onSceneFinished: {
                    introContent.stopScene()
                    introWindow.close()
                }
            }
        }
    }


    // ============================================================
    //                  ОКНА НА КАЖДОМ МОНИТОРЕ
    // ============================================================

    Variants {
        model: Quickshell.screens

        Waybar {
            dialogVisible: shell.choiceDialogVisible

            onPowerMenuRequested: {
                shell.powerMenuVisible = !shell.powerMenuVisible
            }
        }
    }

    Variants {
        model: Quickshell.screens

        Visualizer {
        }
    }


    // ============================================================
    //                    ОВЕРЛЕИ (ПО ЗАПРОСУ)
    // ============================================================

    PowerMenu {
        visible: shell.powerMenuVisible
        onCloseRequested: shell.powerMenuVisible = false
    }

    WorkspaceSwitcher {
        visible: shell.workspaceSwitcherVisible
        onCloseRequested: shell.workspaceSwitcherVisible = false
    }
}
