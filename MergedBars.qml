import QtQuick

Item {
    id: root

    property var levels: []
    property int barCount: 86

    property bool showLeft: true
    property bool showRight: true
    property bool showTop: false
    property bool showBottom: false

    property real sideSize: 450     // длина палочек слева/справа
    property real edgeSize: 450     // длина палочек сверху/снизу

    property real barHeight: 18
    property real minWidth: 10
    property real border: 3
    property real radius: barHeight

    // Если cava выдаёт мало кадров и движение дёрганое, поставь true
    property bool animate: false
    property int animDuration: 80

    // Толщина считается один раз (зависит только от размера окна)
    readonly property real thickSide: Math.max(barHeight, height / barCount + border * 2)
    readonly property real thickEdge: Math.max(barHeight, width / barCount + border * 2)

    component Bar: Rectangle {
        id: bar

        required property Item host
        required property int index
        property int side: 0        // 0 лево, 1 право, 2 верх, 3 низ
        property real inset: 0      // 0 для белого слоя, border для чёрного

        readonly property bool horiz: side < 2
        readonly property bool flipped: side === 1 || side === 3
        readonly property real th: horiz ? host.thickSide : host.thickEdge
        readonly property real span: horiz ? host.height : host.width
        readonly property real pos: (index + 0.5) * (span / host.barCount) - th / 2 + inset

        property real len: Math.max(0,
            Math.max(host.minWidth,
                (host.levels[index] || 0) * (horiz ? host.sideSize : host.edgeSize))
            - inset + host.radius)

        Behavior on len {
            enabled: bar.host.animate
            NumberAnimation { duration: bar.host.animDuration; easing.type: Easing.OutCubic }
        }

        width: horiz ? len : th - inset * 2
        height: horiz ? th - inset * 2 : len
        x: horiz ? (flipped ? host.width - len + host.radius : -host.radius) : pos
        y: horiz ? pos : (flipped ? host.height - len + host.radius : -host.radius)

        radius: Math.max(0, host.radius - inset)
        antialiasing: false
    }

    // 1-й проход: все белые
    Repeater { model: root.showLeft   ? root.barCount : 0; Bar { host: root; side: 0; color: "#ffffff"; z: 0 } }
    Repeater { model: root.showRight  ? root.barCount : 0; Bar { host: root; side: 1; color: "#ffffff"; z: 0 } }
    Repeater { model: root.showTop    ? root.barCount : 0; Bar { host: root; side: 2; color: "#ffffff"; z: 0 } }
    Repeater { model: root.showBottom ? root.barCount : 0; Bar { host: root; side: 3; color: "#ffffff"; z: 0 } }

    // 2-й проход: все чёрные поверх
    Repeater { model: root.showLeft   ? root.barCount : 0; Bar { host: root; side: 0; inset: root.border; color: "#000000"; z: 1 } }
    Repeater { model: root.showRight  ? root.barCount : 0; Bar { host: root; side: 1; inset: root.border; color: "#000000"; z: 1 } }
    Repeater { model: root.showTop    ? root.barCount : 0; Bar { host: root; side: 2; inset: root.border; color: "#000000"; z: 1 } }
    Repeater { model: root.showBottom ? root.barCount : 0; Bar { host: root; side: 3; inset: root.border; color: "#000000"; z: 1 } }
}
