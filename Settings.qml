pragma Singleton

import QtQml
import QtCore

QtObject {
    id: root

    // ============================================================
    // DESKRUNE — GLOBAL SETTINGS
    // ============================================================

    // AUDIO
    property bool soundsEnabled: true
    property real soundVolume: 1.0

    property bool workspaceSoundsEnabled: true
    property bool notificationSoundsEnabled: true

    // WAYBAR / DESKTOP
    property bool clockEnabled: true
    property bool dateEnabled: true
    property bool trayEnabled: true
    property bool workspacesEnabled: true
    property bool batteryEnabled: true

    // NOTIFICATIONS
    property bool notificationsEnabled: true

    // VISUAL
    property bool animationsEnabled: true
    property bool eyeTrackingEnabled: true

    // MUSIC
    property bool musicEnabled: true

    // FUTURE
    property bool fullscreenCharacterEnabled: true
    property bool powerMenuSoundsEnabled: true
}