import QtQuick

Item {
    id: root
    anchors.fill: parent

    // --- Настройки (можно менять извне) ---
    property bool active: false
    property real spawnY: parent.height / 2  // высота старта (по умолчанию центр)
    property real initialSize: 4              // начальный размер (маленький)
    property real maxSize: 40                 // максимальный размер
    property real growthTime: 2.0             // время (сек) до половины максимального размера
    property real spawnInterval: 80           // мс между появлением новых частиц
    property int maxParticles: 10000

    // --- Модель ---
    property ListModel particlesModel: ListModel { }

    // --- Белый слой (контур) ---
    Repeater {
        id: whiteRepeater
        model: root.particlesModel
        delegate: Rectangle {
            x: model.x - model.currentSize / 2
            y: model.y - model.currentSize / 2
            width: model.currentSize
            height: model.currentSize
            radius: width / 2
            color: "white"
            antialiasing: false
            z: 0
        }
    }

    // --- Чёрный слой (заливка) ---
    Repeater {
        id: blackRepeater
        model: root.particlesModel
        delegate: Rectangle {
            x: model.x - model.innerSize / 2
            y: model.y - model.innerSize / 2
            width: model.innerSize
            height: model.innerSize
            radius: width / 2
            color: "black"
            antialiasing: false
            z: 1
        }
    }

    // --- Таймер обновления ---
    Timer {
        id: updateTimer
        interval: 16
        running: root.active
        repeat: true
        onTriggered: {
            var delta = interval / 1000.0;
            for (var i = 0; i < particlesModel.count; i++) {
                var p = particlesModel.get(i);
                // Движение
                p.x += p.vx * delta;
                p.y += p.vy * delta;

                // Увеличиваем возраст
                p.age += delta;

                // Вычисляем размер по гиперболе
                var size = root.initialSize + (root.maxSize - root.initialSize) * (p.age / (p.age + root.growthTime));
                // Ограничим, чтобы не превышал maxSize
                if (size > root.maxSize) size = root.maxSize;
                p.currentSize = size;
                p.innerSize = size - 8; // толщина контура 2 пикселя (4/2)

                // Если улетели за экран – возвращаем в точку старта
                if (p.y < -p.currentSize || p.x < -p.currentSize || p.x > root.width + p.currentSize) {
                    p.x = root.width / 2;
                    p.y = root.spawnY;   // используем настраиваемую высоту
                    p.vx = (Math.random() - 0.5) * 150;
                    p.vy = -100 - Math.random() * 250;
                    p.age = 0;           // сбрасываем возраст
                    p.currentSize = root.initialSize;
                    p.innerSize = root.initialSize - 4;
                }

                // Обновляем модель
                particlesModel.setProperty(i, "x", p.x);
                particlesModel.setProperty(i, "y", p.y);
                particlesModel.setProperty(i, "vx", p.vx);
                particlesModel.setProperty(i, "vy", p.vy);
                particlesModel.setProperty(i, "age", p.age);
                particlesModel.setProperty(i, "currentSize", p.currentSize);
                particlesModel.setProperty(i, "innerSize", p.innerSize);
            }
        }
    }

    // --- Таймер спавна новых частиц ---
    Timer {
        id: spawnTimer
        interval: root.spawnInterval
        running: root.active
        repeat: true
        onTriggered: {
            var size = root.initialSize;
            var innerSize = size - 4;
            particlesModel.append({
                x: root.width / 2,
                y: root.spawnY,
                vx: (Math.random() - 0.5) * 120,
                vy: -150 - Math.random() * 250,
                age: 0,
                currentSize: size,
                innerSize: innerSize
            });

            if (particlesModel.count > root.maxParticles) {
                particlesModel.remove(0);
            }
        }
    }

    function reset() {
        particlesModel.clear()

        for (var i = 0; i < 20; i++) {
            var size = root.initialSize
            var innerSize = size - 4

            particlesModel.append({
                x: root.width / 2 + (Math.random() - 0.5) * 20,
                y: root.spawnY,
                vx: (Math.random() - 0.5) * 120,
                vy: -150 - Math.random() * 250,
                age: 0,
                currentSize: size,
                innerSize: innerSize
            })
        }
    }

    function stop() {
        root.active = false
        updateTimer.stop()
        spawnTimer.stop()
    }

    function clear() {
        particlesModel.clear()
    }

    Component.onCompleted: {
        if (root.active)
            reset()
    }
}