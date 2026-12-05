pragma Singleton

import QtQuick
import QtMultimedia

Item {
    id: root

    // ============================================================
    // DESKRUNE — AUDIO MANAGER
    // ============================================================

    // Глобальная громкость
    property real volume: Settings.soundVolume

    // ============================================================
    // SOUND EFFECTS
    // ============================================================

    SoundEffect {
        id: cursorSound
        source: ""
        volume: root.volume
    }

    SoundEffect {
        id: selectSound
        source: "./assets/sounds/snd_select.wav"
        volume: root.volume
    }

    SoundEffect {
        id: cancelSound
        source: ""
        volume: root.volume
    }

    SoundEffect {
        id: menumove
        source: "./assets/sounds/menumove_test.wav"
        volume: root.volume
    }

    SoundEffect {
        id: closeSound
        source: ""
        volume: root.volume
    }

    SoundEffect {
        id: errorSound
        source: ""
        volume: root.volume
    }

    SoundEffect {
        id: workspaceSound
        source: ""
        volume: root.volume
    }

    SoundEffect {
        id: notificationSound
        source: ""
        volume: root.volume
    }

    // ============================================================
    // GLOBAL PLAY FUNCTION
    // ============================================================

    function play(name: string): void {
        if (!Settings.soundsEnabled)
            return

        switch (name) {
        case "cursor":
            cursorSound.play()
            break

        case "select":
            selectSound.play()
            break

        case "cancel":
            cancelSound.play()
            break

        case "menumove":
            menumove.play()
            break

        case "close":
            closeSound.play()
            break

        case "error":
            errorSound.play()
            break

        case "workspace":
            if (Settings.workspaceSoundsEnabled)
                workspaceSound.play()
            break

        case "notification":
            if (Settings.notificationSoundsEnabled)
                notificationSound.play()
            break

        default:
            console.warn("AudioManager: unknown sound:", name)
        }
    }

    // ============================================================
    // SHORTCUTS
    // ============================================================

    function cursor(): void {
        play("cursor")
    }

    function select(): void {
        play("select")
    }

    function cancel(): void {
        play("cancel")
    }

    function menumove(): void {
        play("menumove")
    }

    function close(): void {
        play("close")
    }

    function error(): void {
        play("error")
    }

    function workspace(): void {
        play("workspace")
    }

    function notification(): void {
        play("notification")
    }
}