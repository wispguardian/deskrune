import Quickshell
import Quickshell.Wayland
import Quickshell.Io
import QtQuick

PanelWindow {
    id: visualizer
    
    required property var modelData
    screen: modelData

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    margins {
        top: 0
        bottom: 40
        left: 0
        right: 0
    }

    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    focusable: false

    // Реальный Hyprland layer-shell: выше wallpaper, ниже обычных окон.
    WlrLayershell.layer: WlrLayer.Bottom
    WlrLayershell.namespace: "deskrune-visualizer"

    property int barCount: 150
    property int sideWidth: 450

    property real maxLevel: 1

    property real fallSpeed: 0.1

    QtObject {
        id: visualizerState

        property var leftLevels: []
        property bool hasSound: false
        property bool settled: false    // true = всё уже в нуле, обновлять нечего

        function reset() {
            var l = [];
            for (var i = 0; i < visualizer.barCount; i++)
                l.push(0);
            leftLevels = l;
            settled = false;
        }

        function updateFromSpectrum(values) {
            if (!values || values.length === 0)
                return;

            var l = leftLevels.slice();
            var count = Math.min(visualizer.barCount, values.length);
            var active = false;
            var sound = false;

            for (var i = 0; i < count; i++) {
                var v = Number(values[i]) / 100.0;

                if (!isFinite(v))
                    v = 0;

                v = Math.max(0, Math.min(visualizer.maxLevel, v));

                if (v > 0.01)
                    sound = true;

                if (v > l[i])
                    l[i] += (v - l[i]) * 0.55;
                else
                    l[i] = Math.max(v, l[i] - visualizer.fallSpeed);

                if (l[i] > 0)
                    active = true;
            }

            // Тишина и всё уже опустилось: ничего не трогаем, сцена не перерисовывается
            if (!active && settled)
                return;

            settled = !active;
            leftLevels = l;
            hasSound = sound;
        }
    }

Process {
    id: cavaProcess

    command: [
        "cava",
        "-p",
        Quickshell.shellDir + "/config/cava.conf"
    ]

    running: visualizer.visible

    stdout: SplitParser {
        splitMarker: "\n"

        onRead: data => {
            var line = data.trim();

            if (!line)
                return;

            var values = line.split(";");

            if (values.length < visualizer.barCount)
                return;

            visualizerState.updateFromSpectrum(values);
        }
    }
}
Component.onCompleted: visualizerState.reset()

    MergedBars {
        anchors.fill: parent

        barCount: visualizer.barCount
        levels: visualizerState.leftLevels

        sideSize: visualizer.sideWidth
        edgeSize: 250

        showLeft: VisualizerSettings.left
        showRight: VisualizerSettings.right
        showTop: VisualizerSettings.top
        showBottom: VisualizerSettings.bottom
    }

}
