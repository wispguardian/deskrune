import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import QtQuick.Controls




// ============================================================
//                       POWER MENU
// ============================================================

PanelWindow {
    id: powerMenu

    signal closeRequested()

    
    // ========================================================
    //                       SIZE / POSITION
    // ========================================================

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    exclusiveZone: 0

    color: "#cc000000"

    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "quickshell-power-menu"

    WlrLayershell.keyboardFocus:
        visible
        ? WlrKeyboardFocus.Exclusive
        : WlrKeyboardFocus.None


    // ========================================================
    //                       MENU STATE
    // ========================================================

    property int focusedIndex: 0

    // ========================================================
    //                    BRIGHTNESS
    // ========================================================

    property bool settingsOpen: false

    property int laptopBrightness: 32
    property int monitorBrightness: 70
    property int gammaValue: 100

    // Какие ползунки вообще показывать (см. Config.qml)
    readonly property bool laptopSliderEnabled: Config.laptopBacklightDevice !== ""
    readonly property bool monitorSliderEnabled: Config.ddcDisplay > 0
    readonly property bool gammaSliderEnabled: Config.gammaEnabled

    function refreshBrightness() {
        if (laptopSliderEnabled)
            laptopRead.exec([
                "brightnessctl", "-m", "-d", Config.laptopBacklightDevice, "info"
            ])

        if (monitorSliderEnabled)
            monitorRead.exec([
                "ddcutil", "--display", String(Config.ddcDisplay), "getvcp", "10"
            ])

        if (gammaSliderEnabled)
            gammaRead.exec([
                "hyprctl", "hyprsunset", "gamma"
            ])
    }

    function setLaptopBrightness(value) {
        if (!laptopSliderEnabled)
            return

        laptopWrite.exec([
            "brightnessctl",
            "-d", Config.laptopBacklightDevice,
            "set", Math.round(value) + "%"
        ])
    }

    function setMonitorBrightness(value) {
        if (!monitorSliderEnabled)
            return

        monitorWrite.exec([
            "ddcutil",
            "--display", String(Config.ddcDisplay),
            "setvcp", "10", String(Math.round(value))
        ])
    }

    function setGamma(value) {
        if (!gammaSliderEnabled)
            return

        gammaWrite.exec([
            "hyprctl", "hyprsunset", "gamma", String(Math.round(value))
        ])
    }

    // Чтение яркости ноутбука
    Process {
        id: laptopRead

        stdout: StdioCollector {
            onStreamFinished: {
                const match = this.text.match(/(\d+)%/)

                if (match)
                    powerMenu.laptopBrightness = Number(match[1])
            }
        }
    }

    // Чтение яркости внешнего монитора
    Process {
        id: monitorRead

        stdout: StdioCollector {
            onStreamFinished: {
                const match = this.text.match(/current value\s*=\s*(\d+)/)

                if (match)
                    powerMenu.monitorBrightness = Number(match[1])
            }
        }
    }

    // Изменение яркости ноутбука
    Process {
        id: laptopWrite
    }

    // Изменение яркости внешнего монитора
    Process {
        id: monitorWrite
    }

    // Чтение текущей общей гаммы
    Process {
        id: gammaRead

        stdout: StdioCollector {
            onStreamFinished: {
                const match = this.text.match(/(\d+)/)

                if (match)
                    powerMenu.gammaValue = Math.max(0, Math.min(100, Math.round(Number(match[1]))))
            }
        }
    }

    // Изменение общей гаммы
    Process {
        id: gammaWrite
    }

    // Небольшая задержка, чтобы не вызывать hyprctl на каждый пиксель движения
    Timer {
        id: gammaApplyTimer
        interval: 45
        repeat: false

        onTriggered: powerMenu.setGamma(powerMenu.gammaValue)
    }

    // Порядок совпадает с пунктами меню (см. MenuButton ниже).
    // Сами команды настраиваются в Config.qml.
    readonly property var commands: [
        Config.cmdPoweroff,   // 0 ВЫКЛЮЧИТЬ
        Config.cmdReboot,     // 1 ПЕРЕЗАГРУЗИТЬ
        Config.cmdLogout,     // 2 ВЫЙТИ ИЗ СОСУДА
        Config.cmdSuspend,    // 3 СОН
        []                    // 4 НАСТРОЙКА (открывает экран настроек)
    ]

    function activateIndex(idx) {
        if (idx === 4) {
            powerMenu.settingsOpen = true
            powerMenu.refreshBrightness()
            return
        }

        const cmd = commands[idx]

        if (!cmd || cmd.length === 0)
            return

        powerMenu.closeRequested()
        Quickshell.execDetached(cmd)
    }

    function moveFocus(delta) {
        const n = commands.length
        focusedIndex = (focusedIndex + delta + n) % n
    }


    // ========================================================
    //                     CHARACTER STATE
    // ========================================================

    // Персонаж сейчас смотрит прямо на игрока?
    property bool lookingAtPlayer: false
    // Персонаж смотрит на пункты меню.
    property bool lookingAtMenu: false

    // Последняя позиция курсора внутри contentRoot.
    property real cursorX: contentRoot.width / 2
    property real cursorY: contentRoot.height / 2

    // Курсор действительно двигался недавно?
    property bool cursorMoving: false

    function resetIdleLook() {
        idleTimer.restart()
        lookingAtPlayer = false
    }


    // ========================================================
    //                     TIMING / BEHAVIOUR
    // ========================================================

    // --------------------------------------------------------
    // Если мышь долго стоит на месте — персонаж может
    // посмотреть прямо на игрока.
    // --------------------------------------------------------

    Timer {
        id: idleTimer

        interval: 1800
        repeat: false

        onTriggered: {
            if (!powerMenu.visible)
                return

            powerMenu.lookingAtMenu = false
            powerMenu.lookingAtPlayer = true
        }
    }


    // --------------------------------------------------------
    // Сбрасываем cursorMoving после остановки мыши.
    // --------------------------------------------------------

    Timer {
        id: movementTimer

        interval: 120
        repeat: false

        onTriggered: {
            powerMenu.cursorMoving = false
        }
    }


    // --------------------------------------------------------
    // Периодический случайный взгляд прямо на игрока.
    // Не слишком часто, чтобы не выглядело дёргано.
    // --------------------------------------------------------

    Timer {
        id: randomLookTimer

        interval: 9000
        repeat: true
        running: powerMenu.visible

        onTriggered: {
            if (!powerMenu.visible)
                return

            if (powerMenu.cursorMoving)
                return

            // ~25% шанс начать пристально смотреть на игрока.
            if (Math.random() < 0.25) {
                powerMenu.lookingAtMenu = false
                powerMenu.lookingAtPlayer = true
            }
        }
    }
    // ========================================================
    //                    CONTENT ROOT
    // ========================================================

    Item {
        id: contentRoot

        anchors.fill: parent

        opacity: 1

        focus: powerMenu.visible


        // ====================================================
        //                  VISIBILITY HANDLER
        // ====================================================

        Connections {
            target: powerMenu

            function onVisibleChanged() {

                if (powerMenu.visible) {

                    powerMenu.focusedIndex = 0
                    powerMenu.settingsOpen = false

                    powerMenu.lookingAtPlayer = false
                    powerMenu.lookingAtMenu = false

                    powerMenu.cursorX =
                        contentRoot.width / 2

                    powerMenu.cursorY =
                        contentRoot.height / 2

                    // Сначала появляется только затемнение.
                    darkOverlay.opacity = 1

                    // Friend пока полностью невидим.
                    spriteContainer.opacity = 0

                    // Меню появляется после Friend.
                    menuLayout.opacity = 0

                    darkenTimer.restart()

                    contentRoot.forceActiveFocus()

                    idleTimer.restart()

                } else {

                    darkOverlay.opacity = 0
                    spriteContainer.opacity = 0
                    menuLayout.opacity = 0

                    darkenTimer.stop()
                    friendAppearTimer.stop()
                    menuAppearTimer.stop()

                    idleTimer.stop()
                    movementTimer.stop()
                }
            }
        }


        // ====================================================
        //                 OPENING SEQUENCE
        // ====================================================

        // Сначала полностью закрываем экран тьмой.
        Timer {
            id: darkenTimer

            interval: 280
            repeat: false

            onTriggered: {
                spriteContainer.opacity = 1
                friendAppearTimer.restart()
            }
        }

        // Friend плавно проявляется после затемнения.
        Timer {
            id: friendAppearTimer

            interval: 760
            repeat: false

            onTriggered: {
                menuLayout.opacity = 1
            }
        }

        // Небольшая задержка перед появлением меню.
        Timer {
            id: menuAppearTimer

            interval: 0
            repeat: false

            onTriggered: {
                menuLayout.opacity = 1
            }
        }


        // ====================================================
        //                    MOUSE TRACKING
        // ====================================================

        /*
         * HoverHandler здесь используется специально вместо
         * полноэкранного MouseArea.
         *
         * Благодаря этому курсор продолжает отслеживаться,
         * даже когда находится над кнопками меню.
         */

        MouseArea {
            id: cursorTracker

            anchors.fill: parent

            hoverEnabled: true

            acceptedButtons: Qt.NoButton

            z: -1

            onPositionChanged: function(mouse) {

                powerMenu.cursorX = mouse.x
                powerMenu.cursorY = mouse.y

                powerMenu.cursorMoving = true

                movementTimer.restart()
                idleTimer.restart()

                powerMenu.lookingAtPlayer = false
                powerMenu.lookingAtMenu = false
            }
        }


        // ====================================================
        //                     KEY HANDLER
        // ====================================================

        Keys.onPressed: function(event) {

            // ------------------------------------------------
            // Закрытие
            // ------------------------------------------------

            if (event.key === Qt.Key_Escape ||
                event.key === Qt.Key_X) {

                powerMenu.closeRequested()

                event.accepted = true
                return
            }


            // ------------------------------------------------
            // Вверх / влево
            // ------------------------------------------------

            if (event.key === Qt.Key_Up ||
                event.key === Qt.Key_Left) {

                powerMenu.moveFocus(-1)

                powerMenu.lookingAtMenu = true
                powerMenu.resetIdleLook()

                AudioManager.menumove()

                event.accepted = true
                return
            }


            // ------------------------------------------------
            // Вниз / вправо
            // ------------------------------------------------

            if (event.key === Qt.Key_Down ||
                event.key === Qt.Key_Right) {

                powerMenu.moveFocus(1)
                powerMenu.lookingAtMenu = true
                powerMenu.resetIdleLook()
                AudioManager.menumove()

                event.accepted = true
                return
            }


            // ------------------------------------------------
            // Enter / Z
            // ------------------------------------------------

            if (event.key === Qt.Key_Return ||
                event.key === Qt.Key_Enter ||
                event.key === Qt.Key_Z) {

                powerMenu.activateIndex(
                    powerMenu.focusedIndex
                )

                event.accepted = true
                return
            }

            if (powerMenu.settingsOpen &&
                (event.key === Qt.Key_Escape || event.key === Qt.Key_X)) {

                powerMenu.settingsOpen = false
                event.accepted = true
                return
            }
        }


        // ====================================================
        //                     DARK OVERLAY
        // ====================================================

        Rectangle {
            id: darkOverlay

            anchors.fill: parent

            color: "#000000"

            opacity: 0

            z: -10

            Behavior on opacity {
                NumberAnimation {
                    duration: 280
                    easing.type: Easing.OutCubic
                }
            }
        }


// ====================================================
//                     SPRITE
// ====================================================

Item {
    id: spriteContainer

    anchors.fill: parent

    opacity: 0

    Behavior on opacity {
        NumberAnimation {
            duration: 760
            easing.type: Easing.InOutCubic
        }
    }

    property int spriteFrame: 0

    // =================================================
    //              ORIGINAL SPRITE SIZE
    // =================================================

    // Базовое разрешение, под которое
    // изначально выставлены координаты глаз.
    readonly property real baseWidth: 2560
    readonly property real baseHeight: 1440

    // Масштаб текущего спрайта относительно оригинала.
    readonly property real scaleX:
        width / baseWidth

    readonly property real scaleY:
        height / baseHeight

    // Для элементов, которые должны сохранять
    // одинаковый размер по X/Y.
    readonly property real uniformScale:
        Math.min(scaleX, scaleY)


    // =================================================
    //                    BODY
    // =================================================

    Image {
        id: characterSprite

        anchors.fill: parent

        source: spriteContainer.spriteFrame === 0
            ? Qt.resolvedUrl("assets/friend_noEYE_full.png")
            : Qt.resolvedUrl("assets/friend_noEYE2_full.png")

        fillMode: Image.Stretch
        smooth: false
        mipmap: false
    }


    // =================================================
    //                 FRAME ANIMATION
    // =================================================

    Timer {
        interval: 300
        running: powerMenu.visible
        repeat: true

        onTriggered: {
            spriteContainer.spriteFrame =
                spriteContainer.spriteFrame === 0 ? 1 : 0
        }
    }


    // =================================================
    //                 CURSOR POSITION
    // =================================================

    property point cursorInSprite:
        contentRoot.mapToItem(
            spriteContainer,
            powerMenu.cursorX,
            powerMenu.cursorY
        )


    // =================================================
    //                     LEFT EYE
    // =================================================

    Item {
        id: leftEye

        // Координаты глаза в оригинале 2560×1440.
        // При изменении размера спрайта они масштабируются.
        x: 1128 * spriteContainer.scaleX
        y: 340 * spriteContainer.scaleY

        // Размер области глаза.
        // Здесь поставь реальные размеры глаза,
        // если захочешь точнее настроить позицию зрачка.
        width: 100 * spriteContainer.scaleX
        height: 100 * spriteContainer.scaleY

        property point center:
            Qt.point(
                x + width / 2,
                y + height / 2
            )


        // ----------------------------------------
        // Направление взгляда
        // ----------------------------------------

        property real targetX:
            powerMenu.lookingAtPlayer
            ? center.x
            : spriteContainer.cursorInSprite.x

        property real targetY:
            powerMenu.lookingAtPlayer
            ? center.y
            : powerMenu.lookingAtMenu
                ? center.y + 100000 * spriteContainer.scaleY
                : spriteContainer.cursorInSprite.y


        property real dx:
            targetX - center.x

        property real dy:
            targetY - center.y


        // ----------------------------------------
        // Нормализованный вектор
        // ----------------------------------------

        property real distance:
            Math.sqrt(
                dx * dx +
                dy * dy
            )


        // ----------------------------------------
        // Максимальное движение зрачка
        // ----------------------------------------

        readonly property real maxOffset:
            16 * spriteContainer.uniformScale


        property real targetOffsetX:
            distance > maxOffset
            ? dx / distance * maxOffset
            : dx

        property real targetOffsetY:
            distance > maxOffset
            ? dy / distance * maxOffset
            : dy


        // ----------------------------------------
        // ЗРАЧОК
        // ----------------------------------------

        Rectangle {
            id: leftPupil

            width: 50 * spriteContainer.uniformScale
            height: 50 * spriteContainer.uniformScale

            radius: width / 2

            color: "black"

            x:
                (leftEye.width - width) / 2
                + leftEye.targetOffsetX

            y:
                (leftEye.height - height) / 2
                + leftEye.targetOffsetY


            Behavior on x {
                NumberAnimation {
                    duration: 90
                    easing.type: Easing.OutCubic
                }
            }

            Behavior on y {
                NumberAnimation {
                    duration: 90
                    easing.type: Easing.OutCubic
                }
            }
        }
    }


    // =================================================
    //                     RIGHT EYE
    // =================================================

    Item {
        id: rightEye

        // Координаты второго глаза
        // в оригинале 2560×1440.
        x: 1320 * spriteContainer.scaleX
        y: 340 * spriteContainer.scaleY

        width: 100 * spriteContainer.scaleX
        height: 100 * spriteContainer.scaleY

        property point center:
            Qt.point(
                x + width / 2,
                y + height / 2
            )


        // ----------------------------------------
        // Направление взгляда
        // ----------------------------------------

        property real targetX:
            powerMenu.lookingAtPlayer
            ? center.x
            : spriteContainer.cursorInSprite.x

        property real targetY:
            powerMenu.lookingAtPlayer
            ? center.y
            : powerMenu.lookingAtMenu
                ? center.y + 100000 * spriteContainer.scaleY
                : spriteContainer.cursorInSprite.y


        property real dx:
            targetX - center.x

        property real dy:
            targetY - center.y


        // ----------------------------------------
        // Нормализованный вектор
        // ----------------------------------------

        property real distance:
            Math.sqrt(
                dx * dx +
                dy * dy
            )


        // ----------------------------------------
        // Максимальное движение зрачка
        // ----------------------------------------

        readonly property real maxOffset:
            16 * spriteContainer.uniformScale


        property real targetOffsetX:
            distance > maxOffset
            ? dx / distance * maxOffset
            : dx

        property real targetOffsetY:
            distance > maxOffset
            ? dy / distance * maxOffset
            : dy


        // ----------------------------------------
        // ЗРАЧОК
        // ----------------------------------------

        Rectangle {
            id: rightPupil

            width: 50 * spriteContainer.uniformScale
            height: 50 * spriteContainer.uniformScale

            radius: width / 2

            color: "black"

            x:
                (rightEye.width - width) / 2
                + rightEye.targetOffsetX

            y:
                (rightEye.height - height) / 2
                + rightEye.targetOffsetY


            Behavior on x {
                NumberAnimation {
                    duration: 90
                    easing.type: Easing.OutCubic
                }
            }

            Behavior on y {
                NumberAnimation {
                    duration: 90
                    easing.type: Easing.OutCubic
                }
            }
        }
    }
}


        // ====================================================
        //                        MENU
        // ====================================================

        ColumnLayout {
            id: menuLayout

            visible: !powerMenu.settingsOpen

            opacity: 0

            Behavior on opacity {
                NumberAnimation {
                    duration: 350
                    easing.type: Easing.OutCubic
                }
            }

            anchors.horizontalCenter: parent.horizontalCenter

            anchors.verticalCenter: parent.verticalCenter

            anchors.verticalCenterOffset: 170

            spacing: 8


            // =================================================
            //                  MENU BUTTON
            // =================================================

            component MenuButton: Item {

                id: btn

                width: 300
                height: 42


                // ------------------------------------------------
                // Индекс
                // ------------------------------------------------

                property int index: -1


                // ------------------------------------------------
                // Текст
                // ------------------------------------------------

                property string label: ""


                // ------------------------------------------------
                // Фокус клавиатуры
                // ------------------------------------------------

                readonly property bool focused:
                    powerMenu.focusedIndex === index


                // ------------------------------------------------
                // Наведение мышью
                // ------------------------------------------------

                property bool hovered: false


                readonly property bool active:
                    focused || hovered


                // ------------------------------------------------
                // HEART CURSOR
                // ------------------------------------------------

                Image {
                    id: heart

                    width: 28
                    height: 28

                    anchors.right:
                        labelText.left

                    anchors.rightMargin: 4

                    anchors.verticalCenter:
                        parent.verticalCenter


                    fillMode: Image.PreserveAspectFit

                    smooth: false
                    mipmap: false

                    visible: btn.active

                    opacity:
                        btn.active
                        ? 1
                        : 0


                    Behavior on opacity {
                        NumberAnimation {
                            duration: 80
                        }
                    }
                }


                // ------------------------------------------------
                // LABEL
                // ------------------------------------------------

                Text {
                    id: labelText

                    anchors.horizontalCenter:
                        parent.horizontalCenter

                    anchors.verticalCenter:
                        parent.verticalCenter

                    text: btn.label

                    color:
                        btn.active
                        ? "#ffff00"
                        : "#888888"

                    font.pixelSize: 20

                    font.bold: true


                    Behavior on color {
                        ColorAnimation {
                            duration: 80
                        } 
                    }
                }


                // ------------------------------------------------
                // MOUSE
                // ------------------------------------------------

                MouseArea {
                    anchors.fill: parent

                    hoverEnabled: true

                    onEntered: {

                        btn.hovered = true

                        AudioManager.menumove()

                        powerMenu.focusedIndex =
                            btn.index
                    }

                    onExited: {
                        btn.hovered = false
                    }

                    onClicked: {

                        powerMenu.focusedIndex =
                            btn.index

                        powerMenu.activateIndex(
                            btn.index
                        )
                    }
                }
            }


            // =================================================
            //                     OPTIONS
            // =================================================

            MenuButton {
                index: 0
                label: "ВЫКЛЮЧИТЬ"
            }

            MenuButton {
                index: 1
                label: "ПЕРЕЗАГРУЗИТЬ"
            }

            MenuButton {
                index: 2
                label: "ВЫЙТИ ИЗ СОСУДА"
            }

            MenuButton {
                index: 3
                label: "СОН"
            }
            MenuButton {
                index: 4
                label: "НАСТРОЙКА"
            }

        }

        ColumnLayout {
            id: settingsLayout

            visible: powerMenu.settingsOpen

            anchors.horizontalCenter: parent.horizontalCenter
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: 170

            width: 340
            spacing: 18

            opacity: visible ? 1 : 0

            Behavior on opacity {
                NumberAnimation { duration: 250 }
            }

            Text {
                text: "НАСТРОЙКИ"
                color: "#ffff00"
                font.pixelSize: 24
                font.bold: true
                Layout.alignment: Qt.AlignHCenter
            }

            // НОУТБУК
            Text {
                visible: powerMenu.laptopSliderEnabled
                text: Config.laptopLabel + " — " + powerMenu.laptopBrightness + "%"
                color: "white"
                font.pixelSize: 17
                Layout.alignment: Qt.AlignHCenter
            }

            Slider {
                id: laptopSlider

                visible: powerMenu.laptopSliderEnabled
                Layout.fillWidth: true

                from: 1
                to: 100
                stepSize: 1

                value: powerMenu.laptopBrightness

                onMoved: powerMenu.laptopBrightness = Math.round(value)

                onPressedChanged: {
                    if (!pressed)
                        powerMenu.setLaptopBrightness(value)
                }
            }

            // ВНЕШНИЙ МОНИТОР
            Text {
                visible: powerMenu.monitorSliderEnabled
                text: Config.monitorLabel + " — " + powerMenu.monitorBrightness + "%"
                color: "white"
                font.pixelSize: 17
                Layout.alignment: Qt.AlignHCenter
            }

            Slider {
                id: monitorSlider

                visible: powerMenu.monitorSliderEnabled
                Layout.fillWidth: true

                from: 1
                to: 100
                stepSize: 1

                value: powerMenu.monitorBrightness

                onMoved: powerMenu.monitorBrightness = Math.round(value)

                onPressedChanged: {
                    if (!pressed)
                        powerMenu.setMonitorBrightness(value)
                }
            }

            // ОБЩАЯ ГАММА
            Text {
                visible: powerMenu.gammaSliderEnabled
                text: "ОБЩАЯ ГАММА — " + powerMenu.gammaValue + "%"
                color: "white"
                font.pixelSize: 17
                Layout.alignment: Qt.AlignHCenter
            }

            Slider {
                id: gammaSlider

                visible: powerMenu.gammaSliderEnabled
                Layout.fillWidth: true

                from: 10
                to: 100
                stepSize: 1

                value: powerMenu.gammaValue

                onMoved: {
                    powerMenu.gammaValue = Math.round(value)
                    gammaApplyTimer.restart()
                }

                onPressedChanged: {
                    if (!pressed)
                        gammaApplyTimer.restart()
                }
            }

                        // ВИЗУАЛИЗАТОР
            Text {
                text: "ВИЗУАЛИЗАТОР"
                color: "white"
                font.pixelSize: 17
                Layout.alignment: Qt.AlignHCenter
            }

            RowLayout {
                Layout.alignment: Qt.AlignHCenter
                spacing: 10

                component VizToggle: Item {
                    id: tgl

                    property string label: ""
                    property bool on: false
                    signal toggled()

                    implicitWidth: 74
                    implicitHeight: 34

                    Rectangle {
                        anchors.fill: parent
                        color: "transparent"
                        border.width: 2
                        border.color: tgl.on ? "#ffff00" : "#888888"
                    }

                    Text {
                        anchors.centerIn: parent
                        text: tgl.label
                        color: tgl.on ? "#ffff00" : "#888888"
                        font.pixelSize: 15
                        font.bold: true
                    }

                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        onEntered: AudioManager.menumove()
                        onClicked: tgl.toggled()
                    }
                }

                VizToggle {
                    label: "ЛЕВО"
                    on: VisualizerSettings.left
                    onToggled: VisualizerSettings.left = !VisualizerSettings.left
                }
                VizToggle {
                    label: "ПРАВО"
                    on: VisualizerSettings.right
                    onToggled: VisualizerSettings.right = !VisualizerSettings.right
                }
                VizToggle {
                    label: "ВЕРХ"
                    on: VisualizerSettings.top
                    onToggled: VisualizerSettings.top = !VisualizerSettings.top
                }
                VizToggle {
                    label: "НИЗ"
                    on: VisualizerSettings.bottom
                    onToggled: VisualizerSettings.bottom = !VisualizerSettings.bottom
                }
            }

            Item {
                Layout.preferredHeight: 8
            }

            // НАЗАД
            Item {
                width: 300
                height: 42
                Layout.alignment: Qt.AlignHCenter

                Text {
                    anchors.centerIn: parent

                    text: "← НАЗАД"
                    color: "#ffff00"
                    font.pixelSize: 20
                    font.bold: true
                }

                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true

                    onEntered: AudioManager.menumove()

                    onClicked: {
                        powerMenu.settingsOpen = false
                        powerMenu.focusedIndex = 0
                    }
                }
            }
        }

    }
}