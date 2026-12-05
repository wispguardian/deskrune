/***************************************************************************
* ... (your license header)
***************************************************************************/
import QtQuick 2.0
import QtQuick.Controls 2.15
import QtMultimedia 5.15
import SddmComponents 2.0

Rectangle {
    width: 640
    height: 480

    LayoutMirroring.enabled: Qt.locale().textDirection == Qt.RightToLeft
    LayoutMirroring.childrenInherit: true

    property int sessionIndex: session.index
    property int menuState: 0

    property int soulIconSize: 50
    property string systemFont: "Greater Determination Mono"

    MediaPlayer {
        id: backgroundMusic
        source: "sounds/deltarune_01 ANOTHER HIM.mp3"
        volume: 1
        loops: MediaPlayer.Infinite
    }

    FontLoader {
        id: determinationFont
        source: "fonts/greater-determination-mono.otf"
    }

    TextConstants { id: textConstants }

    Connections {
        target: sddm
        onLoginSucceeded: {}
        onInformationMessage: {}
        onLoginFailed: { pw_entry.text = "" }
    }

    // Фоновая анимация (НЕ ТРОГАТЬ ядрён батон!)
    Rectangle {
        anchors.fill: parent
        color: "black"

        Item {
            id: gameArea
            anchors.centerIn: parent
            clip: true
            width: parent.width * 0.8
            height: parent.height

            Image {
                id: mainBg
                anchors.centerIn: parent
                source: "deapth2.png"
                width: parent.width * 2.8
                height: parent.height * 2.8
                fillMode: Image.PreserveAspectFit
                opacity: 0.3
                onStatusChanged: {
                    if (status == Image.Error && source != config.defaultBackground) {
                        source = config.defaultBackground
                    }
                }
                NumberAnimation on opacity {
                    id: opacityAnim1
                    from: 0.4; to: 0.0
                    duration: 15000
                    loops: Animation.Infinite
                    running: false
                    easing.type: Easing.InOutQuad
                }
            }

            Repeater {
                model: 20
                Image {
                    anchors.centerIn: parent
                    width: mainBg.width
                    height: mainBg.height
                    fillMode: Image.PreserveAspectFit
                    source: "deapth2.png"
                    opacity: 0.0
                    scale: 0.5
                    onStatusChanged: {
                        if (status == Image.Error && source != config.defaultBackground) {
                            source = config.defaultBackground
                        }
                    }
                    Component.onCompleted: delayTimer.start()

                    Timer {
                        id: delayTimer
                        interval: index * 1500
                        onTriggered: {
                            scaleAnim.start()
                            opacityAnim.start()
                        }
                    }

                    NumberAnimation on scale {
                        id: scaleAnim
                        from: 0.4; to: 1.3
                        duration: 10000
                        loops: Animation.Infinite
                        running: false
                        easing.type: Easing.InOutQuad
                    }

                    NumberAnimation on opacity {
                        id: opacityAnim
                        from: 0.3; to: 0.0
                        duration: 10000
                        loops: Animation.Infinite
                        running: false
                        easing.type: Easing.InOutQuad
                    }
                }
            }
        }
    }

    // ================= ГЛАВНОЕ МЕНЮ =================
    Item {
        id: menuScreen
        anchors.fill: parent
        visible: menuState == 0 || menuState == 1
        focus: true

        property int selectedButton: 0
        property bool layoutReady: false
        property bool heartAnimEnabled: false   // <-- новое

        property var buttonActions: [
            function() { menuState = 2; pw_entry.forceActiveFocus() },
            function() { menuState = 1 },
            function() { sddm.reboot() },
            function() { sddm.powerOff() }
        ]

        Component.onCompleted: {
            // 1-й тик: раскладка готова, координаты уже правильные, но анимация ещё выключена
            Qt.callLater(function() {
                menuScreen.layoutReady = true
                // 2-й тик: включаем анимацию — теперь все последующие перемещения плавные
                Qt.callLater(function() { menuScreen.heartAnimEnabled = true })
            })
        }

        Keys.onPressed: {
            if (menuState == 0) {
                if (event.key === Qt.Key_Up) {
                    selectedButton = (selectedButton - 1 + 4) % 4;
                    event.accepted = true;
                } else if (event.key === Qt.Key_Down) {
                    selectedButton = (selectedButton + 1) % 4;
                    event.accepted = true;
                } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter || event.key === Qt.Key_Z) {
                    buttonActions[selectedButton]();
                    event.accepted = true;
                } else if (event.key === Qt.Key_X) {
                    event.accepted = true;
                }
            } else if (menuState == 1) {
                if (event.key === Qt.Key_Up) {
                    settingsColumn.selectedSetting = (settingsColumn.selectedSetting - 1 + 2) % 2;
                    event.accepted = true;
                } else if (event.key === Qt.Key_Down) {
                    settingsColumn.selectedSetting = (settingsColumn.selectedSetting + 1) % 2;
                    event.accepted = true;
                } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter || event.key === Qt.Key_Z) {
                    if (settingsColumn.selectedSetting == 1) {
                        menuState = 0;
                        menuScreen.forceActiveFocus();
                    }
                    event.accepted = true;
                } else if (event.key === Qt.Key_X) {
                    menuState = 0;
                    menuScreen.forceActiveFocus();
                    event.accepted = true;
                }
            }
        }

        Rectangle {
            anchors.fill: parent
            color: "#00000000"
        }

        // Главное меню
        Item {
            anchors.fill: parent
            visible: menuState == 0

            Column {
                id: mainMenuColumn
                anchors.centerIn: parent
                spacing: 24

                // Кнопка 1: НАЧАТЬ ИГРУ
                Item {
                    width: 280; height: 48
                    anchors.horizontalCenter: parent.horizontalCenter
                    Row {
                        id: mainRow0
                        anchors.centerIn: parent
                        spacing: 10
                        Image {
                            source: "images/heart_depth.png"
                            width: soulIconSize; height: soulIconSize
                            anchors.verticalCenter: parent.verticalCenter
                            opacity: 0
                        }
                        Text {
                            text: "НАЧАТЬ ИГРУ"
                            color: menuScreen.selectedButton == 0 ? "yellow" : "white"
                            font.pixelSize: 26
                            font.family: systemFont
                            anchors.verticalCenter: parent.verticalCenter
                        }
                    }
                }

                // Кнопка 2: НАСТРОЙКИ
                Item {
                    width: 280; height: 48
                    anchors.horizontalCenter: parent.horizontalCenter
                    Row {
                        id: mainRow1
                        anchors.centerIn: parent
                        spacing: 10
                        Image {
                            source: "images/heart_depth.png"
                            width: soulIconSize; height: soulIconSize
                            anchors.verticalCenter: parent.verticalCenter
                            opacity: 0
                        }
                        Text {
                            text: "НАСТРОЙКИ"
                            color: menuScreen.selectedButton == 1 ? "yellow" : "white"
                            font.pixelSize: 26
                            font.family: systemFont
                            anchors.verticalCenter: parent.verticalCenter
                        }
                    }
                }

                // Кнопка 3: ПЕРЕЗАГРУЗКА
                Item {
                    width: 280; height: 48
                    anchors.horizontalCenter: parent.horizontalCenter
                    Row {
                        id: mainRow2
                        anchors.centerIn: parent
                        spacing: 10
                        Image {
                            source: "images/heart_depth.png"
                            width: soulIconSize; height: soulIconSize
                            anchors.verticalCenter: parent.verticalCenter
                            opacity: 0
                        }
                        Text {
                            text: "ПЕРЕЗАГРУЗКА"
                            color: menuScreen.selectedButton == 2 ? "yellow" : "white"
                            font.pixelSize: 26
                            font.family: systemFont
                            anchors.verticalCenter: parent.verticalCenter
                        }
                    }
                }

                // Кнопка 4: ВЫЙТИ
                Item {
                    width: 280; height: 48
                    anchors.horizontalCenter: parent.horizontalCenter
                    Row {
                        id: mainRow3
                        anchors.centerIn: parent
                        spacing: 10
                        Image {
                            source: "images/heart_depth.png"
                            width: soulIconSize; height: soulIconSize
                            anchors.verticalCenter: parent.verticalCenter
                            opacity: 0
                        }
                        Text {
                            text: "ВЫЙТИ"
                            color: menuScreen.selectedButton == 3 ? "yellow" : "white"
                            font.pixelSize: 26
                            font.family: systemFont
                            anchors.verticalCenter: parent.verticalCenter
                        }
                    }
                }
            }

            // Одно сердце плавно перемещается между пунктами меню.
            Image {
                id: movingMainHeart
                source: "images/heart_depth.png"
                width: soulIconSize
                height: soulIconSize
                z: 10
                property var targetRows: [mainRow0, mainRow1, mainRow2, mainRow3]

                x: menuScreen.layoutReady
                ? targetRows[menuScreen.selectedButton].mapToItem(menuScreen, 0, 0).x
                : 0
                y: menuScreen.layoutReady
                ? targetRows[menuScreen.selectedButton].mapToItem(menuScreen, 0, 0).y + (48 - height) / 2
                : 0

                visible: menuState == 0 && menuScreen.layoutReady

                Behavior on x {
                    enabled: menuScreen.heartAnimEnabled   // <-- вот тут ключ
                    NumberAnimation { duration: 400; easing.type: Easing.OutCubic }
                }
                Behavior on y {
                    enabled: menuScreen.heartAnimEnabled
                    NumberAnimation { duration: 400; easing.type: Easing.OutCubic }
                }
            }
        }

        // Подменю настроек
        Item {
            anchors.fill: parent
            visible: menuState == 1

            Column {
                id: settingsColumn
                anchors.centerIn: parent
                spacing: 40

                property int selectedSetting: 0

                Text {
                    text: "НАСТРОЙКИ"
                    color: "white"
                    font.pixelSize: 32
                    font.bold: true
                    font.family: systemFont
                    anchors.horizontalCenter: parent.horizontalCenter
                }

                Row {
                    id: settingsSessionRow
                    spacing: 10
                    anchors.horizontalCenter: parent.horizontalCenter
                    Image {
                        source: "images/heart_depth.png"
                        width: soulIconSize; height: soulIconSize
                        anchors.verticalCenter: parent.verticalCenter
                        opacity: 0
                    }
                    Text {
                        text: "Сессия:"
                        color: settingsColumn.selectedSetting == 0 ? "yellow" : "white"
                        font.pixelSize: 24
                        font.family: systemFont
                        anchors.verticalCenter: parent.verticalCenter
                    }
                    ComboBox {
                        id: session
                        width: 180
                        model: sessionModel
                        index: sessionModel.lastIndex
                        font.pixelSize: 24
                        font.family: systemFont
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }

                // Кнопка НАЗАД
                Item {
                    id: settingsBackItem
                    width: 180; height: 60
                    anchors.horizontalCenter: parent.horizontalCenter
                    Row {
                        id: settingsBackRow
                        anchors.centerIn: parent
                        spacing: 10
                        Image {
                            source: "images/heart_depth.png"
                            width: soulIconSize; height: soulIconSize
                            anchors.verticalCenter: parent.verticalCenter
                            opacity: 0
                        }
                        Text {
                            text: "НАЗАД"
                            color: settingsColumn.selectedSetting == 1 ? "yellow" : "white"
                            font.pixelSize: 24
                            font.family: systemFont
                            anchors.verticalCenter: parent.verticalCenter
                        }
                    }
                }
            }

            // Сердце для подменю настроек.
            Image {
                id: movingSettingsHeart
                source: "images/heart_depth.png"
                width: soulIconSize
                height: soulIconSize
                z: 10
                property var targetRows: [settingsSessionRow, settingsBackRow]

                x: menuScreen.layoutReady
                   ? targetRows[settingsColumn.selectedSetting].mapToItem(menuScreen, 0, 0).x
                   : 0
                y: menuScreen.layoutReady
                   ? targetRows[settingsColumn.selectedSetting].mapToItem(menuScreen, 0, 0).y
                     + (targetRows[settingsColumn.selectedSetting].height - height) / 2
                   : 0

                visible: menuState == 1 && menuScreen.layoutReady

                Behavior on x {
                    NumberAnimation { duration: 180; easing.type: Easing.OutCubic }
                }
                Behavior on y {
                    NumberAnimation { duration: 180; easing.type: Easing.OutCubic }
                }
            }
        }
    }

    // ================= ЭКРАН ВХОДА =================
    Item {
        id: loginScreen
        anchors.fill: parent
        visible: menuState == 2
        focus: true

        property real baseY: parent.height * 0.3
        property real moveSpeed: 0.02
        property real amplitudeX: 25
        property real amplitudeY: 20
        property real dx: 0
        property real dy: 0

        // Кто сейчас в фокусе — на того и летит сердце
        property int currentTarget: {
            if (backButton.activeFocus)   return 2;
            if (loginButton.activeFocus)  return 3;
            if (pw_entry.activeFocus)     return 1;
            if (user_entry.activeFocus)   return 0;
            return 1; // по умолчанию — пароль (он получает фокус при входе)
        }

        Timer {
            id: moveTimer
            interval: 30
            running: menuState == 2
            repeat: true
            property real t: 0
            onTriggered: {
                t += loginScreen.moveSpeed
                loginScreen.dx = Math.sin(t) * loginScreen.amplitudeX
                loginScreen.dy = Math.sin(2 * t) * loginScreen.amplitudeY * 0.5
            }
        }

        Repeater {
            model: 6
            Image {
                source: "images/vessel.png"
                width: 500
                height: 300
                fillMode: Image.PreserveAspectFit

                x: parent.width / 2 - width / 2 + loginScreen.dx
                y: loginScreen.baseY + loginScreen.dy

                opacity: 0.0
                scale: 0.5

                Component.onCompleted: delayTimer.start()

                Timer {
                    id: delayTimer
                    interval: index * 600
                    onTriggered: {
                        scaleAnim.start()
                        opacityAnim.start()
                    }
                }

                NumberAnimation on scale {
                    id: scaleAnim
                    from: 1
                    to: 1.2
                    duration: 2000
                    loops: Animation.Infinite
                    running: false
                    easing.type: Easing.InOutQuad
                }

                NumberAnimation on opacity {
                    id: opacityAnim
                    from: 0.6
                    to: 0.0
                    duration: 2000
                    loops: Animation.Infinite
                    running: false
                    easing.type: Easing.InOutQuad
                }
            }
        }

        Image {
            id: loginImage
            source: "images/vessel.png"
            width: 500
            height: 300
            fillMode: Image.PreserveAspectFit
            x: parent.width / 2 - width / 2 + loginScreen.dx
            y: loginScreen.baseY + loginScreen.dy
        }

        Keys.onPressed: {
            if (event.key === Qt.Key_Z) {
                if (!user_entry.activeFocus && !pw_entry.activeFocus) {
                    sddm.login(user_entry.text, pw_entry.text, sessionIndex);
                    event.accepted = true;
                }
            } else if (event.key === Qt.Key_X) {
                menuState = 0;
                menuScreen.forceActiveFocus();
                playMoveSound();
                event.accepted = true;
            }
        }

        Column {
            anchors.horizontalCenter: parent.horizontalCenter
            y: loginScreen.baseY + loginImage.height + 40
            spacing: 15
            width: 300

            Row {
                id: userRow
                spacing: 10
                width: parent.width
                Image {
                    source: "images/heart_depth.png"
                    width: soulIconSize; height: soulIconSize
                    anchors.verticalCenter: parent.verticalCenter
                    opacity: 0    // теперь вместо неё — летающее сердце
                }
                Text {
                    text: "Сосуд:"
                    color: user_entry.activeFocus ? "yellow" : "white"
                    font.pixelSize: 24
                    font.family: systemFont
                    anchors.verticalCenter: parent.verticalCenter
                }
                TextField {
                    id: user_entry
                    width: 150; height: 60
                    anchors.verticalCenter: parent.verticalCenter
                    font.pixelSize: 24
                    font.family: systemFont
                    color: activeFocus ? "yellow" : "white"
                    background: Item {}
                    KeyNavigation.backtab: backButton; KeyNavigation.tab: pw_entry
                    KeyNavigation.up: backButton
                    KeyNavigation.down: pw_entry

                    Keys.onPressed: {
                        if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter || event.key === Qt.Key_Z) {
                            pw_entry.forceActiveFocus()
                            event.accepted = true;
                        } else if (event.key === Qt.Key_Down) {
                            pw_entry.forceActiveFocus()
                            event.accepted = true;
                        } else if (event.key === Qt.Key_Up) {
                            backButton.forceActiveFocus()
                            event.accepted = true;
                        }
                    }
                }
            }

            Row {
                id: pwRow
                spacing: 10
                width: parent.width
                Image {
                    source: "images/heart_depth.png"
                    width: soulIconSize; height: soulIconSize
                    anchors.verticalCenter: parent.verticalCenter
                    opacity: 0    // теперь вместо неё — летающее сердце
                }
                Text {
                    text: "Пароль:"
                    color: pw_entry.activeFocus ? "yellow" : "white"
                    font.pixelSize: 24
                    font.family: systemFont
                    anchors.verticalCenter: parent.verticalCenter
                }
                TextField {
                    id: pw_entry
                    width: 150; height: 60
                    anchors.verticalCenter: parent.verticalCenter
                    echoMode: TextInput.Password
                    font.pixelSize: 24
                    font.family: systemFont
                    color: activeFocus ? "yellow" : "white"
                    background: Item {}
                    KeyNavigation.backtab: user_entry; KeyNavigation.tab: loginButton
                    KeyNavigation.up: user_entry
                    KeyNavigation.down: loginButton

                    Keys.onPressed: {
                        if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter || event.key === Qt.Key_Z) {
                            sddm.login(user_entry.text, pw_entry.text, sessionIndex)
                            event.accepted = true;
                        } else if (event.key === Qt.Key_Up) {
                            user_entry.forceActiveFocus()
                            event.accepted = true;
                        } else if (event.key === Qt.Key_Down) {
                            loginButton.forceActiveFocus()
                            event.accepted = true;
                        }
                    }
                }
            }

            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 60

                Rectangle {
                    id: backButton
                    width: 100; height: 35
                    color: "transparent"
                    Row {
                        id: backButtonRow
                        anchors.centerIn: parent
                        spacing: 8
                        Image {
                            source: "images/heart_depth.png"
                            width: soulIconSize; height: soulIconSize
                            anchors.verticalCenter: parent.verticalCenter
                            opacity: 0
                        }
                        Text {
                            text: "НАЗАД"
                            color: parent.parent.activeFocus ? "yellow" : "white"
                            font.pixelSize: 24
                            font.family: systemFont
                            anchors.verticalCenter: parent.verticalCenter
                        }
                    }

                    Keys.onPressed: {
                        if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter || event.key === Qt.Key_Z) {
                            menuState = 0;
                            menuScreen.forceActiveFocus();
                            event.accepted = true;
                        }
                    }
                    KeyNavigation.right: loginButton
                    KeyNavigation.tab: loginButton
                    KeyNavigation.up: pw_entry
                }

                Rectangle {
                    id: loginButton
                    width: 100; height: 35
                    color: "transparent"
                    Row {
                        id: loginButtonRow
                        anchors.centerIn: parent
                        spacing: 8
                        Image {
                            source: "images/heart_depth.png"
                            width: soulIconSize; height: soulIconSize
                            anchors.verticalCenter: parent.verticalCenter
                            opacity: 0
                        }
                        Text {
                            text: "ВОЙТИ"
                            color: parent.parent.activeFocus ? "yellow" : "white"
                            font.pixelSize: 24
                            font.family: systemFont
                            anchors.verticalCenter: parent.verticalCenter
                        }
                    }

                    Keys.onPressed: {
                        if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter || event.key === Qt.Key_Z) {
                            sddm.login(user_entry.text, pw_entry.text, sessionIndex)
                            event.accepted = true;
                        }
                    }
                    KeyNavigation.backtab: pw_entry; KeyNavigation.tab: backButton
                    KeyNavigation.left: backButton
                    KeyNavigation.up: pw_entry
                }
            }
        }

        // Летающее сердце на экране логина — плавно перелетает между
        // полями и кнопками в зависимости от того, что сейчас в фокусе.
        Image {
            id: movingLoginHeart
            source: "images/heart_depth.png"
            width: soulIconSize
            height: soulIconSize
            z: 10

            property var targetItems: [userRow, pwRow, backButtonRow, loginButtonRow]

            x: menuScreen.layoutReady
               ? targetItems[loginScreen.currentTarget].mapToItem(loginScreen, 0, 0).x
               : 0
            y: menuScreen.layoutReady
               ? targetItems[loginScreen.currentTarget].mapToItem(loginScreen, 0, 0).y
                 + (targetItems[loginScreen.currentTarget].height - height) / 2
               : 0

            visible: menuState == 2 && menuScreen.layoutReady

            Behavior on x {
                NumberAnimation { duration: 200; easing.type: Easing.OutCubic }
            }
            Behavior on y {
                NumberAnimation { duration: 200; easing.type: Easing.OutCubic }
            }
        }
    }

    Component.onCompleted: {
        backgroundMusic.play()
        menuState = 0
    }
}