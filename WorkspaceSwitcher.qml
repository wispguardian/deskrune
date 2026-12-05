import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland


// ============================================================
//                    WORKSPACE SWITCHER
//            "TV ROOM" — комната с телевизорами
//          (в духе Card Castle из DELTARUNE)
// ============================================================
//
// Полноэкранный оверлей со "стеной телевизоров". Стена целиком
// 2 ряда x N столбцов (по числу воркспейсов), видно за раз
// 2x3 — остальное открывается горизонтальным скроллом колонки
// за колонкой, без разбивки на страницы.
//
// Каждый телик показывает НАСТОЯЩЕЕ превью окна через
// ScreencopyView (нужен Hyprland с включённым
// hyprland-toplevel-export-v1 (Quickshell должен быть собран
// с поддержкой этого протокола).
//
// Открывается по IPC: qs ipc call workspaceswitcher toggle
// ============================================================

PanelWindow {
    id: switcher

    signal closeRequested()


    // ========================================================
    //                    SIZE / LAYER
    // ========================================================

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    exclusiveZone: 0

    color: '#000000'

    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "quickshell-workspace-switcher"

    WlrLayershell.keyboardFocus:
        visible
        ? WlrKeyboardFocus.Exclusive
        : WlrKeyboardFocus.None


    // ========================================================
    //                 СЕТКА / КОЛИЧЕСТВО
    // ========================================================

    // Всего воркспейсов в "стене". Поменяй под себя.
    property int workspaceCount: 10

    // Сколько РЯДОВ высотой стена (по умолчанию 2, как в игре).
    property int visibleRows: 2

    // Сколько СТОЛБЦОВ видно одновременно в вьюпорте
    // (в игре — 3, то есть 2x3 на экран).
    property int visibleCols: 3

    // Сколько столбцов в стене всего (считается само).
    readonly property int totalCols:
        Math.max(1, Math.ceil(workspaceCount / visibleRows))


    // ========================================================
    //                   СОСТОЯНИЕ ФОКУСА
    // ========================================================

    property int focusedCol: 0
    property int focusedRow: 0

    // Левый видимый столбец вьюпорта (скроллится плавно,
    // по одному столбцу — не "страницами").
    property int scrollCol: 0

    readonly property int focusedWorkspaceId:
        switcher.focusedCol * switcher.visibleRows + switcher.focusedRow + 1


    // ========================================================
    //           ПУТЬ К СПРАЙТУ РАМКИ — ПОДСТАВЬ СВОЙ
    // ========================================================

    // Спрайты корпусов: отдельный для верхнего и нижнего ряда.
    // PNG должны иметь прозрачную область экрана.
    property string topTvFrameSource: "assets/boxes-tv.png"
    property string bottomTvFrameSource: "assets/boxes-tv2.png"

    // Размер/смещение корпусов верхнего ряда.
    property real topFrameScaleX: 1.0
    property real topFrameScaleY: 1.1
    property real topFrameOffsetX: 0
    property real topFrameOffsetY: -68

    // Размер/смещение корпусов нижнего ряда.
    property real bottomFrameScaleX: 1.0
    property real bottomFrameScaleY: 0.91
    property real bottomFrameOffsetX: 0
    property real bottomFrameOffsetY: -10

    // Геометрия самой сетки (масштабируется целиком).
    property real gridScaleX: 1.2
    property real gridScaleY: 1.2
    property real gridSpacingX: 28
    property real gridSpacingY: 28
    // Вертикальный запас для выступающих антенн/корпусов.
    // По горизонтали область всё равно строго обрезается до 3 колонок.
    property real spriteVerticalBleed: 140

    // Отступы канала от границ ячейки — для совмещения с экраном PNG.
    property real screenInsetLeft: 35
    property real screenInsetTop: -3
    property real screenInsetRight: 35
    property real screenInsetBottom: 25

    // Рамка выбранного/наведённого канала. Она не привязана
    // к screen: размер и смещение задаются независимо.
    property real selectionScaleX: 0.85
    property real selectionScaleY: 0.67
    property real selectionOffsetX: 0
    property real selectionOffsetY: -20
    property real selectionBorderWidth: 5
    property color selectionBorderColor: "#ffe600"

    // В каких единицах Hyprland отдаёт at/size окон
    // (hyprctl clients):
    //   "logical"  — как в раскладке (по умолчанию; именно так
    //                работает Hyprland при дробном scale 1.25)
    //   "physical" — в пикселях матрицы (делим на scale монитора)
    // Если превью окон всё ещё не того размера — поменяй на
    // "physical".
    property string geoUnits: "logical"

    // Печатает в лог quickshell числа по каждому окну (размер
    // монитора, scale, at/size). Если масштаб всё ещё кривой —
    // скинь мне эти строки, и я подгоню точно.
    property bool debugGeometry: true


    // ========================================================
    //                      УТИЛИТЫ
    // ========================================================

    function clamp(v, lo, hi) {
        return Math.max(lo, Math.min(hi, v))
    }

    function workspaceById(id) {
        const list = Hyprland.workspaces.values

        for (let i = 0; i < list.length; i++) {
            if (list[i].id === id)
                return list[i]
        }

        return null
    }

    function switchTo(id) {
        // ws.activate() внутри себя шлёт старый формат
        // "workspace %1", который в Lua-конфиге Hyprland
        // (configProvider: lua) больше не работает — нужен
        // явный вызов через hl.dsp.focus(...). Поэтому не
        // используем .activate() вообще, а диспатчим сами,
        // с учётом того, какой конфиг сейчас активен.

        if (Hyprland.usingLua) {
            Hyprland.dispatch('hl.dsp.focus({ workspace = "' + id + '" })')
        } else {
            // Воркспейс ещё не создан — Hyprland создаст
            // его сам при переключении (classic-синтаксис).
            Hyprland.dispatch("workspace " + id)
        }

        AudioManager.select()
        switcher.closeRequested()
    }


    // ========================================================
    //                     НАВИГАЦИЯ
    // ========================================================

    // Держит выбранный столбец внутри видимого окна вьюпорта,
    // сдвигая прокрутку максимум на один столбец за раз —
    // именно поэтому это ощущается как скролл, а не листание
    // целых страниц.
    function updateScroll() {
        let sc = switcher.scrollCol

        if (switcher.focusedCol < sc)
            sc = switcher.focusedCol

        if (switcher.focusedCol > sc + switcher.visibleCols - 1)
            sc = switcher.focusedCol - switcher.visibleCols + 1

        switcher.scrollCol = switcher.clamp(
            sc, 0, Math.max(0, switcher.totalCols - switcher.visibleCols)
        )
    }

    function moveFocus(dCol, dRow) {
        if (dRow !== 0) {
            switcher.focusedRow =
                (switcher.focusedRow + dRow + switcher.visibleRows) % switcher.visibleRows
        }

        if (dCol !== 0) {
            switcher.focusedCol = switcher.clamp(
                switcher.focusedCol + dCol, 0, switcher.totalCols - 1
            )
        }

        // Последний столбец может быть неполным (например,
        // 10 воркспейсов / 2 ряда = ровно 5, но если бы было
        // нечётное число — нижний телик последней колонки не
        // существовал бы). На случай таких чисел — подстрахуемся.
        if (switcher.focusedWorkspaceId > switcher.workspaceCount)
            switcher.focusedRow = 0

        switcher.updateScroll()
        AudioManager.menumove()
    }


    // ========================================================
    //                 ОДИН ТЕЛЕВИЗОР ("КАНАЛ")
    // ========================================================

    component TvCell: Item {
        id: cell

        required property int columnIndex
        required property int rowIndex
        required property int workspaceId

        readonly property var ws:
            switcher.workspaceById(cell.workspaceId)

        readonly property bool occupied: cell.ws !== null

        readonly property int windowCount:
            cell.occupied ? cell.ws.toplevels.values.length : 0

        readonly property bool focused:
            switcher.focusedCol === cell.columnIndex &&
            switcher.focusedRow === cell.rowIndex


        // ----------------------------------------------------
        // ЛЁГКИЙ "ВКЛЮЧЁННЫЙ" ПОДЪЁМ ПРИ ФОКУСЕ
        // ----------------------------------------------------

        scale: cell.focused ? 1.0 : 1.0

        Behavior on scale {
            NumberAnimation {
                duration: 0
                easing.type: Easing.OutCubic
            }
        }


        // ----------------------------------------------------
        // ЭКРАН (НАСТОЯЩЕЕ ПРЕВЬЮ ВОРКСПЕЙСА)
        // ----------------------------------------------------

        Rectangle {
            id: screen

            anchors {
                left: parent.left
                right: parent.right
                top: parent.top
                bottom: parent.bottom

                leftMargin: switcher.screenInsetLeft
                rightMargin: switcher.screenInsetRight
                topMargin: switcher.screenInsetTop
                bottomMargin: switcher.screenInsetBottom
            }

            color: '#00000000'
            clip: true


            // ------------------------------------------------
            // МИНИ-КОПИЯ РАБОЧЕГО СТОЛА
            //
            // Показываем ВСЕ окна воркспейса сразу, каждое на
            // своём реальном месте и с реальным размером
            // (масштабируем геометрию окна от монитора к
            // размеру экрана телика). Играет (live) только
            // фокусный телик — остальные держат стоп-кадр, как
            // будто канал "на паузе", пока на него не
            // переключились.
            // ------------------------------------------------

            Item {
                id: miniDesktop
                anchors.fill: parent

                visible: cell.occupied
                clip: true

                readonly property var mon: cell.occupied ? cell.ws.monitor : null

                // ЛОГИЧЕСКИЙ размер монитора (после scale). Берём у
                // Quickshell-экрана с тем же именем — он всегда в
                // логических пикселях. Запасной вариант —
                // физический размер / scale.
                readonly property var shellScreen: {
                    if (!mon) return null
                    for (let i = 0; i < Quickshell.screens.length; i++) {
                        if (Quickshell.screens[i].name === mon.name)
                            return Quickshell.screens[i]
                    }
                    return null
                }

                readonly property real monScale:
                    (mon && mon.scale > 0) ? mon.scale : 1

                readonly property real monW:
                    shellScreen ? shellScreen.width
                    : (mon ? mon.width / monScale : 1920)

                readonly property real monH:
                    shellScreen ? shellScreen.height
                    : (mon ? mon.height / monScale : 1080)

                readonly property real monX: mon ? mon.x : 0
                readonly property real monY: mon ? mon.y : 0

                // Делитель для geo.at/geo.size (см. switcher.geoUnits).
                readonly property real geoDiv:
                    switcher.geoUnits === "physical" ? monScale : 1

                // Один общий масштаб (не растягиваем по осям) и
                // центрирование — пропорции монитора сохраняются.
                readonly property real k:
                    Math.min(width / monW, height / monH)

                // Холст в логических пикселях монитора; сжимаем его
                // целиком, так окна ложатся на свои реальные места.
                Item {
                    id: canvas

                    width: miniDesktop.monW
                    height: miniDesktop.monH

                    scale: miniDesktop.k
                    transformOrigin: Item.TopLeft

                    x: (miniDesktop.width - width * miniDesktop.k) / 2
                    y: (miniDesktop.height - height * miniDesktop.k) / 2

                    Rectangle {
                        anchors.fill: parent
                        color: "#0a0a0a"
                    }

                Repeater {
                    // Плитки живут ТОЛЬКО пока меню открыто: при каждом
                    // открытии создаются заново — новые сессии захвата
                    // и свежая геометрия окон, без хвостов от старых
                    // потоков (после resize они "протухают").
                    model: (cell.occupied && switcher.visible)
                        ? cell.ws.toplevels.values
                        : []

                    delegate: Item {
                        id: winTile

                        required property var modelData
                        required property int index

                        // Сырые данные геометрии окна из Hyprland
                        // (обновляются через Hyprland.refreshToplevels()).
                        readonly property var geo: winTile.modelData.lastIpcObject

                        readonly property bool hasGeo:
                            !!(winTile.geo && winTile.geo.at && winTile.geo.size)

                        // Координаты в логических пикселях монитора —
                        // холст canvas сам сожмёт их до размера телика.
                        x: winTile.hasGeo
                            ? winTile.geo.at[0] / miniDesktop.geoDiv - miniDesktop.monX
                            : 0

                        y: winTile.hasGeo
                            ? winTile.geo.at[1] / miniDesktop.geoDiv - miniDesktop.monY
                            : 0

                        width: winTile.hasGeo
                            ? Math.max(4, winTile.geo.size[0] / miniDesktop.geoDiv)
                            : miniDesktop.monW

                        height: winTile.hasGeo
                            ? Math.max(4, winTile.geo.size[1] / miniDesktop.geoDiv)
                            : miniDesktop.monH

                        Component.onCompleted: {
                            if (switcher.debugGeometry)
                                console.log("[WS-SWITCHER] ws", cell.workspaceId,
                                    "| title:", winTile.modelData.title,
                                    "| monitor w/h:", miniDesktop.mon ? miniDesktop.mon.width : "?",
                                    miniDesktop.mon ? miniDesktop.mon.height : "?",
                                    "| scale:", miniDesktop.monScale,
                                    "| shellScreen:", miniDesktop.shellScreen ? miniDesktop.shellScreen.width : "?",
                                    miniDesktop.shellScreen ? miniDesktop.shellScreen.height : "?",
                                    "| at:", winTile.hasGeo ? winTile.geo.at : "none",
                                    "| size:", winTile.hasGeo ? winTile.geo.size : "none")
                        }

                        z: winTile.index


                        // ------------------------------------
                        // ПОДЛОЖКА / ФОЛЛБЭК НА НАЗВАНИЕ ОКНА
                        // (пока нет кадра, или протокол захвата
                        // окон недоступен на этой сборке)
                        // ------------------------------------

                        Rectangle {
                            anchors.fill: parent
                            color: "#1a1a1a"
                            visible: !winPreview.visible

                            Text {
                                anchors.centerIn: parent
                                width: parent.width - 4

                                text: winTile.modelData.title

                                color: "#999999"
                                font.pixelSize: 9

                                horizontalAlignment: Text.AlignHCenter
                                elide: Text.ElideRight
                                wrapMode: Text.NoWrap
                            }
                        }


                        // ------------------------------------
                        // ЖИВОЙ/СТОП-КАДР ЭТОГО ОКНА
                        // ------------------------------------

                        ScreencopyView {
                            id: winPreview
                            anchors.fill: parent

                            // Hyprland обрывает live-поток захвата
                            // при ресайзе/пересоздании поверхности
                            // окна (сигнал stopped). wantsLive — то,
                            // каким поток ДОЛЖЕН быть; live может
                            // кратковременно принудительно сбрасываться
                            // для перезапуска потока.
                            property bool wantsLive: switcher.visible

                            captureSource: winTile.modelData.wayland
                            live: wantsLive
                            paintCursor: false

                            visible: hasContent

                            Component.onCompleted: {
                                if (switcher.debugGeometry && !captureSource)
                                    console.log("[WS-SWITCHER] нет wayland-хэндла у окна:",
                                        winTile.modelData.title)
                            }

                            onStopped: {
                                // Поток оборвался (например, после
                                // ресайза окна) — перезапускаем, если
                                // телик всё ещё должен "играть".
                                if (winPreview.wantsLive) {
                                    winPreview.live = false
                                    restartTimer.restart()
                                }
                            }

                            Timer {
                                id: restartTimer
                                interval: 60
                                repeat: false

                                onTriggered: {
                                    // Восстанавливаем live как ПРИВЯЗКУ
                                    // к wantsLive (а не статичным
                                    // значением) — иначе после первого
                                    // же обрыва потока live перестанет
                                    // реагировать на смену фокуса.
                                    winPreview.live = Qt.binding(
                                        function() { return winPreview.wantsLive }
                                    )
                                }
                            }
                        }
                    }
                }
                }
            }


            // ------------------------------------------------
            // СТАТИКА НА "ПУСТЫХ" КАНАЛАХ
            // ------------------------------------------------

            Item {
                id: staticNoise
                anchors.fill: parent
                visible: !cell.occupied
                
                opacity: 1

                Timer {
                    interval: 90
                    running: staticNoise.visible
                    repeat: true

                    onTriggered: {
                        for (let i = 0; i < noiseRepeater.count; i++) {
                            const item = noiseRepeater.itemAt(i)

                            if (item)
                                item.opacity = Math.random() * 0.8
                        }
                    }
                }

                Grid {

                    anchors.fill: parent
                    anchors {
                        topMargin: 11
                    }
                    columns: 20
                    rows: 10
                    opacity: 1

                    Repeater {
                        id: noiseRepeater
                        model: 200

                        delegate: Rectangle {
                            width: screen.width / 20
                            height: screen.height / 12
                            opacity: 1
                            color: Math.random() > 0.5 ? "#ffffff" : "#333333"
                        }
                    }
                }
            }


            Text {
                anchors.centerIn: parent

                text: "NO SIGNAL"
                visible: !cell.occupied

                color: "#777777"
                font.family: "Greater Determination Mono"
                font.bold: true
                font.pixelSize: 13
            }


            // ------------------------------------------------
            // НОМЕР КАНАЛА (поверх превью, с подложкой
            // для читаемости на любом фоне)
            // ------------------------------------------------

            Rectangle {
                anchors {
                    top: parent.top
                    left: parent.left
                    margins: 3
                }

                width: chLabel.width + 6
                height: chLabel.height + 2

                color: "#99000000"

                Text {
                    id: chLabel
                    anchors.centerIn: parent

                    // text: "CH " + cell.workspaceId

                    color:
                        cell.focused
                        ? "#ffff00"
                        : (cell.occupied ? "#00eaff" : "#555555")

                    font.family: "Greater Determination Mono"
                    font.bold: true
                    font.pixelSize: 12
                }
            }
        }


        // ----------------------------------------------------
        // КОРПУС ТЕЛЕВИЗОРА — ПОВЕРХ ПРЕВЬЮ КАНАЛА
        // PNG должен иметь прозрачную область экрана.
        // Размер/позиция настраиваются свойствами выше.
        // ----------------------------------------------------



        // ----------------------------------------------------
        // МЫШЬ
        // ----------------------------------------------------

        MouseArea {
            anchors.fill: parent
            hoverEnabled: true

            onEntered: {
                if (!cell.focused) {
                    switcher.focusedCol = cell.columnIndex
                    switcher.focusedRow = cell.rowIndex
                    switcher.updateScroll()
                    AudioManager.menumove()
                }
            }

            onClicked: switcher.switchTo(cell.workspaceId)
        }
    }


    // ========================================================
    //                    CONTENT ROOT
    // ========================================================

    Item {
        id: contentRoot
        anchors.fill: parent
        focus: switcher.visible


        // ----------------------------------------------------
        // ПОЯВЛЕНИЕ / СКРЫТИЕ
        // ----------------------------------------------------

        Connections {
            target: switcher

            function onVisibleChanged() {
                if (switcher.visible) {
                    // Геометрия окон (at/size в lastIpcObject)
                    // обновляется только по явному запросу —
                    // без этого миниатюры окон могут "врать"
                    // про позицию/размер.
                    Hyprland.refreshToplevels()
                    refreshAgainTimer.restart()

                    // Открываемся на текущем активном воркспейсе.
                    const focused = Hyprland.focusedWorkspace
                    const id = focused ? focused.id : 1

                    switcher.focusedCol = Math.floor((id - 1) / switcher.visibleRows)
                    switcher.focusedRow = (id - 1) % switcher.visibleRows

                    switcher.scrollCol = switcher.clamp(
                        switcher.focusedCol - 1,
                        0,
                        Math.max(0, switcher.totalCols - switcher.visibleCols)
                    )

                    darkOverlay.opacity = 0.12
                    tvRoom.opacity = 1
                    tvRoom.scale = 1

                    contentRoot.forceActiveFocus()
                } else {
                    darkOverlay.opacity = 0
                    tvRoom.opacity = 0
                    tvRoom.scale = 0.92
                }
            }
        }


        // Повторное обновление геометрии вскоре после открытия:
        // первый refreshToplevels асинхронный, и окна, которые
        // меняли размер, могли ещё не успеть обновиться.
        Timer {
            id: refreshAgainTimer
            interval: 250
            repeat: false
            onTriggered: if (switcher.visible) Hyprland.refreshToplevels()
        }


        // ----------------------------------------------------
        // КЛАВИАТУРА
        // ----------------------------------------------------

        Keys.onPressed: function(event) {
            if (event.key === Qt.Key_Escape || event.key === Qt.Key_X) {
                switcher.closeRequested()
                event.accepted = true
                return
            }

            if (event.key === Qt.Key_Left) {
                switcher.moveFocus(-1, 0)
                event.accepted = true
                return
            }

            if (event.key === Qt.Key_Right) {
                switcher.moveFocus(1, 0)
                event.accepted = true
                return
            }

            if (event.key === Qt.Key_Up) {
                switcher.moveFocus(0, -1)
                event.accepted = true
                return
            }

            if (event.key === Qt.Key_Down) {
                switcher.moveFocus(0, 1)
                event.accepted = true
                return
            }

            if (event.key === Qt.Key_Return ||
                event.key === Qt.Key_Enter ||
                event.key === Qt.Key_Z) {

                switcher.switchTo(switcher.focusedWorkspaceId)
                event.accepted = true
                return
            }
        }


        // ----------------------------------------------------
        // ЗАТЕМНЕНИЕ ФОНА
        // ----------------------------------------------------

        Rectangle {
            id: darkOverlay
            anchors.fill: parent
            color: "#000000"
            opacity: 0
            z: -10

            Behavior on opacity {
                NumberAnimation {
                    duration: 220
                    easing.type: Easing.OutCubic
                }
            }
        }


        // ----------------------------------------------------
        //         "СТЕНА" ТЕЛЕВИЗОРОВ — ЕДИНЫЙ СКРОЛЛ
        // ----------------------------------------------------

        Item {
            id: tvRoom

            anchors.centerIn: parent

            width: Math.min(parent.width * 0.84, 1400) * switcher.gridScaleX
            height: Math.min(parent.height * 0.62, 640) * switcher.gridScaleY

            clip: false

            opacity: 0
            scale: 0.92

            Behavior on opacity {
                NumberAnimation { duration: 260; easing.type: Easing.OutCubic }
            }

            Behavior on scale {
                NumberAnimation { duration: 260; easing.type: Easing.OutBack }
            }

            readonly property real cellWidth:
                (width - switcher.gridSpacingX * (switcher.visibleCols - 1)) / switcher.visibleCols

            readonly property real cellHeight:
                (height - switcher.gridSpacingY * (switcher.visibleRows - 1)) / switcher.visibleRows


            // Горизонтальный вьюпорт: слева/справа видны ровно 3 колонки.
            // По вертикали добавлен запас для антенн, выступающих за ячейки.
            Item {
                id: horizontalViewport

                x: 0
                y: -switcher.spriteVerticalBleed
                width: tvRoom.width
                height: tvRoom.height + switcher.spriteVerticalBleed * 2
                clip: true

                // Каналы и корпуса находятся в одном scrollContent,
                // поэтому прокручиваются строго синхронно одним transform.
                Item {
                    id: scrollContent
                    y: switcher.spriteVerticalBleed

                width: switcher.totalCols * (tvRoom.cellWidth + switcher.gridSpacingX)
                    - switcher.gridSpacingX
                height: tvRoom.height

                x: -switcher.scrollCol * (tvRoom.cellWidth + switcher.gridSpacingX)

                Behavior on x {
                    NumberAnimation {
                        duration: 0
                        easing.type: Easing.OutCubic
                    }
                }

                // Вся стена целиком, по колонкам. Скроллится на
                // ширину одной колонки за раз — никаких "страниц".
                Row {
                    id: columnsRow

                height: tvRoom.height
                spacing: switcher.gridSpacingX

                Repeater {
                    model: switcher.totalCols

                    delegate: Column {
                        id: colItem

                        required property int index

                        width: tvRoom.cellWidth
                        spacing: switcher.gridSpacingY

                        Repeater {
                            model: switcher.visibleRows

                            delegate: Item {
                                id: slot

                                required property int index

                                width: tvRoom.cellWidth
                                height: tvRoom.cellHeight

                                readonly property int wsId:
                                    colItem.index * switcher.visibleRows + slot.index + 1

                                TvCell {
                                    anchors.fill: parent

                                    visible: slot.wsId <= switcher.workspaceCount

                                    columnIndex: colItem.index
                                    rowIndex: slot.index
                                    workspaceId: slot.wsId
                                }
                            }
                        }
                    }
                }
            }

            // ЕДИНЫЙ ВЕРХНИЙ СЛОЙ: рамки выделения и корпуса всех ТВ.
            // Он расположен после ВСЕХ каналов, поэтому увеличенные
            // спрайты не перекрываются соседними TvCell.
            Item {
                id: frameOverlay
                anchors.fill: parent
                clip: false
                z: 20

                Repeater {
                    model: switcher.workspaceCount

                    delegate: Item {
                        id: frameLayer
                        required property int index

                        readonly property int col: Math.floor(index / switcher.visibleRows)
                        readonly property int row: index % switcher.visibleRows
                        readonly property bool focused: switcher.focusedCol === col && switcher.focusedRow === row
                        readonly property bool topRow: row === 0

                        x: col * (tvRoom.cellWidth + switcher.gridSpacingX)
                        y: row * (tvRoom.cellHeight + switcher.gridSpacingY)
                        width: tvRoom.cellWidth
                        height: tvRoom.cellHeight

                        Rectangle {
                            z: 5
                            visible: frameLayer.focused
                            color: "transparent"
                            border.color: switcher.selectionBorderColor
                            border.width: switcher.selectionBorderWidth
                            width: parent.width * switcher.selectionScaleX
                            height: parent.height * switcher.selectionScaleY
                            x: (parent.width - width) / 2 + switcher.selectionOffsetX
                            y: (parent.height - height) / 2 + switcher.selectionOffsetY
                        }

                        Image {
                            z: 10
                            enabled: false
                            readonly property string framePath: frameLayer.topRow
                                ? switcher.topTvFrameSource : switcher.bottomTvFrameSource
                            readonly property real scaleX: frameLayer.topRow
                                ? switcher.topFrameScaleX : switcher.bottomFrameScaleX
                            readonly property real scaleY: frameLayer.topRow
                                ? switcher.topFrameScaleY : switcher.bottomFrameScaleY
                            readonly property real offsetX: frameLayer.topRow
                                ? switcher.topFrameOffsetX : switcher.bottomFrameOffsetX
                            readonly property real offsetY: frameLayer.topRow
                                ? switcher.topFrameOffsetY : switcher.bottomFrameOffsetY
                            visible: framePath.length > 0
                            source: visible ? Qt.resolvedUrl(framePath) : ""
                            width: parent.width * scaleX
                            height: parent.height * scaleY
                            x: (parent.width - width) / 2 + offsetX
                            y: (parent.height - height) / 2 + offsetY
                            fillMode: Image.Stretch
                            smooth: false
                            asynchronous: true
                        }
                    }
                }
            }
            }
        }
    }
}
}