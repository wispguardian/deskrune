import QtQuick
import Quickshell
import QtMultimedia
import "components/balls"

Item {
    id: root
    signal sceneFinished()
    anchors.fill: parent

    // --- Параметры спрайта ---
    readonly property int frameWidth: 180
    readonly property int frameHeight: 260
    readonly property string spriteSheetAttack: Qt.resolvedUrl("assets/fountain/kris-move-left.png")
    readonly property string spriteSheetWalkLeft: Qt.resolvedUrl("assets/fountain/kris-create.png")
    readonly property string spriteSheetTreshinka: Qt.resolvedUrl("assets/fountain/treshinka.png")
    readonly property string spriteStars: Qt.resolvedUrl("assets/fountain/starsKris.png")
    readonly property int totalFrameCount: 15
    readonly property int attackStartFrame: 13
    readonly property int attackFrameCount: 4
    readonly property int attackFrameDuration: 200
    readonly property int attackEndFrame: attackStartFrame + attackFrameCount - 1

    property bool sceneStopped: false


    

    function stopParticles() {
        fountainParticles.active = false;
        fountainParticles.visible = false;
        // Дополнительно очищаем модель, чтобы освободить память
        fountainParticles.particlesModel.clear();
    }
    function stopScene() {
        sceneStopped = true

        fountainParticles.stop()
        fountainParticles.clear()
        fountainParticles.visible = false
    }
    // -----------------------------------------

    // Чёрный фон
    Rectangle {
        id: ya
        anchors.fill: parent
        color: "black"
    }

    // --- Контейнер для удара (180x260) ---

    // бьющий крис
    Item {
        id: krisAttackContainer
        width: root.frameWidth
        height: root.frameHeight
        x: parent.width / 2 - width / 2 + 16
        y: parent.height / 2 - height / 2
        z: 3
        visible: false

        AnimatedSprite {
            id: krisSprite
            anchors.fill: parent
            source: root.spriteSheetWalkLeft
            frameWidth: 180
            frameHeight: 260
            frameCount: root.totalFrameCount
            frameDuration: root.attackFrameDuration
            running: false
            interpolate: false
            loops: 1
        }
    }

    // ходящий крис
    Item {
        id: krisWalkContainer
        width: 98
        height: 118
        x: parent.width + width*2
        y: parent.height / 2 - 42
        visible: true

        AnimatedSprite {
            id: krisSpriteWalk
            source: spriteSheetAttack
            frameWidth: 100
            frameHeight: 136
            frameCount: 2
            frameDuration: 200
            running: false
            interpolate: false
            loops: Animation.Infinite
        }
        NumberAnimation {
            target: krisSpriteWalk
            property: "x"
            to: -1272
            duration: 7000
            easing.type: Easing.Linear
            running: true
        }
    }

    // белый крис
    Item {
        id: krisCreate1Container
        width: root.frameWidth
        height: root.frameHeight
        x: parent.width / 2 - width / 2
        y: parent.height / 2 - height / 2
        z: 2
        visible: false

        AnimatedSprite {
            id: krisCreate1
            source: Qt.resolvedUrl("assets/fountain/kris-create-lightpilliar.png")
            frameWidth: 180
            frameHeight: 260
            frameCount: 2
            frameDuration: 125
            running: true
            interpolate: false
            loops: Animation.Infinite
        }
    }

    // трещинка после удара криса
    Item {
        id: treshinka
        width: 600
        height: 400
        x: parent.width / 2 - width / 2 + 55
        y: parent.height / 2 - height / 2 + 60
        z: 1
        visible: false

        AnimatedSprite {
            id: treshinkaSprite
            source: root.spriteSheetTreshinka
            frameWidth: 512
            frameHeight: 484
            frameCount: 4
            frameDuration: 1000
            running: false
            interpolate: false
            loops: 1
        }
    }

    ParticleSystem {
        id: fountainParticles
        anchors.fill: parent
        z: 2
        visible: false
        active: false

        // Настройки
        spawnY: parent.height / 2 + 105   // подними выше (например, 150 пикселей от центра)
        initialSize: 1                    // маленькие в начале
        maxSize: 210                       // крупные в конце
        growthTime: 3.3                   // за 1.5 секунды достигают половины maxSize
        spawnInterval: 5                 // чаще спавн
    }



//звезда 1
Item {
    id: stars1
    width: 36       
    height: 36
    x: parent.width / 2 - width / 2 - 240
    y: parent.height / 2 - height / 2 - 50
    z: 1
    visible: false

    AnimatedSprite {
        id: starsSprite1
        source: root.spriteStars
        frameWidth: 36
        frameHeight: 36
        frameCount: 2
        frameDuration: 1000
        running: false
        interpolate: false
        loops: 100
    }
}
//звезда 2
Item {
    id: stars2
    width: 36       
    height: 36
    x: parent.width / 2 - width / 2 - 170
    y: parent.height / 2 - height / 2 - 80
    z: 1
    visible: false

    AnimatedSprite {
        id: starsSprite2
        source: root.spriteStars
        frameWidth: 36
        frameHeight: 36
        frameCount: 2
        frameDuration: 1000
        running: false
        interpolate: false
        loops: 100
    }
}
//звезда 3
Item {
    id: stars3
    width: 36       
    height: 36
    x: parent.width / 2 - width / 2 - 170
    y: parent.height / 2 - height / 2 - 60
    z: 1
    visible: false

    AnimatedSprite {
        id: starsSprite3
        source: root.spriteStars
        frameWidth: 36
        frameHeight: 36
        frameCount: 2
        frameDuration: 1000
        running: false
        interpolate: false
        loops: 100
    }
}
//звезда 4
Item {
    id: stars4
    width: 36       
    height: 36
    x: parent.width / 2 - width / 2 - 190
    y: parent.height / 2 - height / 2 - 30
    z: 1
    visible: false

    AnimatedSprite {
        id: starsSprite4
        source: root.spriteStars
        frameWidth: 36
        frameHeight: 36
        frameCount: 2
        frameDuration: 1000
        running: false
        interpolate: false
        loops: 100
    }
}
//звезда 5
Item {
    id: stars5
    width: 36       
    height: 36
    x: parent.width / 2 - width / 2 - 140
    y: parent.height / 2 - height / 2 - 20
    z: 1
    visible: false

    AnimatedSprite {
        id: starsSprite5
        source: root.spriteStars
        frameWidth: 36
        frameHeight: 36
        frameCount: 2
        frameDuration: 1000
        running: false
        interpolate: false
        loops: 100
    }
}
//звезда 1
Item {
    id: stars11
    width: 36       
    height: 36
    x: parent.width / 2 - width / 2 - 130
    y: parent.height / 2 - height / 2 - 70
    z: 1
    visible: false

    AnimatedSprite {
        id: starsSprite11
        source: root.spriteStars
        frameWidth: 36
        frameHeight: 36
        frameCount: 2
        frameDuration: 1000
        running: false
        interpolate: false
        loops: 100
    }
}
//звезда 2
Item {
    id: stars12
    width: 36       
    height: 36
    x: parent.width / 2 - width / 2 - 80
    y: parent.height / 2 - height / 2 - 75
    z: 1
    visible: false

    AnimatedSprite {
        id: starsSprite12
        source: root.spriteStars
        frameWidth: 36
        frameHeight: 36
        frameCount: 2
        frameDuration: 1000
        running: false
        interpolate: false
        loops: 100
    }
}
//звезда 3
Item {
    id: stars13
    width: 36       
    height: 36
    x: parent.width / 2 - width / 2 - 85
    y: parent.height / 2 - height / 2 - 15
    z: 1
    visible: false

    AnimatedSprite {
        id: starsSprite13
        source: root.spriteStars
        frameWidth: 36
        frameHeight: 36
        frameCount: 2
        frameDuration: 1000
        running: false
        interpolate: false
        loops: 100
    }
}
//звезда 4
Item {
    id: stars14
    width: 36       
    height: 36
    x: parent.width / 2 - width / 2 - 50
    y: parent.height / 2 - height / 2 - 80
    z: 1
    visible: false

    AnimatedSprite {
        id: starsSprite14
        source: root.spriteStars
        frameWidth: 36
        frameHeight: 36
        frameCount: 2
        frameDuration: 1000
        running: false
        interpolate: false
        loops: 100
    }
}
//звезда 5
Item {
    id: stars15
    width: 36       
    height: 36
    x: parent.width / 2 - width / 2 - 170
    y: parent.height / 2 - height / 2 - 80
    z: 1
    visible: false

    AnimatedSprite {
        id: starsSprite15
        source: root.spriteStars
        frameWidth: 36
        frameHeight: 36
        frameCount: 2
        frameDuration: 1000
        running: false
        interpolate: false
        loops: 100
    }
}




// белый фон
    Rectangle {
        id: whiteScreen
        anchors.fill: parent
        color: "white"
        opacity: 0
        z: 999
    }

    // ----- ГЛАВНЫЙ СЦЕНАРИЙ -----
    SequentialAnimation {
        id: sceneDirector
        running: true

        // --- 1. Крис выезжает справа и идёт влево ---
        ScriptAction {
            script: {
                krisWalkContainer.visible = true;
                krisAttackContainer.visible = false;
                krisSpriteWalk.running = true;
            }
        }
        PauseAnimation { duration: 7000 }

        // --- 2. Крис появляется в центре и бьёт ---
        ScriptAction {
            script: {
                krisWalkContainer.visible = false;
                krisSpriteWalk.running = false;
                krisAttackContainer.visible = true;
                krisSprite.currentFrame = root.attackStartFrame;
                krisSprite.running = true;
            }
        }
        PauseAnimation { duration: 12 * attackFrameDuration }

        ScriptAction {
            script: {
                treshinka.visible = true;
                treshinka.z = 0;
                treshinkaSprite.running = true;
            }
        }

        ParallelAnimation {
            PropertyAnimation {
                target: whiteScreen
                property: "opacity"
                to: 1
                easing.type: Easing.InQuart
                duration: 5500
            }
            SequentialAnimation {
                PauseAnimation { duration: 3 * attackFrameDuration - 100 }

                // --- 3. Свет, частицы и т.д. ---
                ScriptAction {
                    script: {
                        krisCreate1Container.visible = true;
                        krisCreate1Container.z = 3;
                        krisSprite.paused = true;
                        krisAttackContainer.visible = false;
                        // ЗАПУСКАЕМ ФОНТАН ЧАСТИЦ
                        if (!sceneStopped) {
                            fountainParticles.visible = true
                            fountainParticles.reset()
                            fountainParticles.active = true
                        }
                    }
                }

                PauseAnimation { duration: 400 }
//----- ёбаная тряска сука 930 x 445 - крис, 775 x 435 - трещинка
    PropertyAnimation {
        target: krisCreate1Container
        property: "x"
        to: 930 + 2
        duration: 10
    }
    PropertyAnimation {
        target: treshinka
        property: "x"
        to: 775 + 2
        duration: 10
    }
    PropertyAnimation {
        target: krisCreate1Container
        property: "y"
        to: 445 - 2
        duration: 10
    }
    PropertyAnimation {
        target: treshinka
        property: "y"
        to: 435 + 2
        duration: 10
    }

    PauseAnimation { duration: 10 }

    PropertyAnimation {
        target: krisCreate1Container
        property: "x"
        to: 930 - 2
        duration: 10
    }
    PropertyAnimation {
        target: treshinka
        property: "x"
        to: 775 - 2
        duration: 10
    }
    PropertyAnimation {
        target: krisCreate1Container
        property: "y"
        to: 445 + 2 
        duration: 10
    }
    PropertyAnimation {
        target: treshinka
        property: "y"
        to: 435 - 2
        duration: 10
    }

    PauseAnimation { duration: 20 }

    PropertyAnimation {
        target: krisCreate1Container
        property: "x"
        to: 930
        duration: 10
    }
    PropertyAnimation {
        target: treshinka
        property: "x"
        to: 775
        duration: 10
    }
    PropertyAnimation {
        target: krisCreate1Container
        property: "y"
        to: 445 
        duration: 10
    }
    PropertyAnimation {
        target: treshinka
        property: "y"
        to: 435 
        duration: 10
    }
//----- 1 раз 40 сек задержка
    PauseAnimation { duration: 850 }
//----- ёбаная тряска сука 930  445 - крис, 775 x 435 - трещинка
    PropertyAnimation {
        target: krisCreate1Container
        property: "x"
        to: 930 + 2
        duration: 10
    }
    PropertyAnimation {
        target: treshinka
        property: "x"
        to: 775 + 2
        duration: 10
    }
    PropertyAnimation {
        target: krisCreate1Container
        property: "y"
        to: 445 - 2
        duration: 10
    }
    PropertyAnimation {
        target: treshinka
        property: "y"
        to: 435 + 2
        duration: 10
    }

    PauseAnimation { duration: 10 }

    PropertyAnimation {
        target: krisCreate1Container
        property: "x"
        to: 930 - 2
        duration: 10
    }
    PropertyAnimation {
        target: treshinka
        property: "x"
        to: 775 - 2
        duration: 10
    }
    PropertyAnimation {
        target: krisCreate1Container
        property: "y"
        to: 445 + 2 
        duration: 10
    }
    PropertyAnimation {
        target: treshinka
        property: "y"
        to: 435 - 2
        duration: 10
    }

    PauseAnimation { duration: 20 }

    PropertyAnimation {
        target: krisCreate1Container
        property: "x"
        to: 930
        duration: 10
    }
    PropertyAnimation {
        target: treshinka
        property: "x"
        to: 775
        duration: 10
    }
    PropertyAnimation {
        target: krisCreate1Container
        property: "y"
        to: 445 
        duration: 10
    }
    PropertyAnimation {
        target: treshinka
        property: "y"
        to: 435 
        duration: 10
    }
//----- 1 раз 40 сек задержка
    PauseAnimation { duration: 850 }
//----- ёбаная тряска сука 930 x 445 - крис, 775 x 435 - трещинка
    PropertyAnimation {
        target: krisCreate1Container
        property: "x"
        to: 930 + 2
        duration: 10
    }
    PropertyAnimation {
        target: treshinka
        property: "x"
        to: 775 + 2
        duration: 10
    }
    PropertyAnimation {
        target: krisCreate1Container
        property: "y"
        to: 445 - 2
        duration: 10
    }
    PropertyAnimation {
        target: treshinka
        property: "y"
        to: 435 + 2
        duration: 10
    }

    PauseAnimation { duration: 10 }

    PropertyAnimation {
        target: krisCreate1Container
        property: "x"
        to: 930 - 2
        duration: 10
    }
    PropertyAnimation {
        target: treshinka
        property: "x"
        to: 775 - 2
        duration: 10
    }
    PropertyAnimation {
        target: krisCreate1Container
        property: "y"
        to: 445 + 2 
        duration: 10
    }
    PropertyAnimation {
        target: treshinka
        property: "y"
        to: 435 - 2
        duration: 10
    }

    PauseAnimation { duration: 20 }

    PropertyAnimation {
        target: krisCreate1Container
        property: "x"
        to: 930
        duration: 10
    }
    PropertyAnimation {
        target: treshinka
        property: "x"
        to: 775
        duration: 10
    }
    PropertyAnimation {
        target: krisCreate1Container
        property: "y"
        to: 445 
        duration: 10
    }
    PropertyAnimation {
        target: treshinka
        property: "y"
        to: 435 
        duration: 10
    }
//----- 1 раз 40 сек задержка

    ScriptAction {
        script: {
            treshinkaSprite.running = false;
    }
    }

        PauseAnimation { duration: 850 }
    //----- ёбаная тряска сука 930 x 445 - крис, 775 x 435 - трещинка
        PropertyAnimation {
            target: krisCreate1Container
            property: "x"
            to: 930 + 2
            duration: 10
        }
        PropertyAnimation {
            target: treshinka
            property: "x"
            to: 775 + 2
            duration: 10
        }
        PropertyAnimation {
            target: krisCreate1Container
            property: "y"
            to: 445 - 2
            duration: 10
        }
        PropertyAnimation {
            target: treshinka
            property: "y"
            to: 435 + 2
            duration: 10
        }

        PauseAnimation { duration: 10 }

        PropertyAnimation {
            target: krisCreate1Container
            property: "x"
            to: 930 - 2
            duration: 10
        }
        PropertyAnimation {
            target: treshinka
            property: "x"
            to: 775 - 2
            duration: 10
        }
        PropertyAnimation {
            target: krisCreate1Container
            property: "y"
            to: 445 + 2 
            duration: 10
        }
        PropertyAnimation {
            target: treshinka
            property: "y"
            to: 435 - 2
            duration: 10
        }

        PauseAnimation { duration: 20 }

        PropertyAnimation {
            target: krisCreate1Container
            property: "x"
            to: 930
            duration: 10
        }
        PropertyAnimation {
            target: treshinka
            property: "x"
            to: 775
            duration: 10
        }
        PropertyAnimation {
            target: krisCreate1Container
            property: "y"
            to: 445 
            duration: 10
        }
        PropertyAnimation {
            target: treshinka
            property: "y"
            to: 435 
            duration: 10
        }
    //----- 1 раз 40 сек задержка
        PauseAnimation { duration: 850 }
    //----- ёбаная тряска сука 930 x 445 - крис, 775 x 435 - трещинка
        PropertyAnimation {
            target: krisCreate1Container
            property: "x"
            to: 930 + 2
            duration: 10
        }
        PropertyAnimation {
            target: treshinka
            property: "x"
            to: 775 + 2
            duration: 10
        }
        PropertyAnimation {
            target: krisCreate1Container
            property: "y"
            to: 445 - 2
            duration: 10
        }
        PropertyAnimation {
            target: treshinka
            property: "y"
            to: 435 + 2
            duration: 10
        }

        PauseAnimation { duration: 10 }

        PropertyAnimation {
            target: krisCreate1Container
            property: "x"
            to: 930 - 2
            duration: 10
        }
        PropertyAnimation {
            target: treshinka
            property: "x"
            to: 775 - 2
            duration: 10
        }
        PropertyAnimation {
            target: krisCreate1Container
            property: "y"
            to: 445 + 2 
            duration: 10
        }
        PropertyAnimation {
            target: treshinka
            property: "y"
            to: 435 - 2
            duration: 10
        }

        PauseAnimation { duration: 20 }

        PropertyAnimation {
            target: krisCreate1Container
            property: "x"
            to: 930
            duration: 10
        }
        PropertyAnimation {
            target: treshinka
            property: "x"
            to: 775
            duration: 10
        }
        PropertyAnimation {
            target: krisCreate1Container
            property: "y"
            to: 445 
            duration: 10
        }
        PropertyAnimation {
            target: treshinka
            property: "y"
            to: 435 
            duration: 10
        }
    //----- 1 раз 40 сек задержка
        PauseAnimation { duration: 850 }
    //----- ёбаная тряска сука 930 x 445 - крис, 775 x 435 - трещинка
        PropertyAnimation {
            target: krisCreate1Container
            property: "x"
            to: 930 + 2
            duration: 10
        }
        PropertyAnimation {
            target: treshinka
            property: "x"
            to: 775 + 2
            duration: 10
        }
        PropertyAnimation {
            target: krisCreate1Container
            property: "y"
            to: 445 - 2
            duration: 10
        }
        PropertyAnimation {
            target: treshinka
            property: "y"
            to: 435 + 2
            duration: 10
        }

        PauseAnimation { duration: 10 }

        PropertyAnimation {
            target: krisCreate1Container
            property: "x"
            to: 930 - 2
            duration: 10
        }
        PropertyAnimation {
            target: treshinka
            property: "x"
            to: 775 - 2
            duration: 10
        }
        PropertyAnimation {
            target: krisCreate1Container
            property: "y"
            to: 445 + 2 
            duration: 10
        }
        PropertyAnimation {
            target: treshinka
            property: "y"
            to: 435 - 2
            duration: 10
        }

        PauseAnimation { duration: 20 }

        PropertyAnimation {
            target: krisCreate1Container
            property: "x"
            to: 930
            duration: 10
        }
        PropertyAnimation {
            target: treshinka
            property: "x"
            to: 775
            duration: 10
        }
        PropertyAnimation {
            target: krisCreate1Container
            property: "y"
            to: 445 
            duration: 10
        }
        PropertyAnimation {
            target: treshinka
            property: "y"
            to: 435 
            duration: 10
        }
    //----- 1 раз 40 сек задержка
    }
    }
    ScriptAction {
    script: {
        if (!root.sceneStopped) {
            root.sceneFinished()
        }
    }
}
}
}
